import sys; from insider_exits import *
S=np.array([v or np.nan for v in spy["a"]],float); print("\nVS SPY, same days held; compared on trades")
for up,nm in((1.2,"+20/-15"),(1e9,"no target/-15"),(None,"hold 60d")):
    for kind in("ANY","BIG","CLUSTER"):
        q=[]
        for i,s in ev(kind):
            b=i+1;k=col[s]
            if b>N-6 or np.isnan(A[b,k]): continue
            if up is None:
                if b+60>=N or np.isnan(A[b+60,k]): continue
                e=b+60; r=A[e,k]/A[b,k]-1
            else:
                r=C[b,up][1][k]; lo=Lo[b+1:,k]/A[b,k]; hi=Hi[b+1:,k]/A[b,k]; z=np.flatnonzero((lo<=.85)|(hi>=up)); e=b+1+z[0] if len(z) else N-1
            q.append((str(pd.to_datetime(CAL[b],unit="D").to_period("M")),r,S[e]/S[b]-1))
        x=pd.DataFrame(q,columns=["m","r","s"]).dropna(); g=(x.r-x.s).groupby(x.m).mean(); print(f"{nm:15s}{kind:8s} n={len(x)} trade {100*x.r.mean():+.1f}% SPY {100*x.s.mean():+.1f}% gap {100*(x.r-x.s).mean():+.1f} t {g.mean()/g.std()*len(g)**.5:.1f}")
