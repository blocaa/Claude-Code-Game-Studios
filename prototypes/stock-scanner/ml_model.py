"""FROZEN learning model (the "original": trees, all past years, 5 random 80% company subsets). Do not tune. Places no orders.
  python3 ml_model.py preview   current ranking, nothing logged
  python3 ml_model.py pick      only right after a month end: updates ml_log.csv (paper holdings)
Both write ml_picks.json (picks, prices, financials) for daily.py. Run data.py --refresh and features.py first."""
import os; os.environ.setdefault("OMP_NUM_THREADS","1")
import sys,csv,json
from backtest import *
import features as feat
from sklearn.ensemble import HistGradientBoostingRegressor as H
from concurrent.futures import ProcessPoolExecutor
HERE=os.path.dirname(os.path.abspath(__file__)); LOG=os.path.join(HERE,"ml_log.csv")
FE=[k for k in d.columns if k[:2] in("v_","q_","m_","r_","t_","x_")]; X=pd.DataFrame({c:(pr(c)-.5).astype("float32") for c in FE}); y=pr("ret")-.5
Y=(last+pd.Timedelta(days=12)).year; CUTOFF=pd.Timestamp(Y-1,12,20)       # retrained once a year on months before Dec 20
def one(seed):
    ids=d.cik.unique(); keep=d.cik.isin(np.random.default_rng(seed).choice(ids,int(.8*len(ids)),replace=False)); tr_=(d.date<CUTOFF)&y.notna()&keep; te=d.date==last
    p=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(X[tr_],y[tr_]).predict(X[te]); return pd.Series(p,d.index[te]).rank(pct=True)
def held():
    if not os.path.exists(LOG): return []
    r=list(csv.DictReader(open(LOG))); m=max(x["date"] for x in r); return [int(x["cik"]) for x in r if x["date"]==m]
def fin(c,q):      # yearly totals from filings known today, plus trailing twelve months
    f=feat.F(json.load(open(B+f"facts/{c}.json"))["f"]); t=feat.day(str(last.date()))+1; o={}
    for n,tags in(("revenue",feat.REV),("net_income",["NetIncomeLoss"]),("cash_flow",["NetCashProvidedByUsedInOperatingActivities","NetCashProvidedByUsedInOperatingActivitiesContinuingOperations"])):
        z=[None if np.isnan(v) else float(v) for v in(np.float64(f.ttm(tags,t,365*b)) for b in(4,3,2,1,0))]; o[n]=z
    o.update(pe=None if not q.v_ey>0 else 1/q.v_ey,fcf_yield=q.v_fcf,roe=q.q_roe,pb=None if not q.v_bm>0 else 1/q.v_bm,cap=q.cap,payout=q.v_payout); return {k:(None if isinstance(v,float) and np.isnan(v) else v) for k,v in o.items()}
if __name__=="__main__":
    mode=sys.argv[1] if len(sys.argv)>1 else ""
    if mode not in("preview","pick"): sys.exit(__doc__)
    if mode=="pick" and (last+pd.offsets.BDay(1)).month==last.month and pd.Timestamp.now(tz="America/New_York").month==last.month:      # the date check covers months that end on a holiday
        sys.exit(f"Latest prices are from {last.date()}, not a month end. Nothing logged.")
    with ProcessPoolExecutor(4) as ex_: s=pd.concat(list(ex_.map(one,range(1,6))),axis=1).mean(axis=1)
    g=d.loc[s.index].assign(z=s); g=g[g.sic!=6221].sort_values("z",ascending=False)      # commodity and bitcoin funds are not companies
    rk=dict(zip(g.cik,range(1,len(g)+1))); I=dict(zip(g.cik,g.ig)); old=held() if mode=="pick" else []
    k=[c for c in old if rk.get(c,9e9)<=90]; cnt={}
    for c in k: cnt[I[c]]=cnt.get(I[c],0)+1
    for c in g.cik:
        if len(k)>=30: break
        if c in k or cnt.get(I[c],0)>=8: continue
        k.append(c); cnt[I[c]]=cnt.get(I[c],0)+1
    q=g.set_index("cik"); k=sorted(k,key=lambda c:rk[c])
    P=[dict(cik=int(c),symbol=q.sym[c],name=q["name"][c],industry=q.ig[c],rank=int(rk[c]),price=float(q.price[c]),new=c not in old,fin=fin(c,q.loc[c])) for c in k]
    nm=dict(zip(d.cik,d.sym)); json.dump(dict(as_of=str(last.date()),official=mode=="pick",picks=P,dropped=[nm.get(c,str(c)) for c in old if c not in k]),open(os.path.join(HERE,"ml_picks.json"),"w"),indent=0)
    if mode=="pick":
        day=str(last.date())
        if os.path.exists(LOG) and any(r["date"]==day for r in csv.DictReader(open(LOG))): sys.exit(f"{day} is already logged.")
        new=not os.path.exists(LOG)
        with open(LOG,"a",newline="") as fh:
            o=csv.writer(fh)
            if new: o.writerow(["date","cik","symbol","weight"])
            for p in P: o.writerow([day,p["cik"],p["symbol"],f"{1/len(P):.6f}"])
    print(mode,last.date(),"trained on data before",CUTOFF.date()); print(*[f"{p['rank']:3d} {p['symbol']:6s} {p['industry']:11s} {p['price']:8.2f} P/E {p['fin']['pe'] or 0:6.1f} {p['name'][:32]}" for p in P],sep="\n")
