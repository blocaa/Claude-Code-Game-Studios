import os
# LOCKED BEFORE RESULTS. Part 1: sector-fund rotation (real funds, so no missing-company bias). Monthly, hold top 3 of the available Select Sector SPDRs, equal weight, 5 bp a side.
# Signals: 12-1 month, 6-month, 1-month return; money flow = 63-day sum(close-location * $volume)/sum($volume); volume share = 63-day $volume share vs prior 252 days. PASS: beats SPY in 2000-12 AND 2013-26, t>3.
import json,numpy as np,pandas as pd
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"data",""); X={}
for s in "XLK XLF XLE XLV XLI XLY XLP XLU XLB XLRE XLC".split():
    r=json.load(open(B+f"etf/S_{s}.json"))["chart"]["result"][0]; q=r["indicators"]["quote"][0]; X[s]=pd.DataFrame(dict(a=r["indicators"]["adjclose"][0]["adjclose"],c=q["close"],h=q["high"],l=q["low"],v=q["volume"]),index=pd.to_datetime([t//86400 for t in r["timestamp"]],unit="D"),dtype=float)
    X[s]=X[s][~X[s].index.duplicated()]
W=lambda k:pd.DataFrame({s:x[k] for s,x in X.items()}); a,c,h,l,v=(W(k) for k in "achlv"); z=np.load(B+"pxl/SPY.npz"); S=pd.Series(z["a"],index=pd.to_datetime(z["t"],unit="D")).reindex(a.index).ffill(); dv=c*v
clv=((2*c-h-l)/(h-l).where(h>l)).fillna(0)
sig={"12-month return":a.shift(21)/a.shift(252)-1,"6-month return":a/a.shift(126)-1,"1-month return":a/a.shift(21)-1,"money flow":(clv*dv).rolling(63).sum()/dv.rolling(63).sum(),"volume share rising":(dv.rolling(63).sum().div(dv.rolling(63).sum().sum(axis=1),axis=0))/(dv.rolling(252).sum().div(dv.rolling(252).sum().sum(axis=1),axis=0))-1}
me=a.groupby(a.index.to_period("M")).tail(1).index; R=a.reindex(me).pct_change(fill_method=None).shift(-1); sp=S.reindex(me).pct_change().shift(-1); ok=a.shift(252).reindex(me).notna()
an=lambda r:100*((1+r).prod()**(12/len(r))-1); T=pd.Timestamp("2012-12-15"); K=me[(me>="1999-12-20")][:-1]
def rep(n,r):
    r=r[K];b=sp[K];f=r-b; m=K<T; e=(1+r).cumprod(); print(f"{n:22s}{an(r):5.1f}%/yr drop {100*(e/e.cummax()-1).min():.0f}% | vs SPY 2000-12 {an(r[m])-an(b[m]):+.1f}, 2013-26 {an(r[~m])-an(b[~m]):+.1f}, t {f.mean()/f.std()*len(f)**.5:.1f}")
rep("SPY",sp); ew=R.where(ok).mean(axis=1); rep("All sectors equally",ew)
for n,s in sig.items():
    s=s.reindex(me).where(ok); o={};H={}
    for d in K:
        t=s.loc[d].dropna().nlargest(3).index; w={x:1/3 for x in t}; o[d]=R.loc[d,t].mean()-.0005*sum(abs(w.get(x,0)-H.get(x,0)) for x in set(w)|set(H)); H=w
    rep("Top 3: "+n,pd.Series(o))
