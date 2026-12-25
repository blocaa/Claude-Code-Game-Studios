# LOCKED: three learners only. Trained each January on all earlier months (last training month's return fully known), first forecasts Jan 2016.
# Target = within-month return rank. Same portfolio rules and costs as bt.py. PASS: positive vs EW in 2016-20 AND 2021-26, t>3 (t>2 = promising).
import sys; from backtest import *
from sklearn.ensemble import HistGradientBoostingRegressor as H; from sklearn.linear_model import Ridge
FE=[k for k in d.columns if k[:2] in("v_","q_","m_","r_","t_","x_")]
X=pd.DataFrame({c:pr(c)-.5 for c in FE}); y=pr("ret")-.5; yr=d.date.dt.year; Xf=X.fillna(0)
for c in("ridge","trees","tweight"): d[c]=np.nan
ic=pd.DataFrame({c:(X[c]*y).groupby(d.date).mean()*12 for c in FE})
for Y in range(2016,2027):
    tr_=(d.date<pd.Timestamp(Y-1,12,20))&y.notna(); te=yr==Y; prev=(d.date>=pd.Timestamp(Y-1,12,20))&(yr==Y-1); te=te&(d.date<pd.Timestamp(Y,12,20))|prev
    d.loc[te,"ridge"]=Ridge(alpha=1e4).fit(Xf[tr_],y[tr_]).predict(Xf[te])
    d.loc[te,"trees"]=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(X[tr_],y[tr_]).predict(X[te])
    h=ic[ic.index<pd.Timestamp(Y-1,12,20)]; w=h.mean()/h.std()*len(h)**.5; d.loc[te,"tweight"]=(Xf[te]*w.where(w.abs()>1,0)).sum(axis=1)
import backtest as bt; bt.CUT=CUT2=pd.Timestamp("2021-01-01")
s0=d.dropna(subset=["trees"]).date.min(); e=ew[ew.index>=s0]; sp=spy[spy.index>=s0]
print("from",s0,"split at 2021 | SPY",bt.st(sp),"| EW",bt.st(e))
for c in("ridge","trees","tweight"):
    r,t,h=port(c); r=r[r.index>=s0]; I=d[d.date>=s0].groupby("date")[[c,"ret"]].apply(lambda g:g[c].rank().corr(g.ret.rank())); I=I[I.index<last]
    print(f"{c:8s}",bt.st(r),"| vs EW",bt.ex(r,e),"| vs SPY",bt.ex(r,sp),f"turn {100*t:.0f}% IC {I.mean():.3f} t {I.mean()/I.std()*len(I)**.5:.1f}")
d[["cik","sym","date","ridge","trees","tweight"]].to_pickle(B+"ml.pkl")
