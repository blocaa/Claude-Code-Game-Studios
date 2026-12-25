import os
# LOCKED BEFORE RESULTS. Price-only learner, 1986-2026, same settings/portfolio as "trees". Trained each January on all earlier months, and on the last 5 years.
# Universe: today's surviving companies only, 1000 most traded each month (no company sizes exist that far back). First forecasts Jan 1993.
# Survivor bias is large, so EQUAL WEIGHT OF THE SAME COMPANIES is the fair benchmark; SPY is shown but flattered against. 15 bp a side (too cheap for the 1990s).
# PASS: ahead of same-company equal weight in every era (1993-2002, 2003-12, 2013-19, 2020-26) and t>3 overall.
import json,glob,os,numpy as np,pandas as pd,sys
from concurrent.futures import ProcessPoolExecutor
from sklearn.ensemble import HistGradientBoostingRegressor as H
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"data",""); z=np.load(B+"pxl/SPY.npz"); k0=np.load(B+"pxl/21344.npz")["t"]; CAL=np.unique(np.r_[k0,z["t"]]); dt=pd.to_datetime(CAL,unit="D"); N=len(CAL)
ME=[i for i in range(N-1) if dt[i].month!=dt[i+1].month]+[N-1]; ME=[i for i in ME if i>260]
SPY=pd.Series(z["a"],index=z["t"]).reindex(CAL).ffill().values
def one(p):
    c=int(os.path.basename(p)[:-4])if "SPY" not in p else 0
    if not c: return None
    q=np.load(p); f=lambda k:(lambda s:s[~s.index.duplicated()].reindex(CAL))(pd.Series(q[k],index=q["t"])); a,cl,v=f("a"),f("c"),f("v"); a=a.where(a>0); av=a.values
    if a.notna().sum()<300: return None
    lr=np.log(a).diff(); ma=lambda n:a.rolling(n,min_periods=int(n*.9)).mean(); vol=lr.rolling(252,min_periods=200).std()*252**.5; hi=cl.rolling(252,min_periods=200).max()
    up=a.diff().clip(lower=0).ewm(alpha=1/14).mean();dn=(-a.diff().clip(upper=0)).ewm(alpha=1/14).mean(); m=a.ewm(span=12).mean()-a.ewm(span=26).mean(); m20=a.rolling(20).mean()
    sh=lambda n,s:a.shift(s)/a.shift(n)-1
    o=pd.DataFrame(dict(m_12_1=sh(252,21),m_6_1=sh(126,21),m_hi=cl/hi,r_vol=-vol,r_max=-lr.rolling(21,min_periods=15).max(),t_ma200=a/ma(200)-1,t_cross=ma(50)/ma(200)-1,t_rsi=-100*up/(up+dn),t_macd=(m-m.ewm(span=9).mean())/a,t_bb=-(a-m20)/(2*a.rolling(20).std()),t_volu=v.rolling(20).mean()/v.rolling(250,min_periods=200).mean(),t_rev=-sh(21,0),adv=(cl*v).rolling(60,min_periods=40).median(),a=a.ffill(limit=5))).iloc[ME]
    o["ret"]=o.a.shift(-1)/o.a-1; o["cik"]=c; o["i"]=range(len(ME)); return o[o.r_vol.notna()&o.adv.gt(0)&o.a.notna()].reset_index(drop=True)
FE=["m_12_1","m_6_1","m_hi","r_vol","r_max","t_ma200","t_cross","t_rsi","t_macd","t_bb","t_volu","t_rev"]
def fit(a):
    w,seed=a; d=pd.read_pickle(B+"old.pkl"); X=pd.DataFrame({c:(d.groupby("i")[c].rank(pct=True)-.5).astype("float32") for c in FE}); y=d.groupby("i").ret.rank(pct=True)-.5; Y=d.y; u=d.cik.unique(); keep=d.cik.isin(np.random.default_rng(seed).choice(u,int(.8*len(u)),replace=False)); s=pd.Series(np.nan,d.index)
    for yr in range(1993,2027):
        tr=(Y<yr)&(Y>=yr-w)&y.notna()&keep; te=Y==yr; s[te]=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(X[tr],y[tr]).predict(X[te])
    return s.groupby(d.i).rank(pct=True)
def port(d,sc,n=30,keep=90):
    H_={};out={}
    for i,g in d.dropna(subset=[sc]).groupby("i"):
        g=g.sort_values(sc,ascending=False); r=dict(zip(g.cik,range(len(g)))); h=[c for c in H_ if r.get(c,9e9)<keep]
        for c in g.cik:
            if len(h)>=n: break
            if c not in h: h.append(c)
        W={c:1/n for c in h}; tc=sum(abs(W.get(c,0)-H_.get(c,0)) for c in set(W)|set(H_))*.0015; q=g.set_index("cik").ret.reindex(h).fillna(0); out[i]=q.mean()-tc; e={c:W[c]*(1+q[c]) for c in h}; S=sum(e.values()); H_={c:v/S for c,v in e.items()}
    return pd.Series(out)
if __name__=="__main__":
    with ProcessPoolExecutor(4) as ex: P=[x for x in ex.map(one,sorted(glob.glob(B+"pxl/*.npz")),chunksize=20) if x is not None]
    d=pd.concat(P,ignore_index=True); D=pd.Series(dt[ME]); d["date"]=d.i.map(D); d["y"]=(d.date+pd.Timedelta(days=12)).dt.year       # month-end signal belongs to the year in which it is held
    d=d[(d.groupby("i").adv.rank(ascending=False)<=1000)].reset_index(drop=True); d.to_pickle(B+"old.pkl")
    p=pd.read_pickle(B+"panel.pkl")[["cik","date"]+FE]; m=p.merge(d,on=["cik","date"],suffixes=("","_n")); print("matches the main dataset, lowest correlation",round(min(m[c].corr(m[c+"_n"]) for c in FE),3),len(m)); print("companies per year",d.groupby("y").cik.nunique()[[1988,1993,2000,2010,2020,2026]].to_dict())
    J=[(w,s) for w in(99,5) for s in(1,2,3)]
    with ProcessPoolExecutor(4) as ex: R=list(ex.map(fit,J))
    d["one"]=1.; L=ME; sp=pd.Series({k:SPY[L[k+1]]/SPY[L[k]]-1 for k in range(len(L)-1)}); yr=pd.Series({k:(D[k]+pd.Timedelta(days=12)).year for k in range(len(L))}); ew=d.groupby("i").ret.mean(); an=lambda v:100*((1+v).prod()**(12/len(v))-1)
    K=[k for k in range(len(L)-1) if yr[k]>=1993 and not np.isnan(sp[k])]; er=((1993,2002),(2003,2012),(2013,2019),(2020,2026)); sl=lambda v,a,b:v[[k for k in K if a<=yr[k]<=b]]
    f=lambda n,r:print(f"{n:26s}{an(r[K]):5.1f}%/yr drop {100*((1+r[K]).cumprod()/(1+r[K]).cumprod().cummax()-1).min():.0f}% | by era "+" ".join(f"{a}-{b} {an(sl(r,a,b)):5.1f}" for a,b in er)+f" | gap vs same companies "+" ".join(f"{1200*(sl(r,a,b)-sl(ew,a,b)).mean():+.1f}" for a,b in er)+f" t {(r-ew)[K].mean()/(r-ew)[K].std()*len(K)**.5:.1f}")
    f("SPY",sp); f("Equal weight, same cos.",ew)
    for w in(99,5):
        d["z"]=pd.concat([r for r,j in zip(R,J) if j[0]==w],axis=1).mean(axis=1); r=port(d,"z"); f(f"ML train {'all' if w==99 else w} yrs",r); d[f"w{w}"]=d.z
    for w,lab in((99,"all"),):
        g=d.dropna(subset=["w99"]); q=g.groupby("i")[FE].rank(pct=True); t=g.w99>=g.groupby("i").w99.transform(lambda x:x.nlargest(30).min()); print("what it buys (0-1, 0.5=neutral):",{c:round(q[c][t].mean(),2) for c in FE})
    print("worst/best years vs same cos.",((1+r[K]).groupby(yr[K]).prod()-(1+ew[K]).groupby(yr[K]).prod()).mul(100).round(0).astype(int).to_dict())
