"""Paper record of the learning model, three ways: all 30 picks, committee BUYs only, and SPY. Places no orders.
  python3 ml_track.py     downloads new prices into ml_prices.csv and prints the comparison (daily.py also does this)
RULES, FIXED BEFORE THE FIRST OFFICIAL LIST. Do not change them during the paper test.
- Both versions trade at the first close after a list is logged, 1/30 of the portfolio per stock, 15 bp a side, dividends included.
- All picks: buys the whole list. Committee: buys only on a BUY from committee.csv, at the first close after the price the verdict used.
  A BUY can be used for 30 days and only while the stock is on the list. Money without a BUY stays in cash and earns nothing.
- Both sell when a new list drops the stock, or at a 25% stop below entry (at the day's high if it opens lower and never recovers).
  A stopped stock stays out for 80 days and its share stays in cash until the next list. A later WATCH or NO does not sell.
- ml_prices.csv is append-only daily changes, so a delisted stock keeps its history. If a price stops arriving the value freezes and a
  warning shows: add the final row by hand (tr = 0 if the shares became worthless)."""
import os,csv,json,time
import pandas as pd
HERE=os.environ.get("ML_DIR") or os.path.dirname(os.path.abspath(__file__)); N,STOP,COST=30,.25,.0015
path=lambda f:os.path.join(HERE,f); rows=lambda f:list(csv.DictReader(open(path(f)))) if os.path.exists(path(f)) else []
def lists():
    L={}
    for r in rows("ml_log.csv"): L.setdefault(pd.Timestamp(r["date"]),[]).append(r["symbol"])
    return dict(sorted(L.items()))
def buys(): return [(r["ticker"],pd.Timestamp(r["flag_date"]),pd.Timestamp(r["date"])) for r in rows("committee.csv") if r["verdict"]=="BUY" and r["status"]!="void"]
def fetch(s):
    from data import get
    r=json.loads(get(f"https://query1.finance.yahoo.com/v8/finance/chart/{s}?interval=1d&range=1y&events=split","Mozilla/5.0"))["chart"]["result"][0]; q=r["indicators"]["quote"][0]
    f=pd.DataFrame({"c":q["close"],"h":q["high"],"l":q["low"],"a":r["indicators"]["adjclose"][0]["adjclose"]},index=pd.to_datetime([t//86400 for t in r["timestamp"]],unit="D"),dtype=float).dropna(); t=pd.Timestamp.now(tz="America/New_York")
    if t.hour<16 and f.index[-1].date()==t.date(): f=f.iloc[:-1]
    f=f[~f.index.duplicated()]; p=f.c.shift(1); return pd.DataFrame({"tr":f.a/f.a.shift(1),"pr":f.c/p,"lo":f.l/p,"hi":f.h/p}).dropna()
def update(L):
    ds=sorted(L); want=["SPY"]+sorted(set(L[ds[-1]])|set(L[ds[-2]] if len(ds)>1 else [])); have={}; bad=[]; new=not os.path.exists(path("ml_prices.csv"))
    for r in rows("ml_prices.csv"): have[r["symbol"]]=max(have.get(r["symbol"],""),r["date"])
    out=[]
    for s in want:
        try: f=fetch(s)
        except Exception: bad.append(s); continue
        out+=[[f"{t:%Y-%m-%d}",s]+[f"{v:.6f}" for v in x] for t,x in zip(f.index,f.values) if t>ds[0] and f"{t:%Y-%m-%d}">have.get(s,"")]; time.sleep(.1)
    with open(path("ml_prices.csv"),"a",newline="") as fh:
        o=csv.writer(fh,lineterminator="\n")
        if new: o.writerow("date symbol tr pr lo hi".split())
        o.writerows(sorted(out))
    return bad
def sim(L,rel,days,B=None):      # B=None: whole list. Otherwise only the BUY verdicts in B.
    cash,H,bar,used,val,inv=1.0,{},{},set(),{},{}; cur=None; todo=sorted(L)
    for t in days:
        for s in list(H):
            tr,pr,lo,hi=rel.get((t,s),(1,1,1,1)); v,p=H[s]
            if p*lo<=1-STOP: cash+=v*min(1-STOP,p*hi)/p*(1-COST); del H[s]; bar[s]=t+pd.Timedelta(days=80)
            else: H[s]=(v*tr,p*pr)
        tot=lambda:cash+sum(v for v,_ in H.values())
        due=[x for x in todo if x<t]
        if due:
            cur=L[due[-1]]; todo=[x for x in todo if x>=t]
            go=[s for s in cur if s in H or (B is None and bar.get(s,t)<=t)]; tgt=tot()/N; old={s:v for s,(v,_) in H.items()}
            fee=COST*sum(abs((tgt if s in go else 0)-old.get(s,0)) for s in set(go)|set(old)); tgt=(tot()-fee)/N; cash=tot()-fee-tgt*len(go); H={s:(tgt,H[s][1] if s in H else 1.0) for s in go}
        for i,(s,f,d) in enumerate(B or []):
            if cur and i not in used and f<t and d<=t and (t-d).days<=30 and s in cur and s not in H and bar.get(s,t)<=t: used.add(i); x=min(tot()/N,cash/(1+COST)); cash-=x*(1+COST); H[s]=(x,1.0)
        val[t]=tot(); inv[t]=1-cash/tot()
    return pd.Series(val),pd.Series(inv),H
def report(download=True):
    L=lists()
    if not L: return None
    bad=update(L) if download else []; P=rows("ml_prices.csv"); rel={(pd.Timestamp(r["date"]),r["symbol"]):tuple(float(r[k]) for k in("tr","pr","lo","hi")) for r in P}
    days=sorted(t for t,s in rel if s=="SPY" and t>min(L))
    if not days: return None
    m,_,Hm=sim(L,rel,days); g,ig,Hg=sim(L,rel,days,buys()); s=pd.Series([1.0]+[rel[(t,"SPY")][0] for t in days[1:]],days).cumprod()
    stale=sorted(x for x in Hm if (days[-1],x) not in rel); gap=(m/m.shift(252)-s/s.shift(252)).dropna(); dd=lambda v:100*(v/v.cummax()-1).min()
    return dict(start=days[0],end=days[-1],sessions=len(days),model=100*(m.iloc[-1]-1),committee=100*(g.iloc[-1]-1),spy=100*(s.iloc[-1]-1),held=len(Hg),invested=100*ig.iloc[-1],avg_invested=100*ig.mean(),drop=[dd(v) for v in(m,g,s)],stopped=bool(len(gap) and gap.min()<-.10),missing=sorted(set(stale)|{x for x in bad if x in Hm or x=="SPY"}))
if __name__=="__main__":
    r=report()
    if not r: print("No official list with a completed session yet. Nothing to track.")
    else:
        print(f"{r['start']:%Y-%m-%d} to {r['end']:%Y-%m-%d}, {r['sessions']} sessions")
        for n,k,i in(("All 30 picks","model",0),("Committee BUYs only","committee",1),("SPY","spy",2)): print(f"{n:22s}{r[k]:+7.2f}%  worst drop {r['drop'][i]:.1f}%")
        print(f"Committee version: {r['held']} stocks, {r['invested']:.0f}% invested now, {r['avg_invested']:.0f}% on average"); print("DROP THE MODEL: more than 10 points behind SPY over 12 months" if r["stopped"] else "Drop rule not reached"); print("Prices missing:",", ".join(r["missing"]) or "none")
