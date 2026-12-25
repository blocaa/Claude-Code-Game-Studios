# LOCKED BEFORE RESULTS. Entry and exit rules for the frozen learning model's own picks, 2014-2026.
# ENTRY: every stock newly added at a month end. Buy next close (what was tested) vs waiting up to 21 sessions for a signal; if none comes, skip. Money sits in SPY while waiting.
#  Judged 63 sessions after the pick: value minus SPY. 10 bp-per-side differences ignored (one trade each way in all rules). t uses monthly averages of the gap to "buy next close".
# EXIT: the monthly portfolio with stops checked daily; stopped money sits in cash until the next month end; a stopped stock is barred 3 months.
import sys; from backtest import *
w=pd.read_pickle(B+"mlwin.pkl"); d["z"]=w.w30.values; S0=pd.Timestamp("2013-12-20"); r0,t0,h=port("z")
D=S.index; N=len(D); sp=S.values; C=sorted({c for x,k in h.items() if x>=S0 for c in k}); col={c:i for i,c in enumerate(C)}; A,Hh,Ll,Cl=(np.full((N,len(C)),np.nan) for _ in range(4)); pos=pd.Series(range(N),D)
for c in C:
    p=json.load(open(B+f"px/{c}.json")); ix=pd.to_datetime(p["t"],unit="D"); f=pd.DataFrame({k:pd.Series(p[k],index=ix,dtype=float) for k in "achl"}); f=f[~f.index.duplicated()].reindex(D); g=f.a/f.c; A[:,col[c]]=f.a; Hh[:,col[c]]=f.h*g; Ll[:,col[c]]=f.l*g
Af=pd.DataFrame(A).ffill(limit=5); ma20,ma50,ma200=(Af.rolling(n).mean().values for n in(20,50,200)); hi20=pd.DataFrame(Hh).rolling(20).max().shift(1).values; A_=Af.values
ds=Af.diff(); up=ds.clip(lower=0).ewm(alpha=1/14).mean(); dn=(-ds.clip(upper=0)).ewm(alpha=1/14).mean(); rsi=(100*up/(up+dn)).values
def close_when(cond): return lambda i,k:next(((j,A_[j,k]) for j in range(i+1,i+22) if cond(j,k)),None)
def limit(pct): return lambda i,k:next(((j,(1-pct)*A_[i,k]) for j in range(i+1,i+22) if Ll[j,k]<=(1-pct)*A_[i,k]),None)
RU={"buy next close (baseline)":lambda i,k:(i+1,A_[i+1,k]),"limit 3% below":limit(.03),"limit 5% below":limit(.05),"limit 10% below":limit(.10),"close above 20-day average":close_when(lambda j,k:A_[j,k]>ma20[j,k]),"close above 50-day average":close_when(lambda j,k:A_[j,k]>ma50[j,k]),"only if above 200-day":lambda i,k:(i+1,A_[i+1,k]) if A_[i,k]>ma200[i,k] else None,"breakout: new 20-day high":close_when(lambda j,k:A_[j,k]>hi20[j,k]),"RSI under 35":close_when(lambda j,k:rsi[j,k]<35)}
ev=[];prev=set()
for x in sorted(h):
    k=set(h[x])
    if x>=S0 and pos[x]+64<N: ev+=[(x,pos[x],col[c]) for c in k-prev if not np.isnan(A_[pos[x],col[c]])]
    prev=k
print("new picks",len(ev)); out={}
for n,f in RU.items():
    v=[];hit=0
    for x,i,k in ev:
        e=f(i,k); T=i+63
        if e: hit+=1; j,pr=e; q=sp[j]/sp[i]*A_[T,k]/pr
        else: q=sp[T]/sp[i]
        v.append((x,q-sp[T]/sp[i]))
    s=pd.DataFrame(v,columns=["x","g"]); out[n]=s; m=s.groupby("x").g.mean(); b=out["buy next close (baseline)"].groupby("x").g.mean(); z=m-b; H1=m.index<pd.Timestamp("2020-01-01")
    print(f"{n:28s} filled {100*hit/len(ev):3.0f}% | vs SPY after 63 days {100*s.g.mean():+.2f}% (2014-19 {100*m[H1].mean():+.2f}, 2020-26 {100*m[~H1].mean():+.2f}) | vs baseline {100*z.mean():+.2f}% t {z.mean()/z.std()*len(z)**.5 if z.std()>0 else 0:.1f}")
def sim(stop=None,trail=None,target=None):
    H={};ent={};peak={};bar={};o={};xs=sorted(x for x in h if x>=S0); 
    for a,b in zip(xs[:-1],xs[1:]):
        g=d[d.date==a].dropna(subset=["z"]).sort_values("z",ascending=False); rk=dict(zip(g.cik,range(len(g)))); ig=dict(zip(g.cik,g.ig)); keep=[c for c in H if rk.get(c,9e9)<90]; cnt={}
        for c in keep: cnt[ig[c]]=cnt.get(ig[c],0)+1
        for c in g.cik:
            if len(keep)>=30: break
            if c in keep or bar.get(c,a)>a or cnt.get(ig[c],0)>=8 or c not in col: continue
            keep.append(c); cnt[ig[c]]=cnt.get(ig[c],0)+1
        i,j=pos[a],pos[b]; W={c:1/30 for c in keep}; tc=sum(abs(W.get(c,0)-H.get(c,0)) for c in set(W)|set(H))*COST; e={}
        for c in keep:
            k=col[c]
            if c not in H or c not in ent: ent[c]=A_[i,k];peak[c]=A_[i,k]
            V=None
            for u in range(i+1,j+1):
                L=max([ent[c]*(1-stop)] if stop else [0]); 
                if trail: L=max(L,peak[c]*(1-trail))
                if L and Ll[u,k]<=L: V=min(L,Hh[u,k]); break
                if target and Hh[u,k]>=ent[c]*(1+target): V=ent[c]*(1+target); break
                if A_[u,k]==A_[u,k]: peak[c]=max(peak[c],A_[u,k])
            if V: tc+=COST/30; bar[c]=b+pd.Timedelta(days=80); ent.pop(c); e[c]=(V/A_[i,k],True)
            else: e[c]=((A_[j,k]/A_[i,k]) if A_[j,k]==A_[j,k] else 1,False)
        R=1+sum(v[0]-1 for v in e.values())/30-tc; o[a]=R-1; H={c:v[0]/30/R for c,v in e.items() if not v[1]}
    return pd.Series(o)
b=spy[(spy.index>=S0)&(spy.index<last)]; an=lambda v:100*((1+v).prod()**(12/len(v))-1); print(f"\nSPY {an(b):.1f}%/yr; original portfolio {an(r0.reindex(b.index)):.1f}")
for n,a in(("no stop, sell on ranking only",{}),("15% stop",dict(stop=.15)),("20% stop",dict(stop=.2)),("25% stop",dict(stop=.25)),("20% trailing stop",dict(trail=.2)),("30% trailing stop",dict(trail=.3)),("15% stop and 20% target",dict(stop=.15,target=.2))):
    r=sim(**a).reindex(b.index); e=(1+r).cumprod(); f=r-b; print(f"{n:30s}{an(r):5.1f}%/yr drop {100*(e/e.cummax()-1).min():.0f}% | vs SPY 14-19 {1200*f[f.index<'2019-12-20'].mean():+.1f} 20-26 {1200*f[f.index>='2019-12-20'].mean():+.1f}")
