# FIXED BEFORE RESULTS. (1) next-close execution (2) hard-rule gate on the frozen model's past picks (3) lead over equal-weight same-data universe.
# Gate: latest quarter diluted EPS up YoY; TTM net income >0, growth between 0 and 500%; P/E<40; price not below both 50d and 200d averages.
from backtest import *; import features as feat      # needs data/mlwin.pkl from ml_windows.py
w=pd.read_pickle(B+"mlwin.pkl"); d["z"]=w.w30.values; S0=pd.Timestamp("2013-12-20"); r0,t0,h=port("z")
b=spy[(spy.index>=S0)&(spy.index<last)]; an=lambda v:100*((1+v).prod()**(12/len(v))-1); dd=lambda v:100*(((1+v).cumprod()/(1+v).cumprod().cummax()-1).min())
xs=sorted(x for x in h if x>=S0 and x<last); C=sorted({c for x in xs for c in h[x]}); PX={};FC={}
D=S.index; pos=pd.Series(range(len(D)),D)
for c in C:
    p=json.load(open(B+f"px/{c}.json")); s=pd.Series(p["a"],pd.to_datetime(p["t"],unit="D"),dtype=float); PX[c]=s[~s.index.duplicated()].reindex(D).ffill(limit=5)
    FC[c]=feat.F(json.load(open(B+f"facts/{c}.json"))["f"])
def rules(c,x):
    f=FC[c]; t=feat.day(str(x.date())); q={}
    for a,e,v,fi in f.known("EarningsPerShareDiluted",t):
        if a is not None and 80<=e-a<=100 and e>t-800: q[e]=v
    eq=None
    if q:
        e=max(q); o=[k for k in q if abs(e-365-k)<=12]
        if o and e>t-200: eq=q[e]>q[o[0]]
    n,n1=f.ttm(["NetIncomeLoss"],t),f.ttm(["NetIncomeLoss"],t,365)
    s=PX[c]; i=pos[x]; m=s.values[:i+1]; ma=m[i]<np.nanmean(m[-50:]) and m[i]<np.nanmean(m[-200:])
    g=d_[(c,x)]; pe=1/g if g>0 else np.nan
    return eq, (n>0 and n1==n1 and n1!=0 and 0<n/abs(n1)-np.sign(n1)<=5), pe<40, not ma, n==n
d_=d.set_index(["cik","date"]).v_ey.to_dict()
rows=[]
for a,bb in zip(xs,xs[1:]+[last]):
    i,j=pos[a],pos[bb]
    for c in h[a]:
        s=PX[c].values; e,g,p,m,kn=rules(c,a); j2=min(j+1,len(D)-1)
        if s[i]!=s[i]: continue
        f=lambda u,v:(s[v] if s[v]==s[v] else s[u])/s[u]-1
        rows.append((a,c,f(i,j),f(i+1,j2) if s[i+1]==s[i+1] else 0,e,g,p,m,kn))
R=pd.DataFrame(rows,columns="x c r rn eps ni pe ma known".split()); R["known"]&=R.eps.notna(); R["ok"]=R.known&(R.eps==True)&R.ni&R.pe&R.ma
q=R[R.known]; print("picks/month",len(R)/len(xs),"months",len(xs),"rules checkable %.0f%%"%(100*R.known.mean()),"pass all %.0f%%"%(100*q.ok.mean()),{k:round(100*q[k].astype(float).mean()) for k in("eps","ni","pe","ma")})
E=(R.groupby("x").r.mean()-0).reindex(b.index); N=R.groupby("x").rn.mean().reindex(b.index); tc=(t0.reindex(b.index) if hasattr(t0,"reindex") else None)
print("turnover",type(t0),t0 if tc is None else tc.mean()); cost=(E-r0.reindex(b.index)).mean(); print("SPY %.1f | published model %.1f | gross re-weighted %.1f | next-close gross %.1f | implied cost+drift per month %.4f"%(an(b),an(r0.reindex(b.index)),an(E),an(N),cost))
sn=pd.Series({a:S.values[min(pos[bb]+1,len(D)-1)]/S.values[pos[a]+1]-1 for a,bb in zip(xs,xs[1:]+[last])}).reindex(b.index)
def show(n,v,bm=b): f=(v-bm).dropna(); print(f"{n:44s}{an(v):5.1f}%/yr vs {an(bm):.1f} lead {1200*f.mean():+.1f} pts, t {f.mean()/f.std()*len(f)**.5:+.2f}, TE {100*f.std()*12**.5:.1f}, drop {dd(v):.0f}%")
C0=cost; show("model, same close, net",r0.reindex(b.index)); show("model, NEXT close, net",N-C0,sn)
G=R[R.ok].groupby("x").r; cnt=G.size().reindex(b.index).fillna(0); print("passers per month: median",cnt.median(),"min",cnt.min(),"zero months",(cnt==0).sum())
show("GATED, 1/30 each, rest in cash (0%)",(G.sum()/30).reindex(b.index).fillna(0)-C0*cnt/30); show("GATED, 1/30 each, rest in SPY",(G.sum()/30).reindex(b.index).fillna(0)+b*(1-cnt/30)-C0*cnt/30)
show("GATED, fully invested in passers",G.mean().reindex(b.index).fillna(0)-C0*(cnt>0)); 
X=q[~q.ok].groupby("x").r.mean().reindex(b.index); show("REJECTED picks, fully invested",X-C0)
z=(G.mean().reindex(b.index)-X).dropna(); print("passed minus rejected: %+.1f pts/yr t %.2f"%(1200*z.mean(),z.mean()/z.std()*len(z)**.5))
for k in("eps","ni","pe","ma"):
    z=(q[q[k]==True].groupby("x").r.mean()-q[q[k]!=True].groupby("x").r.mean()).dropna(); print(f"  rule {k}: pass minus fail {1200*z.mean():+.1f} pts/yr t {z.mean()/z.std()*len(z)**.5:.2f}")
u=d[(d.date>=S0)&(d.date<last)&d.z.notna()].groupby("date").ret.mean().reindex(b.index); show("equal weight, whole same-data universe (gross)",u); show("model net against that universe",r0.reindex(b.index),u)
yr=pd.DataFrame({"m":r0.reindex(b.index),"s":b,"u":u}); print((100*((1+yr).groupby((yr.index+pd.Timedelta(days=12)).year).prod()-1)).round(1).T.to_string())
U=d[(d.date>=S0)]; lastd=U.groupby("cik").date.max(); print("companies",U.cik.nunique(),"that leave the data before the end",(lastd<last-pd.Timedelta(days=40)).sum()); print(U.groupby(U.date.dt.year).cik.nunique().to_dict()); g=U[U.date==last]; print("cap median now $bn",(g.cap.median()/1e9).round(1),"min",(g.cap.min()/1e9).round(1))
R0=r0.reindex(b.index); k=(b.index+pd.Timedelta(days=12)).year!=2020; print("without 2020: model %.1f, SPY %.1f"%(an(R0[k]),an(b[k]))); print("costs doubled: %.1f"%an(R0-2*t0*COST))
