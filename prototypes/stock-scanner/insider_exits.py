# LOCKED BEFORE RESULTS. Same events as insider.py, with exits: (a) +20%/-15%, (b) no target, -15% stop. Open trades valued at the last close.
# Control: every stock in the same size third bought the same day with the same exits. t uses calendar-month averages of the gap.
import sys; from insider_test import *
Hi=np.full(A.shape,np.nan); Lo=Hi.copy()
for k,c in enumerate(ks):
    p=json.load(open(B+f"px/{c}.json"))
    for t,a,cl,h,l in zip(p["t"],p["a"],p["c"],p["h"],p["l"]):
        if a and cl and h and l and t in ix: Hi[ix[t],k]=h*a/cl; Lo[ix[t],k]=l*a/cl
def day(b,up):   # outcome of buying every stock at close b
    a=A[b+1:]/A[b]; lo=Lo[b+1:]/A[b]; hi=Hi[b+1:]/A[b]; T=len(a); s=np.where((lo<=.85).any(0),(lo<=.85).argmax(0),T); g=np.where((hi>=up).any(0),(hi>=up).argmax(0),T)
    j=np.minimum(s,T-1); st_=np.where(hi[j,np.arange(a.shape[1])]<.85,a[j,np.arange(a.shape[1])],.85); fin=pd.DataFrame(a).ffill().values[-1]
    w=np.where((s<T)&(s<=g),-1,np.where(g<T,1,0)); r=np.where(w==-1,st_,np.where(w==1,up,fin))-1; r[np.isnan(A[b])]=np.nan; return w,r
C={}
print("\nWith exits")
for nm,up in(("+20%/-15%",1.2),("no target, -15% stop",1e9)):
    for kind in("ANY","BIG","CLUSTER"):
        q=[]
        for i,s in ev(kind):
            b=i+1
            if b>N-6 or np.isnan(A[b,col[s]]): continue
            if (b,up) not in C: C[b,up]=day(b,up)
            w,r=C[b,up]; k=col[s]; m=(size==size[k])&~np.isnan(r); q.append((str(pd.to_datetime(CAL[b],unit="D").to_period("M")),w[k],r[k],r[m].mean(),(w[m]==1).mean(),(w[m]==-1).mean()))
        x=pd.DataFrame(q,columns=["m","w","r","c","ct","cs"]); g=(x.r-x.c).groupby(x.m).mean()
        print(f"{nm:21s}{kind:8s} n={len(x)} | hit target {100*(x.w==1).mean():.0f}% (control {100*x.ct.mean():.0f}%) stopped {100*(x.w==-1).mean():.0f}% ({100*x.cs.mean():.0f}%) still open {100*(x.w==0).mean():.0f}% | avg {100*x.r.mean():+.1f}% vs control {100*x.c.mean():+.1f}% gap {100*(x.r-x.c).mean():+.1f} t {g.mean()/g.std()*len(g)**.5:.1f}")
