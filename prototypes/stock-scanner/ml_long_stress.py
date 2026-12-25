# Attempts to break the "all years" price-only result. Nothing is re-tuned; every check is reported.
import sys; from ml_long_history import *
import ml_long_history,json
def port2(d,sc,n=30,keep=90,cost=.0015,retc="ret",die=0.,seed=0):
    H_={};out={};to=[];rg=np.random.default_rng(seed); why={}
    for i,g in d.dropna(subset=[sc]).groupby("i"):
        g=g.sort_values(sc,ascending=False); r=dict(zip(g.cik,range(len(g)))); h=[c for c in H_ if r.get(c,9e9)<keep]
        for c in g.cik:
            if len(h)>=n: break
            if c not in h: h.append(c)
        W={c:1/n for c in h}; x=sum(abs(W.get(c,0)-H_.get(c,0)) for c in set(W)|set(H_)); to.append(x/2); q=g.set_index("cik")[retc].reindex(h).fillna(0)
        if die: q=q.where(rg.random(len(q))>die/12,-.8)
        out[i]=q.mean()-x*(cost(i) if callable(cost) else cost); e={c:W[c]*(1+q[c]) for c in h}; S=sum(e.values()); H_={c:v/S for c,v in e.items()}
        for c in h: why[c]=why.get(c,0)+(q[c]/n if D[i].year>=2003 else 0)
    return pd.Series(out),np.mean(to),why
if __name__=="__main__":
    d=pd.read_pickle(B+"old.pkl"); D=pd.Series(dt[ME])
    with ProcessPoolExecutor(4) as ex: R=list(ex.map(fit,[(99,s) for s in range(1,5)]))
    d["z"]=pd.concat(R,axis=1).mean(axis=1); L=ME; sp=pd.Series({k:SPY[L[k+1]]/SPY[L[k]]-1 for k in range(len(L)-1)}); yr=pd.Series({k:(D[k]+pd.Timedelta(days=12)).year for k in range(len(L))}); an=lambda v:100*((1+v).prod()**(12/len(v))-1)
    # one-day delay: buy the close after the signal, hold to the close after the next signal
    M=[]
    for c in d.cik.unique():
        q=np.load(B+f"pxl/{c}.npz"); s=pd.Series(q["a"],index=q["t"]); s=s[~s.index.duplicated()].reindex(CAL).ffill(limit=5).values; ii=np.minimum(np.array(L)+1,N-1); v=s[ii]; M.append(pd.DataFrame({"cik":c,"i":range(len(L)-1),"ret1":v[1:]/v[:-1]-1}))
    d=d.merge(pd.concat(M),on=["cik","i"],how="left"); d["cap1"]=d.ret.clip(upper=.5)
    er=((1993,2002),(2003,2012),(2013,2019),(2020,2026)); K=[k for k in range(len(L)-1) if yr[k]>=1993 and not np.isnan(sp[k])]; K3=[k for k in K if yr[k]>=2003]
    def f(n,r,rc="ret"):
        e=d.groupby("i")[rc].mean(); s=lambda v,a,b:v[[k for k in K if a<=yr[k]<=b]]; g=lambda b_,KK:(r-b_)[KK].mean()/(r-b_)[KK].std()*len(KK)**.5
        print(f"{n:34s}"+" ".join(f"{an(s(r,a,b)):5.1f}" for a,b in er)+f" | since 2003 {an(r[K3]):5.1f}, vs same cos. {1200*(r-e)[K3].mean():+.1f} t {g(e,K3):.1f}, vs SPY {1200*(r-sp)[K3].mean():+.1f} t {g(sp,K3):.1f}")
    print("yearly return by era: 1993-02, 2003-12, 2013-19, 2020-26"); f("SPY",sp)
    b,t,why=port2(d,"z"); f(f"base (turnover {100*t:.0f}%/mo)",b)
    f("one-day delay",port2(d,"z",retc="ret1")[0],"ret1"); f("cost 50bp to 2002, 25bp after",port2(d,"z",cost=lambda i:.005 if yr[i]<2003 else .0025)[0]); f("monthly gains capped at 50%",port2(d,"z",retc="cap1")[0],"cap1")
    f("100 holdings",port2(d,"z",100,300)[0]); f("skip its top 10 names",port2(d[~d.cik.isin([c for c,_ in sorted(why.items(),key=lambda q:-q[1])[:10]])],"z")[0])
    for x in(.02,.05,.08): f(f"{100*x:.0f}%/yr of picks fail (-80%)",sum(port2(d,"z",die=x,seed=s)[0] for s in range(4))/4)
    d["dip"]=d.t_bb.groupby(d.i).rank(pct=True); f("no ML: just most oversold",port2(d,"dip")[0])
    for s in range(4): d["o"]=R[s]; f(f"single fit {s+1}",port2(d,"o")[0])
    print("vs SPY by year",((1+b[K]).groupby(yr[K]).prod()-(1+sp[K]).groupby(yr[K]).prod()).mul(100).round(0).astype(int).to_dict())
    nm=lambda c:json.load(open(B+f"px/{c}.json"))["s"]; print("top contributors since 2003",[(nm(c),round(100*v)) for c,v in sorted(why.items(),key=lambda q:-q[1])[:8]],"of",round(100*sum(why.values())))
    # bias gauge: share of the picks (2011+) that come from the size-filtered live dataset; and drop within the picks
    d[["cik","i","date","z"]].to_pickle(B+"oldz.pkl")
