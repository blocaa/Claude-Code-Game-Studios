# LOCKED BEFORE RESULTS. Earnings-surprise tests, 1000 largest US stocks at the prior month end.
#  REACT: announcement-window return minus SPY (close before the news to 1 trading day after it), top 10% of the trailing 63 days' announcements. Buy next close.
#  SUE:   seasonal EPS change / its own volatility (Q4 derived from the annual report), known the day after the 10-Q/10-K is filed. Top 10% likewise. Buy next close.
#  BOTH:  REACT top 20% and that quarter's SUE top 20%, bought when the second becomes known.
#  Hold 60 trading days, equal weight across open positions, daily, 15 bp per side on entry and exit. Benchmark: equal-weight same 1000; also SPY.
#  PASS: ahead of BOTH benchmarks in 2012-2018 AND 2019-2026 with t>3 (t>2 = promising). 3 long-only tests + bottom-decile mirror as a sanity check.
#  E-TILT: tilt.py's TILT with earnings (month-end mean rank of latest REACT and SUE, <=63 days old) as a 4th equal theme. 1 test.
import sys,bisect; from backtest import *; import features as feat; from collections import deque
CAL=feat.CAL; N=len(CAL); idx={int(t):i for i,t in enumerate(CAL)}; Dt=pd.to_datetime(CAL,unit="D")
ciks=[int(c) for c in d.cik.unique()]; col={c:k for k,c in enumerate(ciks)}; A=np.full((N,len(ciks)),np.nan)
sp=np.array([x if x else np.nan for x in json.load(open(B+"etf/SPY.json"))["a"]],float)
U=np.zeros((N,len(ciks)),bool); me=[idx[int(pd.Timestamp(x).value//86400//10**9)] for x in dates]
for j,(x,g) in enumerate(d.groupby("date")):
    U[me[j]+1:(me[j+1]+1 if j+1<len(me) else N),[col[c] for c in g.cik]]=True
def tdnext(day): return int(np.searchsorted(CAL,day,side="right"))      # first session strictly after calendar day
react=[];sue=[]
for c in ciks:
    p=json.load(open(B+f"px/{c}.json")); a=A[:,col[c]]
    for t,v in zip(p["t"],p["a"]):
        if v and t in idx: a[idx[t]]=v
    for s in json.load(open(B+f"ann/{c}.json")):
        ts=pd.Timestamp(s).tz_convert("America/New_York"); day=(ts.tz_localize(None).normalize()-pd.Timestamp("1970-01-01")).days
        i=int(np.searchsorted(CAL,day))                                  # announcement session
        if ts.hour*60+ts.minute>=960 or i>=N or CAL[i]!=day: i=tdnext(day) if i<N and CAL[i]==day else i   # after close -> next session reacts
        if i<2 or i+1>=N: continue
        r=a[i+1]/a[i-1]/(sp[i+1]/sp[i-1])-1
        if not np.isnan(r): react.append((i+1,c,r))
    f=feat.F(json.load(open(B+f"facts/{c}.json"))["f"]).f; q={};fy=[];nm=[]
    for s,e,v,fi in f.get("EarningsPerShareDiluted",()):
        if s is None: continue
        L=e-s
        if 80<=L<=100: q.setdefault(e,(v,fi))
        elif 350<=L<=380: fy.append((s,e,v,fi))
        elif 255<=L<=290: nm.append((s,e,v,fi))
    spl=lambda t:np.prod([z for dy,z in p["split"] if dy>t]) if p["split"] else 1
    q={e:(v/spl(fi),fi) for e,(v,fi) in q.items()}
    for s,e,v,fi in fy:
        if e in q: continue
        m=[x for x in nm if abs(x[0]-s)<=8 and x[3]<fi]
        if m: q[e]=(v/spl(fi)-m[-1][2]/spl(m[-1][3]),fi)
    E=sorted(q); D_=[]
    for e in E:
        pr_=[x for x in E if abs(e-365-x)<=12]
        if pr_: D_.append((e,q[e][0]-q[pr_[0]][0],q[e][1]))
    for k in range(5,len(D_)):
        sd=np.std([x[1] for x in D_[max(0,k-8):k]]); i=tdnext(D_[k][2])
        if sd>0 and i<N and D_[k][2]-D_[k][0]<120: sue.append((i,c,float(np.clip(D_[k][1]/sd,-10,10))))
react.sort();sue.sort(); print("announcements",len(react),"SUE",len(sue))
def rank(ev):     # percentile against the prior 63 sessions' events within the universe, no look-ahead
    w=deque();o=[]
    for i,c,v in ev:
        if not U[i,col[c]]: continue
        while w and w[0][0]<i-63: w.popleft()
        z=[x[1] for x in w]
        if len(z)>=100: o.append((i,c,(np.array(z)<v).mean()))
        w.append((i,v))
    return o
rr,rs=rank(react),rank(sue); ret=A[1:]/A[:-1]-1; ret=np.vstack([np.full((1,A.shape[1]),np.nan),ret])
ls={}
for i,c,p in rs: ls.setdefault(c,[]).append((i,p))
both=[]
for i,c,p in rr:
    if p>=.8:
        z=[x for x in ls.get(c,[]) if i-3<=x[0]<=i+40]
        if z and z[0][1]>=.8: both.append((max(i,z[0][0]),c,1.))
def port_(ev,ok,hold=60):
    H=np.zeros((N+hold+5,len(ciks)),bool)
    for i,c,p in ev:
        if ok(p): H[i+1:i+1+hold,col[c]]=True                            # signal known by close i, bought at close i ... earns from i+1 only
    H=H[:N]; H=np.vstack([np.zeros((1,len(ciks)),bool),H[:-1]])           # one more day's delay: buy the NEXT close
    X=np.where(H,np.nan_to_num(ret),0).sum(1); n=H.sum(1); g=np.where(n>0,X/np.maximum(n,1),0); ch=(H[1:]!=H[:-1]).sum(1); ch=np.r_[0,ch]
    return pd.Series(g-ch/np.maximum(n,1)*COST,Dt),pd.Series(n,Dt)
eu=np.where(U,ret,np.nan); eu=pd.Series(np.nanmean(eu,1),Dt); sd_=pd.Series(np.r_[np.nan,sp[1:]/sp[:-1]-1],Dt); S0=pd.Timestamp("2012-07-01")
def show(n,r,cnt=None):
    r=r[r.index>=S0]; y=len(r)/252; s=f"{n:26s}{100*((1+r).prod()**(1/y)-1):5.1f}%/yr vol {100*r.std()*252**.5:4.1f}"
    for nm_,b in(("equal wt",eu),("SPY",sd_)):
        z=(r-b.reindex(r.index)); m=z.resample("ME").sum(); s+=f" | vs {nm_} {252e2*z[z.index<CUT].mean():+5.1f} / {252e2*z[z.index>=CUT].mean():+5.1f}, t {m.mean()/m.std()*len(m)**.5:4.1f}"
    print(s,f"| positions {cnt[cnt.index>=S0].mean():.0f}" if cnt is not None else "")
if __name__=="__main__":
    show("SPY",sd_); show("Equal weight universe",eu)
    for n,e,ok in(("REACT top 10%",rr,lambda p:p>=.9),("SUE top 10%",rs,lambda p:p>=.9),("BOTH top 20%",both,lambda p:True),("(check) REACT bottom 10%",rr,lambda p:p<=.1),("(check) SUE bottom 10%",rs,lambda p:p<=.1)):
        show(n,*port_(e,ok))
    print("\nAverage return beyond equal weight after buying, by holding period (before costs)")
    xs=np.nan_to_num(ret-eu.values[:,None]); cs=np.vstack([np.zeros((1,len(ciks))),np.cumsum(xs,0)])
    for n,e,ok in(("REACT top 10%",rr,lambda p:p>=.9),("REACT bottom 10%",rr,lambda p:p<=.1),("SUE top 10%",rs,lambda p:p>=.9),("SUE bottom 10%",rs,lambda p:p<=.1),("BOTH",both,lambda p:True)):
        s=f"{n:18s} events {sum(ok(p) for _,_,p in e):6d}"
        for h in(5,20,60): s+=f" | {h}d {100*np.mean([cs[i+2+h,col[c]]-cs[i+2,col[c]] for i,c,p in e if ok(p) and i+2+h<=N]):+.2f}%"
        print(s)
    import tilt
    L={};
    for ev,k in((rr,0),(rs,1)):
        for i,c,p in ev: L.setdefault((c,k),[]).append((i,p))
    def lt(c,k,i):
        z=[x for x in L.get((c,k),[]) if x[0]<=i and x[0]>=i-63]; return z[-1][1] if z else np.nan
    m_={pd.Timestamp(x):i for x,i in zip(dates,me)}; u=tilt.u; u["E"]=[np.nanmean([lt(c,0,m_[x]),lt(c,1,m_[x]),.5]) for c,x in zip(u.cik,u.date)]; u["E"]=u.groupby("date").E.rank(pct=True); u["QVME"]=u[["Quality","Value","Momentum","E"]].mean(axis=1)
    cw=tilt.run("CW",None)[0]
    for s in("QVM","QVME"): r,t,_=tilt.run("TILT",s); print("TILT",s,st(r),"| vs same-data index",ex(r,cw),"| vs SPY",ex(r,spy),f"turn {100*t:.0f}%")
