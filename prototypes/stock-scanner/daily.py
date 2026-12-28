"""Builds the morning email from ml_picks.json and committee.csv: out/email.html, out/chart_*.png, out/summary.txt. Sends nothing and places no orders.
Rules, from entry_exit.py: buy at the next close once the committee says BUY (waiting for dips or breakouts did not help);
sell when the monthly ranking drops the stock; safety stop 25% below entry (tighter stops cost a lot; no profit target)."""
import os,sys,json,csv,time,subprocess,datetime as D
import numpy as np,pandas as pd
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from data import get
HERE=os.path.dirname(os.path.abspath(__file__)); O=os.path.join(HERE,"out",""); os.makedirs(O,exist_ok=True); STOP=.25
J=json.load(open(os.path.join(HERE,"ml_picks.json"))); P=J["picks"]; asof=pd.Timestamp(J["as_of"])
def px(s):
    r=json.loads(get(f"https://query1.finance.yahoo.com/v8/finance/chart/{s}?interval=1d&range=2y&events=split","Mozilla/5.0"))["chart"]["result"][0]; q=r["indicators"]["quote"][0]
    f=pd.DataFrame({k:q[k] for k in("close","low","high")},index=pd.to_datetime([t//86400 for t in r["timestamp"]],unit="D"),dtype=float).dropna(); t=pd.Timestamp.now(tz="America/New_York")
    if t.hour<16 and f.index[-1].date()==t.date(): f=f.iloc[:-1]      # completed sessions only
    return f[~f.index.duplicated()]
import ml_track; LS=ml_track.lists()
C={}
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
    hit=bool(ent and len(h)>1 and (h.low.iloc[1:]<=stop).any()); v=verdict(s); f_=x["fin"]
    act=("STOPPED OUT" if hit else "Paper-held" if ent else "Waiting for entry") if J["official"] else "Preview only"
    if v=="BUY" and J["official"] and not hit: act="Cleared: buy" if pd.Timestamp(C[s]["date"])>=day or not ent else "Cleared earlier"
    if v=="NO": act="Don't buy (committee)"
    ma=lambda n:f.close.rolling(n).mean().iloc[-1]; ch=f.close.diff(); u=ch.clip(lower=0).ewm(alpha=1/14).mean().iloc[-1]; w=(-ch.clip(upper=0)).ewm(alpha=1/14).mean().iloc[-1]
    return dict(s=s,name=x["name"],rank=x["rank"],c=c,chg=100*(c/f.close.iloc[-2]-1),base=base,ent=ent,stop=stop,hit=hit,v=v,act=act,m50=ma(50),m200=ma(200),rsi=100*u/(u+w),hi=f.high.iloc[-252:].max(),pe=f_["pe"],fcf=f_["fcf_yield"],roe=f_["roe"],rev=f_["revenue"],ni=f_["net_income"],cap=f_["cap"],ind=x["industry"])
R=[row(x) for x in P]
def bars(ax,v,t):
    z=[(i,q) for i,q in enumerate(v) if q is not None]; u=1e9 if max([abs(q) for _,q in z] or [0])>=1e9 else 1e6
    ax.bar([i for i,_ in z],[q/u for _,q in z],width=.62,color=[BLUE if q>=0 else ORG for _,q in z]); ax.axhline(0,color=MUT,lw=.8); ax.set_title(f"{t} (${'bn' if u==1e9 else 'M'})",loc="left",fontsize=9,color=INK); ax.set_xticks(range(5),["4y ago","3y","2y","1y","Now"]); ax.set_yticks([]); ax.spines["left"].set_visible(False); ax.margins(y=.18)
    for i,q in z: ax.annotate(f"{q/u:,.1f}" if abs(q/u)<100 else f"{q/u:,.0f}",(i,q/u),ha="center",va="bottom" if q>=0 else "top",fontsize=8,xytext=(0,2 if q>=0 else -2),textcoords="offset points")
    if not z: ax.text(.5,.5,"Not reported",transform=ax.transAxes,ha="center",color=MUT)
def chart(r,fn):
    f=X[r["s"]]; g=f.iloc[-260:]; fig=plt.figure(figsize=(7,4.9)); G=fig.add_gridspec(2,2,height_ratios=(2.2,1),hspace=.38,wspace=.12,left=.08,right=.86,top=.9,bottom=.07); ax=fig.add_subplot(G[0,:]); m1,m2=f.close.rolling(50).mean().loc[g.index],f.close.rolling(200).mean().loc[g.index]
    ax.plot(g.index,g.close,color=BLUE,lw=2,label="Price"); ax.plot(g.index,m1,color=ORG,lw=1.4,label="50-day average"); ax.plot(g.index,m2,color=AQUA,lw=1.4,label="200-day average"); ax.grid(axis="y",color=GRID,lw=.7); ax.set_axisbelow(True)
    b=r["ent"] or r["c"]; L=[(b,"Paper entry" if r["ent"] else "Last close",INK,"-"),(r["stop"],"Safety stop",RED,"--")]
    for v,n,k,ls in L: ax.axhline(v,color=k,lw=1,ls=ls); ax.annotate(f"{n}\n${v:,.2f}",(1.01,v),xycoords=("axes fraction","data"),va="center",fontsize=8,color=INK)
    ax.set_xlim(g.index[0],g.index[-1]+pd.Timedelta(days=4)); ax.legend(loc="upper left",bbox_to_anchor=(0,1.0),ncol=3,frameon=False,fontsize=8); ax.set_ylim(min(g.low.min(),r["stop"])*.96,g.high.max()*1.12); ax.yaxis.set_major_formatter(lambda v,_:f"${v:,.0f}"); ax.xaxis.set_major_formatter(matplotlib.dates.DateFormatter("%b %y")); ax.xaxis.set_major_locator(matplotlib.dates.MonthLocator(interval=2))
    ax.set_title(f"{r['s']}  {r['name'][:44]}",loc="left",fontsize=11,fontweight="bold",color=INK,pad=8); bars(fig.add_subplot(G[1,0]),r["rev"],"Revenue, 12 months"); bars(fig.add_subplot(G[1,1]),r["ni"],"Net income, 12 months"); fig.savefig(O+fn,dpi=150); plt.close(fig)
def record(fn):
    t=json.load(open(os.path.join(HERE,"track_record.json"))); ix=pd.to_datetime(t["month_end"]); a,b=((1+pd.Series(t[k],ix)).cumprod()*10000 for k in("model","spy")); fig,ax=plt.subplots(figsize=(7,3)); fig.subplots_adjust(left=.1,right=.82,top=.86,bottom=.1)
    ax.plot(ix,a,color=BLUE,lw=2); ax.plot(ix,b,color=ORG,lw=2); ax.set_yscale("log"); ax.set_yticks([10000,20000,40000,60000],["$10k","$20k","$40k","$60k"]); ax.minorticks_off(); ax.grid(axis="y",color=GRID,lw=.7)
    for s,n in((a,"Model"),(b,"S&P 500 (SPY)")): ax.annotate(f"{n}\n${s.iloc[-1]:,.0f}",(ix[-1],s.iloc[-1]),xytext=(6,6 if n=="Model" else -6),textcoords="offset points",va="center",fontsize=8)
    ax.set_title("Backtest, not real results: $10,000 from Dec 2013, after costs",loc="left",fontsize=10,fontweight="bold"); fig.savefig(O+fn,dpi=150); plt.close(fig)
for f in os.listdir(O): os.remove(O+f)
o={"BUY":0,"WATCH":1,"Not checked":2,"Check expired":2,"NO":3}; top=sorted([r for r in R if not r["hit"]],key=lambda r:(o[r["v"]],"quick check" in C.get(r["s"],{}).get("deciding_factors",""),r["rank"]))[:5]      # five charts keep the attachment numbers fixed
for i,r in enumerate(top): chart(r,f"chart_{i}_{r['s']}.png")
record("chart_5_record.png")
m=lambda v,k="{:,.2f}":"n/a" if v is None or v!=v else k.format(v); pc=lambda v:"n/a" if v is None else f"{100*v:.1f}%"
clear=[r for r in R if r["act"]=="Cleared: buy"]; hit=[r for r in R if r["hit"]]
e=SP[SP.index>asof]
T=ml_track.report() if LS else None      # three-way paper record, rules in ml_track.py
n_=lambda v,q:sum(r["v"]==v and ("quick check" in C.get(r["s"],{}).get("deciding_factors",""))==q for r in R)
if T:
    pl=f"<h3>Paper record since {T['start']:%b %d, %Y}</h3>"+("<p style='color:#c62828'><b>STOP RULE REACHED: the picks fell more than 10 points behind the S&amp;P 500 over 12 months. Drop the model.</b></p>" if T["stopped"] else "")
    pl+=f"<p>All 30 picks: <b>{T['model']:+.1f}%</b><br>Committee BUYs only: <b>{T['committee']:+.1f}%</b> ({T['held']} stock{'' if T['held']==1 else 's'}, {T['invested']:.0f}% invested, the rest in cash)<br>S&amp;P 500: <b>{T['spy']:+.1f}%</b></p>"+(f"<p>Missing prices, so these stocks are frozen at their last value: {', '.join(T['missing'])}.</p>" if T["missing"] else "")
else: pl="<p><b>Paper record:</b> starts at the first close after the Dec 31 list. It will compare all 30 picks, committee BUYs only and the S&amp;P 500.</p>"
rules=f"""<h3>How the committee decides</h3><p>A stock must have rising earnings per share, 12-month profit growth of no more than 500%, a P/E under 40, and a price that isn't below both its 50- and 200-day averages. One that fails gets a <b>quick check</b> only: NO for earnings or P/E, WATCH for the chart. The rest get a <b>full review</b>. Only BUY counts as a buy; WATCH and NO both mean don't buy.<br>Today: {n_('BUY',False)} BUY; full reviews {n_('WATCH',False)} WATCH, {n_('NO',False)} NO; quick checks {n_('WATCH',True)} WATCH, {n_('NO',True)} NO.</p><p>The committee is a second opinion, not a proven filter. On past picks its hard rules passed about 4 of 30 a month and would have cut the return from 15.2% to 0.5% a year with the spare money in cash, or 12.1% with it in the S&amp;P 500. Its judgement calls can't be tested on the past.</p>"""
lead=(f"<b>Buy point today:</b> {', '.join(r['s'] for r in clear)}, near today's close." if clear else "<b>Nothing to buy today.</b> "+("No stock on the list has been cleared by your committee." if J["official"] else "This is a preview. The first official list is set after the close on Dec 31."))
sell=[f"{r['s']} (hit its safety stop)" for r in hit]+([f"{s} (dropped from the ranking)" for s in J["dropped"]] if J["official"] and len(e)<=1 else [])
def table(fn):
    n=len(R); fig=plt.figure(figsize=(7,.62+.255*n)); ax=fig.add_axes([0,0,1,1]); ax.axis("off"); ax.set_xlim(0,100); ax.set_ylim(n+1.4,-1)
    H=[(1,"left","Stock"),(47,"right","Close"),(55,"right","Day"),(67,"right","Safety stop"),(75,"right","P/E"),(77,"left","Committee"),(89,"left","Status")]
    for x,a,t in H: ax.text(x,0,t,ha=a,va="center",fontsize=8,fontweight="bold")
    for i,r in enumerate(R,1):
        ax.axhline(i-.5,color=GRID,lw=.7); short={"Waiting for entry":"Waiting","Preview only":"Preview","Paper-held":"Paper","STOPPED OUT":"STOPPED","Cleared: buy":"BUY","Cleared earlier":"Cleared","Don't buy (committee)":"Don't buy"}[r["act"]]
        ax.text(1,i,r["s"],va="center",fontsize=8.5,fontweight="bold"); ax.text(9,i,r["name"][:30],va="center",fontsize=8,color=MUT)
        for (x,a,_),v in zip(H[1:],(f"${m(r['c'])}",f"{r['chg']:+.1f}%",f"${m(r['stop'])}",m(r["pe"],"{:,.1f}"),r["v"],short)): ax.text(x,i,v,ha=a,va="center",fontsize=8)
    fig.savefig(O+fn,dpi=150); plt.close(fig)
table("chart_6_all.png")
sec=""
for i,r in enumerate(top):
    q=C.get(r["s"]); quick="quick check" in q["deciding_factors"] if q else False; note=f"<p><b>{'Quick check' if quick else 'Committee'}: {r['v']}</b> ({q['date']}{', not a full review' if quick else ', confidence '+q['confidence']}). {q['deciding_factors'].split('] ',1)[-1].replace(' | ','; ')}.</p>" if q else "<p><b>Committee:</b> not checked yet, so it isn't a buy.</p>"
    b=r["ent"] or r["c"]; sec+=f"<h3>{r['s']}: {r['name']}</h3>{note}<img src='cid:att{i}' width='640' alt='{r['s']} chart'><p><b>Buy:</b> "+("next close, only if the committee says BUY" if not r["ent"] else f"paper entry was ${r['ent']:,.2f}")+f". <b>Sell:</b> when the monthly ranking drops it, or at ${r['stop']:,.2f} (25% below {'entry' if r['ent'] else 'the last close; reset to 25% below your actual entry'}).<br>Chart: {'above' if r['c']>r['m50'] else 'below'} its 50-day average (${m(r['m50'])}) and {'above' if r['c']>r['m200'] else 'below'} its 200-day (${m(r['m200'])}); RSI {r['rsi']:.0f}; {100*(1-r['c']/r['hi']):.0f}% below its 52-week high.<br>Financials: P/E {m(r['pe'],'{:.1f}')}, free cash flow yield {pc(r['fcf'])}, return on equity {pc(r['roe'])}, market value ${r['cap']/1e9:,.1f}bn.</p>"
html=f"""<div style="font-family:Arial;max-width:680px"><h2>Stock model: {day:%A, %B %d, %Y} close</h2><p>Paper test. Unproven model. No orders are placed.</p><p>{lead}</p><p><b>Sell alerts:</b> {'; '.join(sell) if sell else 'none'}.</p>{pl}
{sec}<h3>All {len(R)} picks</h3><img src="cid:att6" width="640" alt="Table of all picks">
{rules}
<h3>How the model has done</h3><img src="cid:att5" width="640" alt="Backtest against the S&amp;P 500"><p>In testing it made 15.2% a year against 13.1% for the S&amp;P 500 (2014 to 2026), but fell 34% at worst and trailed by 22 points in 2021. Without 2020 it trails the S&amp;P 500 (12.3% against 12.7%). The gap is small enough to be luck, and failed companies are mostly missing from the data.</p>
<p><b>Why these buy and sell points:</b> on 1,965 past picks, waiting for a dip, a breakout or a moving-average signal never clearly beat buying at the next close. A 15% stop cut the return from 15.2% to 10.8% a year; a 25% stop cut it to 14.7%.</p><p>Rankings from {asof:%b %d, %Y}. Prices: Yahoo Finance. Financials: SEC filings. Research only, not investment advice. To stop these emails, tell Claude or turn off the scheduled task.</p></div>"""
open(O+"email.html","w").write(html); open(O+"summary.txt","w").write(f"Stock model {day:%b %d}: "+("buy "+", ".join(r["s"] for r in clear) if clear else "nothing to buy")+("; sell "+", ".join(sell) if sell else "")+"\n")
print(open(O+"summary.txt").read(),"session",day.date(),"| next for committee:",next((r["s"] for r in R if r["v"] in("Not checked","Check expired") and not r["hit"]),"none")); print("attachments in order:",sorted(f for f in os.listdir(O) if f.endswith("png")))
