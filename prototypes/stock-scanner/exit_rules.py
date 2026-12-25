# LOCKED BEFORE RESULTS. User's rule: sell at +20%, stop at -15%, no time limit. 30 slots, 15 bp per side, 1000 largest US stocks.
# Rank entries: at each month end stocks are ranked; a free slot buys the best-ranked stock not held (from the top 90), at the next close. 21-session lockout after an exit.
# Event entries (earnings): a free slot buys the newest qualifying event at the close after the signal is known; signals older than 5 sessions expire.
# Exits use each day's low/high adjusted for dividends. Both hit same day = stop. Whole day below the stop = filled at that day's close (gap). Target fills at exactly +20%.
# Baseline: 40 random rankings, same exits. PASS: beats SPY and the 95th percentile of random, in 2012-18 AND 2019-26. Breakeven target share before costs = 15/35 = 42.9%.
import sys; from earnings_test import *; from concurrent.futures import ProcessPoolExecutor
K=len(ciks); Hi=np.full((N,K),np.nan); Lo=Hi.copy()
for c in ciks:
    p=json.load(open(B+f"px/{c}.json")); k=col[c]
    for t,a,cl,h,l in zip(p["t"],p["a"],p["c"],p["h"],p["l"]):
        if a and cl and h and l and t in idx: Hi[idx[t],k]=h*a/cl; Lo[idx[t],k]=l*a/cl
d["QM"]=d[["Quality","Momentum"]].mean(axis=1); d["QVM"]=d[["Quality","Value","Momentum"]].mean(axis=1)
G=[(me[j],np.array([col[c] for c in g.cik]),g) for j,(x,g) in enumerate(d.groupby("date"))]
START=int(np.searchsorted(CAL,(pd.Timestamp("2012-07-01")-pd.Timestamp("1970-01-01")).days))
def sim(kind,seed=None,up=1.20,dn=.85):
    rk={}; evs={}
    if kind in("REACT","SUE","BOTH"):
        for i,c,p in {"REACT":[e for e in rr if e[2]>=.9],"SUE":[e for e in rs if e[2]>=.9],"BOTH":both}[kind]: evs.setdefault(i,[]).append(col[c])
    else:
        rg=np.random.default_rng(seed)
        for i,ks,g in G:
            if kind=="RANDOM": rk[i]=list(rg.permutation(ks))[:90]
            else:
                s=g[kind].values; ok=~np.isnan(s); rk[i]=[int(x) for x in ks[ok][np.argsort(-s[ok],kind="stable")][:90]]
    pos={};lock={};cash=1.;eq=[];tr=[];cur=[];last_={}
    for i in range(START-25,N):
        if i>=START:
            for k in list(pos):
                e,val,b=pos[k]; a=A[i,k]
                if np.isnan(a):
                    if np.isnan(A[i:,k]).all(): cash+=e*b*val*(1-COST); tr.append((b,i,k,e-1,"gone")); del pos[k]
                    continue
                r=a/A[b,k]; lo=Lo[i,k]/A[b,k] if Lo[i,k]>0 else r; hi=Hi[i,k]/A[b,k] if Hi[i,k]>0 else r; x=None
                if lo<=dn: x,w=(r if hi<dn else dn),"stop"
                elif hi>=up: x,w=up,"target"
                if x: cash+=val*b*0+val*x*(1-COST); tr.append((b,i,k,x-1,w)); del pos[k]; lock[k]=i
                else: pos[k][0]=r
            E=cash+sum(v[0]*v[1] for v in pos.values())
            free=30-len(pos)
            if free>0:
                C=cur if rk else [k for j in range(i-1,i-6,-1) for k in evs.get(j,())]
                for k in C:
                    if free<=0: break
                    if k in pos or i-lock.get(k,-99)<21 or np.isnan(A[i,k]) or not U[i,k]: continue
                    z=min(E/30,cash)
                    if z<E/120: break
                    cash-=z; pos[k]=[1.,z*(1-COST),i]; free-=1
            eq.append(cash+sum(v[0]*v[1] for v in pos.values()))
        if i in rk: cur=rk[i]
    q=pd.Series(eq,Dt[START:]); r=q.pct_change().fillna(0); s=sd_.reindex(r.index); m=(r-s).resample("ME").sum(); y=lambda z:100*((1+z).prod()**(252/len(z))-1)
    T_=[t for t in tr if t[4]!="gone"]; f=r.index<CUT
    return dict(kind=kind,ret=y(r),a=y(r[f])-y(s[f]),b=y(r[~f])-y(s[~f]),t=m.mean()/m.std()*len(m)**.5,dd=100*(q/q.cummax()-1).min(),vol=100*r.std()*252**.5,n=len(T_),hit=100*np.mean([t[4]=="target" for t in T_]),days=np.mean([t[1]-t[0] for t in T_]),avg=100*np.mean([t[3] for t in T_]),gap=100*np.mean([t[3]<dn-1-1e-9 for t in T_]),spy=y(s))
def f(a): return sim(*a)
if __name__=="__main__":
    KS=["MODEL","Quality","Value","Momentum","LowRisk","QM","QVM","REACT","SUE","BOTH"]
    with ProcessPoolExecutor(4) as ex: R=list(ex.map(f,[(k,) for k in KS]+[("RANDOM",s) for s in range(40)],chunksize=2))
    x=pd.DataFrame(R[len(KS):]); q=x[["ret","a","b"]].quantile(.95); print(f"SPY {R[0]['spy']:.1f}%/yr | drop {100*((1+sd_[sd_.index>=S0]).cumprod()/(1+sd_[sd_.index>=S0]).cumprod().cummax()-1).min():.0f}%")
    print("RANDOM median",x.drop(columns="kind").median().round(1).to_dict(),"\n  95th pct",q.round(1).to_dict())
    for r in R[:len(KS)]: print(f"{r['kind']:9s}{r['ret']:5.1f}%/yr | vs SPY {r['a']:+5.1f} / {r['b']:+5.1f} t {r['t']:+.1f} | drop {r['dd']:.0f}% vol {r['vol']:.0f} | trades {r['n']} target first {r['hit']:.1f}% avg {r['avg']:+.2f}% days {r['days']:.0f} gapped {r['gap']:.0f}% | beats random {100*(x.ret<r['ret']).mean():.0f}%","PASS" if min(r['a'],r['b'])>0 and r['a']>q.a and r['b']>q.b else "fail")
