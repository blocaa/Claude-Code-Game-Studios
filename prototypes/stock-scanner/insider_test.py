import os
# LOCKED BEFORE RESULTS. Open-market insider purchases (Form 4, code P), about 15 months, so this can only be a FIRST LOOK, never a pass.
# Event: original Form 4, non-derivative, filer is an officer or director, filing worth >= $25k. One event per company per 30 days. Buy the close after the first session that follows acceptance.
#  ANY; BIG (>= $250k); CLUSTER (2+ different insiders within 30 days, dated at the second filing).
# Return beyond the equal-weight average of stocks in the same size third, 20 and 60 sessions, before costs (30 bp round trip shown). t uses calendar-month averages.
import sys; import json,numpy as np,pandas as pd,os
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"data",""); ins=json.load(open(B+"ins.json")); a_=pd.read_pickle(B+"panel.pkl"); a_=a_[a_.date>="2025-09-01"]; spy=json.load(open(B+"etf/SPY.json")); CAL=np.array(spy["t"]); N=len(CAL); ix={t:i for i,t in enumerate(CAL)}
last=a_.sort_values("date").groupby("cik").tail(1); last=last[last.sym.isin(ins)]; ks=list(last.cik); col={s:k for k,s in enumerate(last.sym)}; A=np.full((N,len(ks)),np.nan)
for k,c in enumerate(ks):
    p=json.load(open(B+f"px/{c}.json"))
    for t,v in zip(p["t"],p["a"]):
        if v and t in ix: A[ix[t],k]=v
first=a_.sort_values("date").groupby("cik").head(1).set_index("cik").cap; cap=np.array([first[c] for c in ks]); size=pd.qcut(cap,3,labels=False)
ret=np.vstack([np.full((1,A.shape[1]),np.nan),A[1:]/A[:-1]-1]); bm=np.stack([np.nanmean(np.where(size==s,ret,np.nan),1) for s in range(3)],1); x=np.nan_to_num(ret-bm[:,size]); cs=np.vstack([np.zeros((1,A.shape[1])),np.cumsum(x,0)])
F=[]
for s,o in ins.items():
    if s not in col: continue
    for acc,(t,form,own) in o["fil"].items():
        if form!="4" or not any(w[1] or w[2] for w in own): continue
        v=sum((r[2] or 0)*(r[3] or 0) for r in o["rows"] if r[0]==acc and not r[4] and r[5]=="P")
        if v<25000: continue
        z=pd.Timestamp(t).tz_convert("America/New_York"); d=(z.tz_localize(None).normalize()-pd.Timestamp("1970-01-01")).days
        i=int(np.searchsorted(CAL,d)); i+= (i<N and CAL[i]==d and z.hour>=16); F.append((i,s,v,own[0][0]))
F.sort(); print("companies",len(ins),"qualifying filings",len(F),"from",pd.to_datetime(CAL[F[0][0]],unit="D").date())
def ev(kind):
    lastd={};o=[];hist={}
    for i,s,v,w in F:
        h=hist.setdefault(s,[]); h.append((i,w)); 
        if kind=="BIG" and v<250000: continue
        if kind=="CLUSTER" and len({b for j,b in h if j>=i-21})<2: continue
        if i-lastd.get(s,-99)<21: continue
        lastd[s]=i; o.append((i,s))
    return o
for kind in("ANY","BIG","CLUSTER"):
    for grp in("all","small third","large third"):
        E=[(i,s) for i,s in ev(kind) if grp=="all" or size[col[s]]==(0 if grp[0]=="s" else 2)]; out=f"{kind:8s}{grp:12s}"
        for h in(20,60):
            q=[(pd.to_datetime(CAL[i],unit="D").to_period("M"),cs[i+2+h,col[s]]-cs[i+2,col[s]]) for i,s in E if i+2+h<=N]
            if len(q)<10: out+=f" | {h}d n={len(q)} too few"; continue
            r=pd.Series([b for _,b in q]); m=pd.Series([b for _,b in q]).groupby([str(p) for p,_ in q]).mean(); out+=f" | {h}d n={len(q)} avg {100*r.mean():+.2f}% median {100*r.median():+.2f}% win {100*(r>0).mean():.0f}% t {m.mean()/m.std()*len(m)**.5:.1f} ({len(m)} months)"
        print(out)
