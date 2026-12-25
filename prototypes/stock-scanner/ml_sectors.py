# LOCKED BEFORE RESULTS. Part 2: the learning model (all past years, 5 random 80% subsets, tests 2014-26, 30 stocks) with sector signals.
#  BASE; +SECTOR = base plus 7 sector inputs; LEADERS = base picks only from the half of industries with the best 6-month return; +SECTOR LEADERS = both. 3 new tests.
# Sector inputs from 16 industry groups, value-weighted: 1, 6, 12-month return, share of stocks above 200-day average, change in share of all trading, stock 6m minus group 6m, stock 1m minus group 1m.
# PASS: ahead of SPY in 2014-19 AND 2020-26, t>3.
import sys; from backtest import *; from sklearn.ensemble import HistGradientBoostingRegressor as H; from concurrent.futures import ProcessPoolExecutor
FE=[k for k in d.columns if k[:2] in("v_","q_","m_","r_","t_","x_")]; T_=lambda Y:pd.Timestamp(Y-1,12,20)
g=d.assign(w=d.cap,x=d.cap*d.ret.fillna(0),ab=(d.t_ma200>0)*1.).groupby(["ig","date"]).agg(x=("x","sum"),w=("w","sum"),ab=("ab","mean"),adv=("adv","sum")); r=(g.x/g.w).unstack(0).shift(1); A=g.adv.unstack(0); A=A.div(A.sum(axis=1),axis=0); cu=(1+r.fillna(0)).cumprod()
G={"g1":r,"g6":cu/cu.shift(6)-1,"g12":cu/cu.shift(12)-1,"gab":g.ab.unstack(0),"gfl":A/A.shift(6)-1}; ix=pd.MultiIndex.from_arrays([d.date,d.ig])
for k,v in G.items(): d[k]=v.stack(future_stack=True).reindex(ix).values
own=1/(1+d.t_rev)*0-d.t_rev; d["s6"]=d.m_6_1-d.g6; d["s1"]=own-d.g1
X=pd.DataFrame({c:(pr(c)-.5).astype("float32") for c in FE}); GF=["g1","g6","g12","gab","gfl","s6","s1"]; X2=pd.concat([X,pd.DataFrame({c:(pr(c)-.5).astype("float32") for c in GF})],axis=1); y=pr("ret")-.5
d["lead"]=G["g6"].rank(axis=1,pct=True).stack(future_stack=True).reindex(ix).values>.5
def job(a):
    s_,seed=a; Z=X2 if s_ else X; ids=d.cik.unique(); keep=d.cik.isin(np.random.default_rng(seed).choice(ids,int(.8*len(ids)),replace=False)); s=pd.Series(np.nan,d.index)
    for Y in range(2014,2027):
        tr_=(d.date<T_(Y))&y.notna()&keep; te=(d.date>=T_(Y))&((d.date<T_(Y+1))|(Y==2026)); s[te]=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(Z[tr_],y[tr_]).predict(Z[te])
    return s.groupby(d.date).rank(pct=True)
if __name__=="__main__":
    J=[(s,k) for s in(0,1) for k in range(1,6)]
    with ProcessPoolExecutor(4) as ex_: R=list(ex_.map(job,J))
    b=spy[(spy.index>=T_(2014))&(spy.index<last)]; an=lambda v:100*((1+v).prod()**(12/len(v))-1); q=lambda f,a,o:1200*f[(f.index>=T_(a))&(f.index<T_(o))].mean(); yr=(b.index+pd.Timedelta(days=12)).year; print(f"SPY {an(b):.1f}"); keepr={}
    for n,s,l in(("BASE",0,0),("+SECTOR",1,0),("LEADERS",0,1),("+SECTOR LEADERS",1,1)):
        P=[x for x,j in zip(R,J) if j[0]==s]; 
        def go(z): d["z"]=z.where(d.lead) if l else z; return port("z")
        r,t,h=go(pd.concat(P,axis=1).mean(axis=1)); r=r.reindex(b.index); keepr[n]=r; f=r-b; e=(1+r).cumprod(); one=[an(go(p)[0].reindex(b.index))-an(b) for p in P]
        print(f"{n:16s}{an(r):5.1f}%/yr drop {100*(e/e.cummax()-1).min():.0f}% | vs SPY 14-19 {q(f,2014,2020):+.1f} 20-26 {q(f,2020,2028):+.1f} t {f.mean()/f.std()*len(f)**.5:.1f} | 21-26 {q(f,2021,2028):+.1f} | single fits {np.round(one,1)} turn {100*t:.0f}%\n    ",((1+r).groupby(yr).prod()-(1+b).groupby(yr).prod()).mul(100).round(0).astype(int).to_dict())
    for n in list(keepr)[1:]: f=keepr[n]-keepr["BASE"]; print(f"{n} minus BASE {1200*f.mean():+.1f}/yr t {f.mean()/f.std()*len(f)**.5:.1f}")
    x=d.dropna(subset=["g6"]); print("industry signal -> next-month industry return, avg rank correlation:",{k:round(pd.concat([G[k].rank(axis=1).corrwith((g.x/g.w).unstack(0).rank(axis=1),axis=1)]).iloc[12:-1].mean(),3) for k in G})
