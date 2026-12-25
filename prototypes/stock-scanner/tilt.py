# LOCKED BEFORE RESULTS: 2 constructions x 4 scores = 8 tests, all reported. Cost 15 bp per side of turnover.
#  TILT: 500 largest; weight = market cap x (0 for bottom 30% of score, 1 middle, 2 top 30%); buffer: multiplier changes only if rank moves >5 pts past its line.
#  BIG50: 50 best scores among the 200 largest, cap-weighted, max 10% each; sell when rank falls past 80.
# Benchmark = cap-weighted 500 largest from the same data (same missing-company bias). PASS: ahead in BOTH halves after costs, t>3; t>2 "promising". Must also beat SPY.
import sys; from backtest import *
d["QVM"]=d[["Quality","Value","Momentum"]].mean(axis=1); d["QM"]=d[["Quality","Momentum"]].mean(axis=1)
cr=d.groupby("date").cap.rank(ascending=False); u=d[cr<=500].copy(); u200=d[cr<=200].copy()
def run(kind,s):
    H={};out={};to=[];st_={};top=[];keep=set()
    for x,g in (u if kind!="BIG50" else u200).groupby("date"):
        r=dict(zip(g.cik,g.ret.fillna(0))); cap=dict(zip(g.cik,g.cap)); 
        if kind=="CW": m={c:1. for c in cap}
        else:
            p=dict(zip(g.cik,g[s].rank(pct=True).fillna(.5)))
            if kind=="TILT":
                m={}
                for c,q in p.items():
                    o=st_.get(c); n=0. if q<=.3 else 2. if q>.7 else 1.
                    if o==0 and q<.35: n=0.
                    if o==2 and q>.65: n=2.
                    if o==1 and .25<q<=.75: n=1.
                    m[c]=n
                st_=m
            else:
                k=sorted(p,key=p.get,reverse=True); rk={c:i for i,c in enumerate(k)}; keep={c for c in keep if rk.get(c,999)<80}
                for c in k:
                    if len(keep)>=50: break
                    keep.add(c)
                m={c:1. for c in keep}
        w={c:cap[c]*m[c] for c in m if m[c]>0}; t=sum(w.values()); w={c:v/t for c,v in w.items()}
        if kind=="BIG50":
            for _ in range(20):
                f={c:min(v,.1) for c,v in w.items()}; e=1-sum(f.values()); b=sum(v for v in f.values() if v<.1)
                if e<1e-9 or b==0: break
                w={c:v+(e*v/b if v<.1 else 0) for c,v in f.items()}
        tv=sum(abs(w.get(c,0)-H.get(c,0)) for c in set(w)|set(H)); gr=sum(w[c]*r[c] for c in w); out[x]=gr-tv*COST; to.append(tv/2)
        z={c:w[c]*(1+r[c]) for c in w}; q=sum(z.values()); H={c:v/q for c,v in z.items()}; top.append(sum(sorted(w.values())[-10:]))
    run.weights=(x,w)
    return pd.Series(out),np.mean(to[1:]),np.mean(top)
if __name__=="__main__":
    cw,t,tp=run("CW",None); print("SPY                ",st(spy)); print("Cap-weighted 500   ",st(cw),"| vs SPY",ex(cw,spy),f"(gap = missing-company bias) top10 {100*tp:.0f}%")
    res={}
    for k in("TILT","BIG50"):
        for s in("QVM","QM","Momentum","MODEL"):
            r,t,tp=run(k,s); res[k,s]=r; e=(r-cw).dropna(); e=e[e.index<last]; b=np.cov(r[e.index],cw[e.index])[0,1]/cw[e.index].var()
            print(f"{k:6s}{s:9s}",st(r),"| vs same-data index",ex(r,cw),"| vs SPY",ex(r,spy),f"| turn {100*t:.0f}% beta {b:.2f} yrs ahead {int(((1+r[e.index]).groupby(e.index.year).prod()>(1+cw[e.index]).groupby(e.index.year).prod()).sum())}/16 top10 {100*tp:.0f}%")
    print("\nWhy the old model lagged SPY, simple average %/yr since 2019 | to 2018")
    f=lambda r:"%+.1f | %+.1f"%tuple(1200*z.mean() for z in(r[(r.index>=CUT)&(r.index<last)],r[r.index<CUT]))
    m=port("MODEL")[0]; print(" not owning by size (equal minus cap weight, whole universe)",f(ew-cw)); print(" stock selection (model minus equal weight)",f(m-ew)); print(" data bias (cap-weighted minus SPY)",f(cw-spy))
    mg=d[cr<=7].groupby("date").ret.mean(); rest=u[u.groupby("date").cap.rank(ascending=False)>7]; rest=rest.groupby("date").apply(lambda g:np.average(g.ret.fillna(0),weights=g.cap)); print(" 7 largest each month, equal weight",f(mg)," | other 493 cap-weighted",f(rest))
    pd.to_pickle((res,cw),B+"tilt.pkl")
