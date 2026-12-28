"""Builds the morning email from ml_picks.json and committee.csv: out/email.html, out/chart_*.png, out/summary.txt. Sends nothing and places no orders.
Rules, from entry_exit.py: buy at the next close after the monthly list (waiting for dips or breakouts did not help), but not above BUY_CAP over the ranking-day close (price_levels.py). The committee is a second opinion and blocks nothing;
sell when the monthly ranking drops the stock; safety stop 25% below entry (tighter stops cost a lot; no profit target)."""
import os,sys,json,csv,time,subprocess,datetime as D
import numpy as np,pandas as pd
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from data import get
HERE=os.path.dirname(os.path.abspath(__file__)); O=os.path.join(HERE,"out",""); os.makedirs(O,exist_ok=True); STOP=.25; BUY_CAP=.03; TARGET=.75
J=json.load(open(os.path.join(HERE,"ml_picks.json"))); P=J["picks"]; asof=pd.Timestamp(J["as_of"])
def px(s):
    r=json.loads(get(f"https://query1.finance.yahoo.com/v8/finance/chart/{s}?interval=1d&range=2y&events=split","Mozilla/5.0"))["chart"]["result"][0]; q=r["indicators"]["quote"][0]
    f=pd.DataFrame({k:q[k] for k in("close","low","high")},index=pd.to_datetime([t//86400 for t in r["timestamp"]],unit="D"),dtype=float).dropna(); t=pd.Timestamp.now(tz="America/New_York")
    if t.hour<16 and f.index[-1].date()==t.date(): f=f.iloc[:-1]      # completed sessions only
    return f[~f.index.duplicated()]
import ml_track; LS=ml_track.lists()
C={}
fp=os.path.join(HERE,"fund_scores.json"); FS=json.load(open(fp)) if os.path.exists(fp) else {}; FS=FS["scores"] if FS.get("as_of")==J["as_of"] else {}      # fundamentals score, 0 to 100, from fund_score.py
import why
ld=lambda n:json.load(open(os.path.join(HERE,n))) if os.path.exists(os.path.join(HERE,n)) else {}
WR=ld("pick_reasons.json"); WR=WR["reasons"] if WR.get("as_of")==J["as_of"] else {}; CO=ld("companies.json"); NT={k:v for k,v in ld("review_notes.json").items() if (pd.Timestamp.now()-pd.Timestamp(v["date"])).days<=45}      # from explain.py; companies.json is one plain sentence per company; review_notes.json holds risks the committee found
p=os.path.join(HERE,"committee.csv")
if os.path.exists(p):
    for r in csv.DictReader(open(p)): C[r["ticker"]]=r           # latest row wins
X={}
for x in P: X[x["symbol"]]=px(x["symbol"]); time.sleep(.15)
SP=px("SPY"); day=SP.index[-1]; INK,MUT,GRID="#191919","#666666","#e6e6e6"; BLUE,ORG,AQUA,RED="#257de0","#f47230","#00b894","#c62828"
plt.rcParams.update({"font.family":"DejaVu Sans","font.size":9,"axes.edgecolor":GRID,"text.color":INK,"axes.labelcolor":MUT,"xtick.color":MUT,"ytick.color":MUT,"axes.spines.top":False,"axes.spines.right":False,"figure.facecolor":"white"})
def verdict(s):
    r=C.get(s)
    if not r: return "Not checked"
    return r["verdict"] if (day-pd.Timestamp(r["date"])).days<=30 else "Check expired"
def first(s):      # month end when the current unbroken run on the official list began, so the entry and its stop don't move each month
    t=asof
    for x in sorted(LS,reverse=True):
        if s not in LS[x]: break
        t=x
    return t
def row(x):
    s=x["symbol"]; f=X[s]; c=f.close.iloc[-1]; h=f[f.index>first(s)] if J["official"] else f[:0]; base=f.close.asof(asof); ent=h.close.iloc[0] if len(h) else None; stop=(ent or c)*(1-STOP)
    hit=bool(ent and len(h)>1 and (h.low.iloc[1:]<=stop).any()); v=verdict(s); f_={**x["fin"],**{k:q for k,q in FS.get(s,{}).items() if k in("net_income","fcf_yield","roe") and q is not None}}
    act=("STOPPED OUT" if hit else "Paper-held" if ent else "Waiting for entry") if J["official"] else "Preview only"
    ma=lambda n:f.close.rolling(n).mean().iloc[-1]; ch=f.close.diff(); u=ch.clip(lower=0).ewm(alpha=1/14).mean().iloc[-1]; w=(-ch.clip(upper=0)).ewm(alpha=1/14).mean().iloc[-1]
    return dict(payout=f_.get('payout'),cap_=(None if ent else (base if J['official'] else c)*(1+BUY_CAP)),tgt=(ent or c)*(1+TARGET),s=s,name=x["name"],rank=x["rank"],c=c,chg=100*(c/f.close.iloc[-2]-1),base=base,ent=ent,stop=stop,hit=hit,hitnow=hit and h.index[1:][h.low.iloc[1:]<=stop][0]==f.index[-1],v=v,act=act,m50=ma(50),m200=ma(200),rsi=100*u/(u+w),hi=f.high.iloc[-252:].max(),pe=FS.get(s,{}).get("pe") or f_["pe"],fs=FS.get(s,{}),sc=FS.get(s,{}).get("score"),fcf=f_["fcf_yield"],roe=f_["roe"],rev=f_["revenue"],ni=f_["net_income"],cap=f_["cap"],ind=x["industry"])
R=[row(x) for x in P]
R.sort(key=lambda r:(-(r['sc'] if r['sc'] is not None else -1),r['rank']))      # best fundamentals first
for i,r in enumerate(R,1): r['fr']=i if r['sc'] is not None else None
def bars(ax,v,t):
    z=[(i,q) for i,q in enumerate(v) if q is not None]; u=1e9 if max([abs(q) for _,q in z] or [0])>=1e9 else 1e6
    ax.bar([i for i,_ in z],[q/u for _,q in z],width=.62,color=[BLUE if q>=0 else ORG for _,q in z]); ax.axhline(0,color=MUT,lw=.8); ax.set_title(f"{t} (${'bn' if u==1e9 else 'M'})",loc="left",fontsize=9,color=INK); ax.set_xticks(range(5),["4y ago","3y","2y","1y","Now"]); ax.set_yticks([]); ax.spines["left"].set_visible(False); ax.margins(y=.18)
    for i,q in z: ax.annotate(f"{q/u:,.1f}" if abs(q/u)<100 else f"{q/u:,.0f}",(i,q/u),ha="center",va="bottom" if q>=0 else "top",fontsize=8,xytext=(0,2 if q>=0 else -2),textcoords="offset points")
    if not z: ax.text(.5,.5,"Not reported",transform=ax.transAxes,ha="center",color=MUT)
def chart(r,fn):
    f=X[r["s"]]; g=f.iloc[-260:]; fig=plt.figure(figsize=(7,4.9)); G=fig.add_gridspec(2,2,height_ratios=(2.2,1),hspace=.38,wspace=.12,left=.08,right=.86,top=.9,bottom=.07); ax=fig.add_subplot(G[0,:]); m1,m2=f.close.rolling(50).mean().loc[g.index],f.close.rolling(200).mean().loc[g.index]
    ax.plot(g.index,g.close,color=BLUE,lw=2,label="Price"); ax.plot(g.index,m1,color=ORG,lw=1.4,label="50-day average"); ax.plot(g.index,m2,color=AQUA,lw=1.4,label="200-day average"); ax.grid(axis="y",color=GRID,lw=.7); ax.set_axisbelow(True)
    b=r["ent"] or r["c"]; L=[(b,"Paper entry",INK,"-") if r["ent"] else (r["cap_"],"Buy up to",INK,"-"),(r["stop"],"Sell (stop)",RED,"--")]
    for v,n,k,ls in L: ax.axhline(v,color=k,lw=1,ls=ls); ax.annotate(f"{n}\n${v:,.2f}",(1.01,v),xycoords=("axes fraction","data"),va="center",fontsize=8,color=INK)
    ax.set_xlim(g.index[0],g.index[-1]+pd.Timedelta(days=4)); ax.legend(loc="upper left",bbox_to_anchor=(0,1.0),ncol=3,frameon=False,fontsize=8); ax.set_ylim(min(g.low.min(),r["stop"])*.96,g.high.max()*1.12); ax.yaxis.set_major_formatter(lambda v,_:f"${v:,.0f}"); ax.xaxis.set_major_formatter(matplotlib.dates.DateFormatter("%b %y")); ax.xaxis.set_major_locator(matplotlib.dates.MonthLocator(interval=2))
    ax.set_title(f"{r['s']}  {r['name'][:44]}",loc="left",fontsize=11,fontweight="bold",color=INK,pad=8); bars(fig.add_subplot(G[1,0]),r["rev"],"Revenue, 12 months"); bars(fig.add_subplot(G[1,1]),r["ni"],"Net income, 12 months"); fig.savefig(O+fn,dpi=150); plt.close(fig)
def record(fn):
    t=json.load(open(os.path.join(HERE,"track_record.json"))); ix=pd.to_datetime(t["month_end"]); a,b=((1+pd.Series(t[k],ix)).cumprod()*10000 for k in("model","spy")); fig,ax=plt.subplots(figsize=(7,3)); fig.subplots_adjust(left=.1,right=.82,top=.86,bottom=.1)
    ax.plot(ix,a,color=BLUE,lw=2); ax.plot(ix,b,color=ORG,lw=2); ax.set_yscale("log"); ax.set_yticks([10000,20000,40000,60000],["$10k","$20k","$40k","$60k"]); ax.minorticks_off(); ax.grid(axis="y",color=GRID,lw=.7)
    for s,n in((a,"Model"),(b,"S&P 500 (SPY)")): ax.annotate(f"{n}\n${s.iloc[-1]:,.0f}",(ix[-1],s.iloc[-1]),xytext=(6,6 if n=="Model" else -6),textcoords="offset points",va="center",fontsize=8)
    ax.set_title("Backtest, not real results: $10,000 from Dec 2013, after costs",loc="left",fontsize=10,fontweight="bold"); fig.savefig(O+fn,dpi=150); plt.close(fig)
for f in os.listdir(O): os.remove(O+f)
top=[r for r in R if not r["hit"]][:5]      # best fundamentals; five charts keep the attachment numbers fixed
for i,r in enumerate(top): chart(r,f"chart_{i}_{r['s']}.png")
record("chart_5_record.png")
m=lambda v,k="{:,.2f}":"n/a" if v is None or v!=v else v if isinstance(v,str) else k.format(v); pc=lambda v:"n/a" if v is None else f"{100*v:.1f}%"
hit=[r for r in R if r["hit"]]
e=SP[SP.index>asof]
T=ml_track.report() if LS else None      # three-way paper record, rules in ml_track.py
n_=lambda v,q:sum(r["v"]==v and ("quick check" in C.get(r["s"],{}).get("deciding_factors",""))==q for r in R)
if T:
    pl=f"<h3>Paper record since {T['start']:%b %d, %Y}</h3>"+("<p style='color:#c62828'><b>STOP RULE REACHED: the picks fell more than 10 points behind the S&amp;P 500 over 12 months. Drop the model.</b></p>" if T["stopped"] else "")
    pl+=f"<p>All 30 picks: <b>{T['model']:+.1f}%</b><br>Committee BUYs only: <b>{T['committee']:+.1f}%</b> ({T['held']} stock{'' if T['held']==1 else 's'}, {T['invested']:.0f}% invested, the rest in cash)<br>S&amp;P 500: <b>{T['spy']:+.1f}%</b></p>"+(f"<p>Missing prices, so these stocks are frozen at their last value: {', '.join(T['missing'])}.</p>" if T["missing"] else "")
else: pl="<p><b>Paper record:</b> starts at the first close after the Dec 31 list. It will compare all 30 picks, committee BUYs only and the S&amp;P 500.</p>"
rules=f"""<h3>About the second opinion</h3><p>The committee doesn't decide what is on the list or when to buy or sell. It is extra information: WATCH or NO means it sees a reason for caution, such as falling earnings, a P/E of 40 or more, or a weak chart. Now: {n_('BUY',False)+n_('BUY',True)} BUY, {n_('WATCH',False)+n_('WATCH',True)} WATCH, {n_('NO',False)+n_('NO',True)} NO.</p><p>It isn't in charge because its hard rules would have cut past returns from 15.2% to 12.1% a year with the spare money in the S&amp;P 500, or to 0.5% in cash. The paper record tracks both versions.</p>"""
fresh=[x["symbol"] for x in P if x["new"]]; today=J["official"] and not len(e)
lead=(f"<b>New list: buy at today's close (paper), up to the price shown.</b> {len(fresh)} new: {', '.join(fresh) or 'none'}." if today else f"<b>Paper-holding {sum(bool(r['ent']) and not r['hit'] for r in R)} of {len(R)} picks.</b> No new buys until next month's list." if J["official"] else f"<b>Preview: the model's {len(R)} picks are below.</b> The first official list is set after the close on Dec 31, and the paper buys follow at the next close.")
sell=[f"{r['s']} (hit its safety stop)" for r in hit if r['hitnow']]+([f"{s} (dropped from the ranking)" for s in J["dropped"]] if J["official"] and len(e)<=1 else [])
def table(fn):
    n=len(R); fig=plt.figure(figsize=(8,.62+.255*n)); ax=fig.add_axes([0,0,1,1]); ax.axis("off"); ax.set_xlim(0,100); ax.set_ylim(n+1.4,-1)
    H=[(1,"left","Stock"),(26,"left","Fundamentals"),(46,"right","P/E"),(55,"right","Last close"),(65,"right","Bought at" if any(r["ent"] for r in R) else "Buy up to"),(75,"right","Sell (stop)"),(86,"right","Profit point"),(92,"right","Model"),(93.2,"left","Status")]
    for x,a,t in H: ax.text(x,0,t,ha=a,va="center",fontsize=8,fontweight="bold")
    z=lambda v:"n/a" if v is None else str(v)
    for i,r in enumerate(R,1):
        ax.axhline(i-.5,color=GRID,lw=.7); short={"Waiting for entry":"Buy today","Preview only":"Preview","Paper-held":"Held","STOPPED OUT":"STOPPED"}[r["act"]]; f=r["fs"]
        ax.text(1,i,r["s"],va="center",fontsize=8.5,fontweight="bold"); ax.text(7.5,i,(r["name"] if len(r["name"])<=20 else r["name"][:19].rstrip(" ,")+"…"),va="center",fontsize=7.5,color=MUT)
        if r["sc"] is not None: ax.barh(i,r["sc"]*.11,left=30,height=.5,color=BLUE)
        ax.text(26,i,z(r["sc"]),va="center",fontsize=8.5,fontweight="bold")
        for (x,a,_),v in zip(H[2:],(m(r["pe"],"{:,.1f}"),f"${m(r['c'])}",f"${m(r['ent'] or r['cap_'])}",f"${m(r['stop'])}",f"${m(r['tgt'])}",f"#{r['rank']}",short)): ax.text(x,i,v,ha=a,va="center",fontsize=8)
    fig.savefig(O+fn,dpi=150); plt.close(fig)
table("chart_6_all.png")
sec=""
join=lambda z:z[0] if len(z)==1 else "; ".join(z[:-1])+"; and "+z[-1]
up=lambda t:t[0].upper()+t[1:]
def words(r,nf,na):
    F,A=why.case(r,WR.get(r["s"],{}),NT.get(r["s"])); return (up(join(F[:nf]))+"." if F else "The figures alone don't make a strong case."),up(join(A[:na]))+"."
def prices(r):
    td=lambda t,v,n:f"<td style='padding:6px 14px 6px 0;vertical-align:top'>{t}<br><b style='font-size:17px'>{v}</b><br><span style='color:#666;font-size:12px'>{n}</span></td>"
    one=td("Bought at (paper)",f"${r['ent']:,.2f}","first close after its list") if r["ent"] else td("Buy up to",f"${r['cap_']:,.2f}","at the next close; skip it above this" if J["official"] else "estimate; set on Dec 31")
    return "<table style='border-collapse:collapse;font-size:14px'><tr>"+one+td("Sell if it falls to",f"${r['stop']:,.2f}","25% below "+("entry" if r["ent"] else "the last close, then your entry"))+td("Optional profit point",f"${r['tgt']:,.2f}","75% above "+("entry" if r["ent"] else "the last close"))+"</tr></table>"
fnote=lambda r:"" if r["sc"] is None else f"<p><b>Fundamentals score: {r['sc']}/100</b> (#{r['fr']} of {len(R)}). Value {r['fs']['value']}, quality {r['fs']['quality']}, earnings {r['fs']['earnings']}. The model ranks it #{r['rank']}.</p>"
best=f"<p><b>Best fundamentals:</b> {', '.join(f'{r["s"]} {r["sc"]}' for r in R[:5])}. <b>Weakest:</b> {', '.join(f'{r["s"]} {r["sc"]}' for r in [r for r in R if r['sc'] is not None][-5:][::-1])}.</p>" if FS else "<p>Fundamentals scores aren't available for this list yet.</p>"
about="""<h3>About the fundamentals score</h3><p>0 to 100: the share of about 1,000 large US companies it beats. One third is <b>value</b> (price against cash flow, earnings and assets), one third <b>quality</b> (profitability and how much of profit is cash) and one third <b>earnings</b> (latest quarter against a year ago). Value and quality are compared within the same industry group. A one-time gain, or a write-off a year earlier, can flatter the earnings part.</p><p><b>A high score isn't a buy signal.</b> Among the model's past picks, the 10 with the best scores made 13.9% a year and the 10 with the worst made 29.4%, before costs. Missing failed companies probably flatter the weak group, so treat the score as a guide to business strength, not to returns.</p>""" if FS else ""
for i,r in enumerate(top):
    q=C.get(r["s"]); quick="quick check" in q["deciding_factors"] if q else False; note=f"<p style='color:#666;font-size:13px'>Second opinion ({'quick check' if quick else 'committee'}, {q['date']}): {r['v']}. {q['deciding_factors'].split('] ',1)[-1].replace(' | ','; ')}.</p>" if q else ""
    b=r["ent"] or r["c"]; w1,w2=words(r,4,4); dv=why.driver(WR.get(r["s"],{})); sec+=f"<h3>{r['s']}: {r['name']}</h3><p>{CO.get(r['s'],'')}</p>{fnote(r)}{prices(r)}<p>Also sell if a new monthly list drops it.</p><p><b>Why buy it:</b> {w1}"+(f" The model ranks it mainly on {dv}." if dv else "")+f"</p><p><b>Why you might not:</b> {w2}</p><img src='cid:att{i}' width='640' alt='{r['s']} chart'><p>Chart: {'above' if r['c']>r['m50'] else 'below'} its 50-day average (${m(r['m50'])}) and {'above' if r['c']>r['m200'] else 'below'} its 200-day (${m(r['m200'])}); RSI {r['rsi']:.0f}; {100*(1-r['c']/r['hi']):.0f}% below its 52-week high.<br>Financials: P/E {m(r['pe'],'{:.1f}')}, free cash flow yield {pc(r['fcf'])}, return on equity {pc(r['roe'])}, market value ${r['cap']/1e9:,.1f}bn.</p>{note}"
def line(r):
    a,b=words(r,2,2); return f"<p><b>{r['s']}</b>. {CO.get(r['s'],r['name'])}<br><b>For:</b> {a} <b>Against:</b> {b}</p>"
rest="<h3>Why the other "+str(len(R)-len(top))+" are on the list</h3>"+"".join(line(r) for r in R if r not in top)
html=f"""<div style="font-family:Arial;max-width:680px"><h2>Stock model: {day:%A, %B %d, %Y} close</h2><p>Paper test. Unproven model. No orders are placed.</p><p style='color:#666;font-size:13px'>Charts not showing? They're all in the attached PDF.</p><p>{lead}</p>{best}<p><b>Sell alerts:</b> {'; '.join(sell) if sell else 'none'}.</p>{pl}
{sec}<h3>All {len(R)} picks, best fundamentals first</h3><img src="cid:att6" width="640" alt="Table of all picks">{rest}
{about}
{rules}
<h3>How the model has done</h3><img src="cid:att5" width="640" alt="Backtest against the S&amp;P 500"><p>In testing it made 15.2% a year against 13.1% for the S&amp;P 500 (2014 to 2026), but fell 34% at worst and trailed by 22 points in 2021. Without 2020 it trails the S&amp;P 500 (12.3% against 12.7%). The gap is small enough to be luck, and failed companies are mostly missing from the data.</p>
<h3>Where the prices come from</h3><p>Tested on 1,965 past picks:</p><ul><li><b>Buy:</b> the next close after the list. Waiting for a dip, a breakout or a moving average never clearly beat it. Skipping a stock that had already jumped more than 3% did slightly better (0.2 points per pick, which could be luck).</li><li><b>Sell:</b> when the monthly list drops it, or 25% below entry. A 15% stop cut the return from 15.2% to 10.8% a year; a 25% stop cut it to 14.7%.</li><li><b>Profit point:</b> selling at +75% made almost no difference (14.8%), so it's optional. Selling at +30% cut it to 13.5%.</li><li><b>What to expect:</b> over the next three months, 58% of past picks rose, and 13% fell 25% or more at some point.</li></ul><p>The paper record keeps to the simple rule: it buys every pick at the first close and ignores the 3% limit and the profit point.</p><p>Rankings from {asof:%b %d, %Y}. Prices: Yahoo Finance. Financials: SEC filings. Research only, not investment advice. To stop these emails, tell Claude or turn off the scheduled task.</p></div>"""
def pdf(fn):      # the same pictures as an ordinary attachment, for mail apps that hide pictures inside the text
    from PIL import Image
    f=sorted(x for x in os.listdir(O) if x.endswith("png")); G=[f[-1:]]+[f[i:i+2] for i in range(0,len(f)-1,2)]; P_=[]
    for g in G:
        pg=Image.new("RGB",(1240,1754),"white"); y=60
        for x in g: im=Image.open(O+x).convert("RGBA"); im=im.resize((1120,round(im.height*1120/im.width)),Image.LANCZOS); pg.paste(im,(60,y),im); y+=im.height+50
        P_.append(pg)
    P_[0].save(O+fn,save_all=True,append_images=P_[1:],resolution=150)
pdf("stock_charts.pdf")
open(O+"email.html","w").write(html); open(O+"summary.txt","w").write(f"Stock model {day:%b %d}: "+(f"new list, {len(fresh)} to buy" if today else f"{len(R)} picks" if J["official"] else f"{len(R)} preview picks")+("; sell "+", ".join(sell) if sell else "")+"\n")
print(open(O+"summary.txt").read(),"session",day.date(),"| next for committee:",next((r["s"] for r in R if r["v"] in("Not checked","Check expired") and not r["hit"]),"none")); print("attachments in order:",sorted(f for f in os.listdir(O) if f.endswith("png")),"then stock_charts.pdf as a normal attachment")
