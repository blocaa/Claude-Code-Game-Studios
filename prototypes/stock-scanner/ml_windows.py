# LOCKED BEFORE RESULTS. Same learner/settings/portfolio as ml.py ("trees"), all features. Only the training window and first year change.
# Windows: all history, last 5 years, last 3 years. Retrained each January. First forecasts Jan 2014. Averaged over 5 random 80% company subsets so no single lucky fit decides.
# PASS: ahead of SPY and equal weight in 2014-19 AND 2020-26 with t>3.  Also reported: 2016-20 / 2021-26, each year, and 100 holdings.
import sys; from backtest import *
import backtest as bt; from sklearn.ensemble import HistGradientBoostingRegressor as H; from concurrent.futures import ProcessPoolExecutor
FE=[k for k in d.columns if k[:2] in("v_","q_","m_","r_","t_","x_")]; X=pd.DataFrame({c:(pr(c)-.5).astype("float32") for c in FE}); y=pr("ret")-.5; T_=lambda Y:pd.Timestamp(Y-1,12,20)
def job(a):
    w,seed=a; ids=d.cik.unique(); keep=d.cik.isin(np.random.default_rng(seed).choice(ids,int(.8*len(ids)),replace=False)); s=pd.Series(np.nan,d.index)
    for Y in range(2014,2027):
        tr_=(d.date<T_(Y))&(d.date>=T_(Y-w))&y.notna()&keep; te=(d.date>=T_(Y))&((d.date<T_(Y+1))|(Y==2026))
        s[te]=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(X[tr_],y[tr_]).predict(X[te])
    return s.groupby(d.date).rank(pct=True)
if __name__=="__main__":
    J=[(w,s) for w in(30,5,3) for s in range(1,6)]
    with ProcessPoolExecutor(4) as ex_: R=list(ex_.map(job,J))
    S0=T_(2014); b=spy[(spy.index>=S0)&(spy.index<last)]; e=ew.reindex(b.index); an=lambda v:100*((1+v).prod()**(12/len(v))-1); print(f"SPY {an(b):.1f}  equal weight {an(e):.1f}")
    for w in(30,5,3):
        d["z"]=pd.concat([r for r,j in zip(R,J) if j[0]==w],axis=1).mean(axis=1); d[f"w{w}"]=d.z
        for n,k,c in((30,90,8),(100,300,26)):
            r,t,h=port("z",n,k,c); r=r.reindex(b.index); f=r-b; g=r-e; q=lambda z,a,o:1200*z[(z.index>=T_(a))&(z.index<T_(o))].mean(); eq=(1+r).cumprod()
            print(f"train {'all' if w==30 else w}y hold {n}: {an(r):5.1f}%/yr drop {100*(eq/eq.cummax()-1).min():.0f}% | vs SPY 14-19 {q(f,2014,2020):+.1f} 20-26 {q(f,2020,2028):+.1f} t {f.mean()/f.std()*len(f)**.5:.1f} | 16-20 {q(f,2016,2021):+.1f} 21-26 {q(f,2021,2028):+.1f} | vs EW {q(g,2014,2020):+.1f} {q(g,2020,2028):+.1f} t {g.mean()/g.std()*len(g)**.5:.1f} | turn {100*t:.0f}%")
            if n==30: print("    by year vs SPY",((1+r).groupby((r.index+pd.Timedelta(days=12)).year).prod()-(1+b).groupby((b.index+pd.Timedelta(days=12)).year).prod()).mul(100).round(0).astype(int).to_dict())
    d[["cik","sym","date","w30","w5","w3"]].to_pickle(B+"mlwin.pkl")
