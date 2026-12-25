# Robustness of the ML model only. Same learner and settings; each seed trains on a random 70% of companies.
import sys; from backtest import *
import backtest as bt; from sklearn.ensemble import HistGradientBoostingRegressor as H
from concurrent.futures import ProcessPoolExecutor
bt.CUT=pd.Timestamp("2021-01-01"); FE=[k for k in d.columns if k[:2] in("v_","q_","m_","r_","t_","x_")]; X=pd.DataFrame({c:(pr(c)-.5).astype("float32") for c in FE}); y=pr("ret")-.5
S0=pd.Timestamp("2015-12-20"); sp=spy[spy.index>=S0]; e=ew[ew.index>=S0]
def score(seed):
    rng=np.random.default_rng(seed); ids=d.cik.unique(); keep=set(rng.choice(ids,int(.7*len(ids)),replace=False)) if seed else set(ids); inn=d.cik.isin(keep); s=pd.Series(np.nan,d.index)
    for Y in range(2016,2027):
        a=(d.date<pd.Timestamp(Y-1,12,20))&y.notna()&inn; te=(d.date>=pd.Timestamp(Y-1,12,20))&(d.date<pd.Timestamp(Y,12,20)) if Y<2026 else d.date>=pd.Timestamp(2025,12,20)
        s[te]=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(X[a],y[a]).predict(X[te])
    return s
def job(seed):
    s=score(seed); d["z"]=s; o=[]
    for n,k,c in((30,90,8),(50,150,13),(100,300,26)):
        r,t,h=port("z",n,k,c); r=r[r.index>=S0]; q=r[r.index<last]; b=sp[q.index]; ann=lambda v:100*((1+v).prod()**(12/len(v))-1); df=q-b; m=q.index>=bt.CUT
        o.append((n,ann(q)-ann(b),1200*df[~m].mean(),1200*df[m].mean(),df.mean()/df.std()*len(df)**.5))
    return seed,o,s
if __name__=="__main__":
    with ProcessPoolExecutor(4) as ex_: R=list(ex_.map(job,range(8)))
    print("ML minus SPY per year after costs: [holdings] compound gap, 2016-20, 2021-26, t")
    for s,o,_ in R: print("full data" if s==0 else f"subset {s}", " ".join(f"[{n}] {a:+5.1f} {b:+5.1f} {c:+5.1f} t{t:4.1f} |" for n,a,b,c,t in o))
    d["ens"]=pd.concat([x[2].groupby(d.date).rank(pct=True) for x in R[1:]],axis=1).mean(axis=1)
    for n,k,c in((30,90,8),(100,300,26)):
        r,t,h=port("ens",n,k,c); r=r[r.index>=S0]; print("average of 7 subsets",n,st(r),"| vs SPY",ex(r,sp),"by year",((1+(r[r.index<last])).groupby(r[r.index<last].index.year).prod()-(1+sp[sp.index<last]).groupby(sp[sp.index<last].index.year).prod()).mul(100).round(0).to_dict())
    # random picking with similar turnover style: fixed random scores drifting slowly
    g=[];rng=np.random.default_rng(1); M=d[d.date>=S0].pivot_table(index="date",columns="cik",values="ret")
    M=M[M.index<last]; A=M.values; b=sp[M.index].values
    for _ in range(3000):
        tot=0;x=[]
        for i in range(len(A)):
            if i%8==0: c=rng.choice(np.where(~np.isnan(A[i]))[0],30,replace=False)
            x.append(np.nanmean(A[i,c]))
        x=np.array(x); g.append(100*((1+x).prod()**(12/len(x))-1)-100*((1+b).prod()**(12/len(b))-1))
    g=np.array(g); print("random 30-stock portfolios vs SPY: median %+.1f, 95th pct %+.1f, share at +3.5 or better %.1f%%"%(np.median(g),np.percentile(g,95),100*(g>=3.5).mean()))
    m=R[0][2]; d["z"]=m; r,t,h=port("z"); w=d[d.date>=S0]; c={}
    for x,ks in h.items():
        if x>=S0 and x<last:
            q=w[w.date==x].set_index("cik")
            for k in ks: c[q.sym[k]]=c.get(q.sym[k],0)+q.ret.fillna(0)[k]/30
    print("largest contributors, %",[(a,round(100*b)) for a,b in sorted(c.items(),key=lambda z:-z[1])[:8]],"total",round(100*sum(c.values())))
