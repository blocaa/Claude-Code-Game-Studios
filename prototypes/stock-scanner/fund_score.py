"""Fundamentals score for every company, 0 to 100 (50 = typical of about 1,000 large US companies). Extra information: the frozen model doesn't use it.
  python3 fund_score.py          writes fund_scores.json for the current ml_picks.json (run after ml_model.py)
  python3 fund_score.py test     how past picks did by score
FIXED BEFORE THE TEST. Equal thirds, each a percentile, then the average is turned into a percentile:
  Value    EBITDA/EV, free cash flow yield, earnings yield, book/price      (ranked inside the industry group)
  Quality  gross profit/assets, cash flow/assets, return on equity, cash-backed earnings, low asset growth   (inside the industry group)
  Earnings latest quarter's diluted EPS against a year earlier, scaled by how much it usually varies
Needs at least 6 of the 10 measures. Where a current pick lacks profit or equity under the usual SEC label, the total-company label is used instead,
and Morningstar is treated as a data company, not a bank. Those fixes touch this score and the shown P/E only, never the model."""
import sys,tempfile; from backtest import *; import features as feat
PARTS=["value","quality","earnings"]; ALT={"NetIncomeLoss":"ProfitLoss","StockholdersEquity":"StockholdersEquityIncludingPortionAttributableToNoncontrollingInterest"}; SIC={1289419:7374}
def score(d):
    r=lambda c,g:d.groupby(g)[c].rank(pct=True); M=pd.DataFrame({c:r(c,["date","ig"]) for c in V+Q}); o=pd.DataFrame({"value":M[V].mean(axis=1),"quality":M[Q].mean(axis=1),"earnings":d.m_sue})
    o=o.groupby(d.date).rank(pct=True); o["n"]=M.notna().sum(axis=1)+d.m_sue.notna(); o["score"]=o[PARTS].mean(axis=1).where((o[PARTS].notna().sum(axis=1)>=2)&(o.n>=6)).groupby(d.date).rank(pct=True); return o
def repair(c,sym):      # the same measures from features.py, with the alternative labels filled in for missing periods
    from data import get,SEC
    b=get(f"https://data.sec.gov/api/xbrl/companyfacts/CIK{c:010d}.json",SEC)
    if not b: return None
    g=json.loads(b)["facts"].get("us-gaap",{}); x=json.load(open(B+f"facts/{c}.json")); x["sic"]=SIC.get(c,x["sic"])
    for t,a in ALT.items():
        have={(r[0],r[1]) for r in x["f"].get(t,[]) if r[4][:4] in("10-K","10-Q")}; x["f"][t]=x["f"].get(t,[])+[[v.get("start"),v["end"],v["val"],v["filed"],v["form"]] for v in g.get(a,{}).get("units",{}).get("USD",[]) if (v.get("start"),v["end"]) not in have]
    with tempfile.TemporaryDirectory() as T:
        T+="/"; os.makedirs(T+"facts"); os.makedirs(T+"px"); json.dump(x,open(T+f"facts/{c}.json","w")); os.symlink(os.path.realpath(B+f"px/{c}.json"),T+f"px/{c}.json"); feat.B=T
        try: o=[r for r in feat.one(c) if r["date"]==last]
        finally: feat.B=B
    if not o: return None
    z=feat.F(x["f"]); t=feat.day(str(last.date()))+1; n=lambda v:None if v!=v else float(v); o[0]["shown"]={"net_income":[n(np.float64(z.ttm(["NetIncomeLoss"],t,365*b))) for b in(4,3,2,1,0)],"fcf_yield":n(np.float64(o[0]["v_fcf"])),"roe":n(np.float64(o[0]["q_roe"]))}
    return o[0]
if __name__=="__main__":
    if "test" in sys.argv:
        d[["score"]]=score(d)[["score"]]; w=pd.read_pickle(B+"mlwin.pkl"); d["z"]=w.w30.values; S0=pd.Timestamp("2013-12-20"); h=port("z")[2]; k=d[(d.date>=S0)&(d.date<last)]
        p=pd.concat([g[g.cik.isin(h[x])].assign(o=lambda q:q.score.rank(ascending=False,method="first"),m=g.ret.mean()) for x,g in k.groupby("date")]); p=p[p.score.notna()]
        an=lambda v:100*((1+v).prod()**(12/len(v))-1); hi,mi,lo=(p[c].groupby("date").ret.mean() for c in(p.o<=10,(p.o>10)&(p.o<=20),p.o>20)); b=spy.reindex(hi.index)
        for n,v in(("best 10 of 30",hi),("middle 10",mi),("worst 10",lo),("SPY",b)): print(f"{n:16s}{an(v):6.1f}%/yr before costs, 2014-19 {an(v[v.index<'2019-12-20']):.1f}, 2020-26 {an(v[v.index>='2019-12-20']):.1f}")
        z=(hi-lo).dropna(); print("best minus worst %+.1f pts/yr, t %.2f"%(1200*z.mean(),z.mean()/z.std()*len(z)**.5)); u=k[k.score.notna()]; z=(u[u.score>.8].groupby("date").ret.mean()-u[u.score<.2].groupby("date").ret.mean()); print("all companies, top fifth minus bottom fifth %+.1f pts/yr, t %.2f"%(1200*z.mean(),z.mean()/z.std()*len(z)**.5)); sys.exit()
    H=os.path.dirname(os.path.abspath(__file__)); J=json.load(open(os.path.join(H,"ml_picks.json")))
    if J["as_of"]!=str(last.date()): sys.exit(f"The picks are from {J['as_of']} but the data is from {last.date()}. Nothing written.")
    g=d[d.date==last].copy(); fixed={}
    for p in J["picks"]:
        i=g.index[g.cik==p["cik"]][0]
        if p["cik"] in SIC or g.loc[i,["v_ey","v_bm"]].isna().any():
            r=repair(p["cik"],p["symbol"])
            if r: g.loc[i,V+Q]=[r[k] for k in V+Q]; g.loc[i,"ig"]=ig(r["sic"]); fixed[p["symbol"]]=r["shown"]
    o=score(g).set_index(g.cik); ey=g.set_index("cik").v_ey; f=lambda v:None if v!=v else int(round(100*v))
    O={p["symbol"]:{n:f(o[n][p["cik"]]) for n in("score",*PARTS)}|{"measures":int(o.n[p["cik"]]),"pe":None if ey[p["cik"]]!=ey[p["cik"]] else "loss" if ey[p["cik"]]<=0 else float(round(1/ey[p["cik"]],1)),**fixed.get(p["symbol"],{})} for p in J["picks"]}
    json.dump({"as_of":J["as_of"],"repaired":list(fixed),"scores":O},open(os.path.join(H,"fund_scores.json"),"w"),indent=0); print("repaired:",*fixed)
    for s,q in sorted(O.items(),key=lambda q:-(q[1]["score"] or 0)): print(f"{s:6s}",q)
