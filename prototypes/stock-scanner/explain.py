"""Why the frozen model ranks each current pick where it does. Refits the same five models, then neutralises one group of inputs at a time (sets it to
the market's middle) and records how much the stock's forecast drops. Writes pick_reasons.json. Changes nothing in the model. Run after ml_model.py."""
import ml_model as M; from ml_model import *
GR={"value":["v_ey","v_ebitda","v_fcf","v_bm","v_sales"],"payout":["v_payout"],"quality":["q_gpa","q_roe","q_cfoa","q_accr","q_f"],"growth":["q_growth"],"earnings":["m_sue"],"momentum":["m_12_1","m_6_1","m_hi"],
    "trend":["t_ma200","t_cross"],"dip":["t_rev","t_rsi","t_bb","t_macd"],"risk":["r_vol","r_max"],"size":["x_size","t_volu"]}
assert sorted(sum(GR.values(),[]))==sorted(FE)
J=json.load(open(os.path.join(HERE,"ml_picks.json"))); C=[p["cik"] for p in J["picks"]]
def ex(seed):
    ids=d.cik.unique(); keep=d.cik.isin(np.random.default_rng(seed).choice(ids,int(.8*len(ids)),replace=False)); tr_=(d.date<CUTOFF)&y.notna()&keep; te=d.index[d.date==last]
    m=H(max_iter=150,learning_rate=.03,max_depth=4,min_samples_leaf=500,l2_regularization=10,random_state=0).fit(X[tr_],y[tr_]); p=m.predict(X.loc[te]); k=d.loc[te].cik.isin(C).values; Z=X.loc[te][k]; o={}
    for n,c in GR.items(): z=Z.copy(); z[c]=0.; o[n]=(p[k]-m.predict(z))/p.std()
    return pd.Series(p,te).rank(pct=True),pd.DataFrame(o,index=d.loc[te].cik[k])
if __name__=="__main__":
    if J["as_of"]!=str(last.date()): sys.exit("The picks and the data have different dates. Nothing written.")
    with ProcessPoolExecutor(4) as e: r=list(e.map(ex,range(1,6)))
    s=pd.concat([a for a,_ in r],axis=1).mean(axis=1); g=d.loc[s.index].assign(z=s); g=g[g.sic!=6221].sort_values("z",ascending=False); rk={c:i for i,c in enumerate(g.cik,1)}
    bad=[p["symbol"] for p in J["picks"] if rk[p["cik"]]!=p["rank"]]; assert not bad,f"refit differs for {bad}"
    E=sum(b for _,b in r)/5; L=X.loc[g.index].set_index(g.cik); O={}
    for p in J["picks"]:
        c=p["cik"]; O[p["symbol"]]={n:[round(float(E.loc[c,n]),2),None if L.loc[c,v].isna().all() else int(round(100*(L.loc[c,v].mean()+.5)))] for n,v in GR.items()}
    json.dump({"as_of":J["as_of"],"reasons":O},open(os.path.join(HERE,"pick_reasons.json"),"w"),indent=0); print("ranks reproduced for all",len(C)); print(E.mean().round(2).sort_values().to_dict())
    for q,o in O.items(): print(q,{n:v for n,v in sorted(o.items(),key=lambda t:-t[1][0])})
