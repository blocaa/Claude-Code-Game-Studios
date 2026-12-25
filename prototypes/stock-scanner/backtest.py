# LOCKED BEFORE RESULTS. Universe: 1000 largest currently listed US companies each month (cap>=$300M, >=$2M/day).
# Theme score = mean of within-month percentile ranks, value and quality ranked inside broad industry groups.
#   Value: EBITDA/EV, FCF/P, E/P, B/P.  Quality: gross profit/assets, CFO/assets, ROE, low accruals, low asset growth.
#   Momentum: 12-1 month return, nearness to 52-week high.  Low risk: 1-year volatility.
# MODEL = equal weight of the 4 themes. Hold 30 equal-weighted; sell only when rank falls below 90; max 8 per industry group.
# Trades at month-end close after signal; 15 bp per side. TREND = same, in T-bills when SPY < its 10-month average.
# PASS: beats the equal-weight universe (same survivor bias) after costs in 2012-2018 AND 2019-2026, t>3 full-sample.
import numpy as np,pandas as pd,json,sys,os
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"data",""); COST=.0015
d=pd.read_pickle(B+"panel.pkl"); d=d[d.adv*252/d.cap>.10]; d=d[d.groupby("date").cap.rank(ascending=False)<=1000].copy()
def ig(s):
    for a,b,n in((100,999,"Staples"),(1300,1399,"Energy"),(2900,2999,"Energy"),(2000,2199,"Staples"),(2830,2836,"Health"),(3840,3851,"Health"),(8000,8099,"Health"),(3570,3579,"Tech"),(3660,3692,"Tech"),(7370,7379,"Tech"),(4800,4899,"Telecom"),(4900,4949,"Utilities"),(6500,6799,"RealEstate"),(6000,6499,"Financials"),(5000,5999,"Retail"),(7000,7999,"Services")):
        if a<=s<=b: return n
    return "Industrial"
d["ig"]=d.sic.map(ig); d.loc[d.sic.between(6700,6799)&(d.sic!=6798),"ig"]="Financials"
pr=lambda c,g=("date",):d.groupby(list(g))[c].rank(pct=True)
V=["v_ebitda","v_fcf","v_ey","v_bm"];Q=["q_gpa","q_cfoa","q_roe","q_accr","q_growth"]
R=pd.DataFrame({c:pr(c,("date","ig")) for c in V+Q}|{c:pr(c) for c in("m_12_1","m_hi","r_vol")})
d["Value"]=R[V].mean(axis=1);d["Quality"]=R[Q].mean(axis=1);d["Momentum"]=R[["m_12_1","m_hi"]].mean(axis=1);d["LowRisk"]=R.r_vol
T=["Value","Quality","Momentum","LowRisk"]
for t in T: d[t]=pr(t)
d["MODEL"]=d[T].mean(axis=1,skipna=False)
def etf(s):
    p=json.load(open(B+f"etf/{s}.json")); return pd.Series(p["a"],index=pd.to_datetime(p["t"],unit="D"))
dates=sorted(d.date.unique()); S=etf("SPY"); bil=etf("BIL"); me=S.reindex(dates).ffill()
spy=(me.shift(-1)/me-1); cash=bil.reindex(dates,method="ffill").pipe(lambda x:x.shift(-1)/x-1)
mo=S.groupby(S.index.to_period("M")).last(); tr=(mo>mo.rolling(10).mean()); trend=pd.Series([bool(tr[pd.Timestamp(x).to_period("M")]) for x in dates],dates)
def port(score,n=30,keep=90,cap=8,cost=COST,sub=None):
    H={};out=[];to=[];hold={}
    for x,g in d.groupby("date"):
        g=g.dropna(subset=[score]); 
        if len(g)<100: out.append((x,np.nan));continue
        g=g.sort_values(score,ascending=False); rk=dict(zip(g.cik,range(1,len(g)+1))); I=dict(zip(g.cik,g.ig)); r=dict(zip(g.cik,g.ret.fillna(0)))
        k=[c for c in H if rk.get(c,9e9)<=keep]; cnt={}
        for c in k: cnt[I[c]]=cnt.get(I[c],0)+1
        for c in g.cik:
            if len(k)>=n: break
            if c in k or cnt.get(I[c],0)>=cap: continue
            k.append(c);cnt[I[c]]=cnt.get(I[c],0)+1
        w={c:1/len(k) for c in k}; tv=sum(abs(w.get(c,0)-H.get(c,0)) for c in set(w)|set(H))
        gr=sum(w[c]*r[c] for c in k); out.append((x,gr-tv*cost));to.append(tv/2); z={c:w[c]*(1+r[c]) for c in k}; s=sum(z.values()); H={c:v/s for c,v in z.items()}; hold[x]=k
    return pd.Series(dict(out)),np.mean(to[1:]),hold
ew=d.groupby("date").ret.mean(); last=dates[-1]; CUT=pd.Timestamp("2019-01-01")
def st(r,b=None):
    r=r.dropna(); r=r[r.index<last]; y=len(r)/12; c=(1+r).cumprod(); s=f"{100*(c.iloc[-1]**(1/y)-1):5.1f}%/yr vol {100*r.std()*12**.5:4.1f} Sharpe {((r-cash.reindex(r.index)).mean()/(r-cash.reindex(r.index)).std()*12**.5):4.2f} maxDD {100*((c/c.cummax().clip(lower=1))-1).min():4.0f}%"
    return s
def ex(r,b):
    e=(r-b).dropna(); e=e[e.index<last]; f=lambda z:1200*z.mean(); return f"excess {f(e[e.index<CUT]):+5.1f} / {f(e[e.index>=CUT]):+5.1f} %/yr (to 2018 / since 2019), t={e.mean()/e.std()*len(e)**.5:5.2f}"
if __name__=="__main__":
    print("months",len(dates),dates[0],last,"names/month",d.groupby("date").size().describe()[["min","mean"]].to_dict())
    print("SPY        ",st(spy)); print("EW universe",st(ew),"| vs SPY",ex(ew,spy))
    m,t,h=port("MODEL"); print("MODEL      ",st(m),"| vs EW",ex(m,ew),"| vs SPY",ex(m,spy),f"turnover {100*t:.0f}%/mo")
    sw=trend.astype(int).diff().abs().fillna(0)*COST; tm=m.where(trend,cash)-sw; print("MODEL+TREND",st(tm),"| vs EW",ex(tm,ew)); ts=spy.where(trend,cash)-sw; print("SPY+TREND  ",st(ts),"| vs SPY",ex(ts,spy))
    for x in T:
        r,t,_=port(x); print(f"{x:11s}",st(r),"| vs EW",ex(r,ew),f"turnover {100*t:.0f}%")
    print("\nEvery signal alone, top 20% of universe minus universe, before costs (monthly rebalance); and top minus bottom 20%")
    for c in [k for k in d.columns if k[:2] in("v_","q_","m_","r_","t_","x_")]:
        p=pr(c); a=d[p>.8].groupby("date").ret.mean()-ew; b=d[p>.8].groupby("date").ret.mean()-d[p<=.2].groupby("date").ret.mean(); print(f"{c:10s} long-only {ex(a,0*a)} | long-short {ex(b,0*b)}")
    y=lambda r:((1+r[r.index<last]).groupby(r[r.index<last].index.year).prod()-1).mul(100).round(0).astype(int).to_dict(); print("\nby year (return month after signal) MODEL",y(m),"\nEW",y(ew),"\nSPY",y(spy))
    pd.to_pickle((m,tm,ew,spy,h),B+"res.pkl")
