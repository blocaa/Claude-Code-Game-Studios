# LOCKED BEFORE RESULTS. Exit-rule search. 30 slots, 15 bp a side, 1000 largest US stocks, entries as in bracket.py.
# Rules: targets 10,15,20,25,30,40,50,75,100%,none x stops 5,8,10,15,20,25,30%,none (80); trailing stops 10,15,20,25,30,40% off the highest close (6);
#        sell HALF at 20/30/50% and let the rest run, with a 15 or 25% stop (6). 92 rules.
# Judged on 40 random-pick portfolios (isolates the exit rule) and on Quality, QVM, MODEL picks.
# Honest test: choose the best on 2012-07..2018, report it on 2019..2026, then the reverse; each half starts fresh. Stability: 3-year windows starting each July 2012..2023.
import sys; from exit_rules import *; import numba as nb,time
A0=np.nan_to_num(A); H0=np.nan_to_num(Hi); L0=np.nan_to_num(Lo); LAST=np.array([np.flatnonzero(A0[:,k])[-1] if A0[:,k].any() else -1 for k in range(K)]); MI=np.full(N,-1)
for j,(i,_,_) in enumerate(G): MI[i:]=j
def cand(kind,seed=0):
    o=np.full((len(G),90),-1); rg=np.random.default_rng(seed)
    for j,(i,ks,g) in enumerate(G):
        if kind=="RANDOM": z=rg.permutation(ks)[:90]
        else: s=g[kind].values; ok=~np.isnan(s); z=ks[ok][np.argsort(-s[ok],kind="stable")][:90]
        o[j,:len(z)]=z
    return o
@nb.njit(cache=False)
def run(A,H,L,U,LAST,MI,C,s,e,up,dn,tr,half,cost):
    n=30; k=np.full(n,-1); b=np.zeros(n,nb.int64); v=np.zeros(n); r=np.ones(n); pk=np.ones(n); hf=np.zeros(n); lock=np.full(A.shape[1],-99); held=np.zeros(A.shape[1],nb.bool_)
    cash=1.; eq=np.zeros(e-s); nt=0; wins=0; days=0
    for i in range(s,e):
        for q in range(n):
            c=k[q]
            if c<0: continue
            a=A[i,c]
            if a==0:
                if i>LAST[c]: cash+=v[q]*r[q]*(1-cost); held[c]=False; k[q]=-1
                continue
            p=A[b[q],c]; x=a/p; lo=L[i,c]/p if L[i,c]>0 else x; hi=H[i,c]/p if H[i,c]>0 else x; out=0.
            lev=max(dn,pk[q]*(1-tr)) if tr>0 else dn
            if lev>0 and lo<=lev: out=x if hi<lev else lev
            elif hi>=up:
                if half and hf[q]==0: cash+=v[q]*.5*up*(1-cost); v[q]*=.5; hf[q]=1
                elif not half: out=up
            if out>0:
                cash+=v[q]*out*(1-cost); nt+=1; wins+= (out>1); days+=i-b[q]; k[q]=-1; held[c]=False; lock[c]=i
            else: r[q]=x; pk[q]=max(pk[q],x)
        E=cash
        for q in range(n):
            if k[q]>=0: E+=v[q]*r[q]
        m=MI[i-1]; w=0
        for q in range(n):
            if k[q]>=0: continue
            while w<90:
                c=C[m,w]; w+=1
                if c<0: w=90; break
                if held[c] or i-lock[c]<21 or A[i,c]==0 or not U[i,c]: continue
                z=min(E/n,cash)
                if z<E/120: w=90; break
                cash-=z; k[q]=c; b[q]=i; v[q]=z*(1-cost); r[q]=1; pk[q]=1; hf[q]=0; held[c]=True; break
        E=cash
        for q in range(n):
            if k[q]>=0: E+=v[q]*r[q]
        eq[i-s]=E
    return eq,nt,wins,days
INF=1e9; pc=lambda x:"none" if x in(0,INF) else f"{x:g}%"
RU={f"target {pc(t)} stop {pc(s)}":(1+t/100 if t<INF else INF,1-s/100 if s else 0.,0.,False) for t in(10,15,20,25,30,40,50,75,100,INF) for s in(5,8,10,15,20,25,30,0)}
RU|={f"trailing {t}%":(INF,0.,t/100,False) for t in(10,15,20,25,30,40)}|{f"half at {t}% stop {s}%":(1+t/100,1-s/100,0.,True) for t in(20,30,50) for s in(15,25)}
g=lambda C,s,e,R:run(A0,H0,L0,U,LAST,MI,C,s,e,*R,COST)
an=lambda q:100*(q[-1]**(252/len(q))-1)
if __name__=="__main__":
    t0=time.time(); at=lambda x:int(np.searchsorted(CAL,(pd.Timestamp(x)-pd.Timestamp("1970-01-01")).days))
    q=g(cand("Quality"),START,N,RU["target 20% stop 15%"]); print(f"check vs earlier code: {an(q[0]):.2f}%/yr, {q[1]} trades (was 11.13, 1168)")
    CR=[cand("RANDOM",s) for s in range(40)]; CM={k:cand(k) for k in("Quality","QVM","MODEL")}; a,m,z=START,at("2019-01-01"),N
    sy=lambda s,e:100*((sp[e-1]/sp[s])**(252/(e-s))-1); rows=[]
    W=[(at(f"{y}-07-01"),min(N,at(f"{y+3}-07-01"))) for y in range(2012,2024)]; WS=np.array([sy(*w) for w in W])
    for n,R in RU.items():
        h1=[an(g(C,a,m,R)[0]) for C in CR]; f2=[g(C,m,z,R) for C in CR]; h2=[an(x[0]) for x in f2]; ww=np.array([np.mean([an(g(C,*w,R)[0]) for C in CR[:15]]) for w in W])-WS
        d_={"rule":n,"h1":np.mean(h1)-sy(a,m),"h2":np.mean(h2)-sy(m,z),"w3avg":ww.mean(),"w3win":100*(ww>0).mean(),"dd2":np.mean([100*(x[0]/np.maximum.accumulate(x[0])-1).min() for x in f2]),"win%":100*sum(x[2] for x in f2)/max(1,sum(x[1] for x in f2)),"days":sum(x[3] for x in f2)/max(1,sum(x[1] for x in f2)),"s2":np.std(h2)}
        for k,C in CM.items(): d_[k+"1"]=an(g(C,a,m,R)[0])-sy(a,m); d_[k+"2"]=an(g(C,m,z,R)[0])-sy(m,z)
        rows.append(d_)
    x=pd.DataFrame(rows).set_index("rule"); x.to_pickle(B+"sweet.pkl"); print("SPY",round(sy(a,m),1),round(sy(m,z),1),"| all excess %/yr vs SPY |",round(time.time()-t0),"s")
    for col_,t in(("h1","2012-18"),("h2","2019-26"),("w3avg","avg of 3-yr windows")):
        print("\nRandom picks,",t); print(pd.DataFrame({pc(s):{pc(u):x.loc[f"target {pc(u)} stop {pc(s)}",col_] for u in(10,15,20,25,30,40,50,75,100,INF)} for s in(5,8,10,15,20,25,30,0)}).rename_axis("target\\stop").round(1).to_string())
    print("\nOther rules and the user's\n",x[x.index.str.contains("trail|half")|(x.index=="target 20% stop 15%")].round(1).to_string())
    print("\nChoose on one half, report on the other")
    for k in("h","Quality","QVM","MODEL"):
        for i,o in((1,2),(2,1)): b=x[f"{k}{i}"].idxmax(); print(f"{'RANDOM' if k=='h' else k:8s} best in half {i}: {b:26s}{x[f'{k}{i}'][b]:+.1f} -> other half {x[f'{k}{o}'][b]:+.1f} (rank {int(x[f'{k}{o}'].rank(ascending=False)[b])}/{len(x)})")
    print("rank correlation between halves",round(x.h1.corr(x.h2,method="spearman"),2)); print("\nTop 8 by 3-yr windows\n",x.sort_values("w3avg",ascending=False).head(8)[["h1","h2","w3avg","w3win","dd2","win%","days"]].round(1).to_string())
