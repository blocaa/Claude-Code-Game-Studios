"""LOCKED BEFORE RESULTS. Which buy and sell PRICES to print in the email, on the frozen model's past picks. Same data, picks and measures as entry_exit.py.
Buy: a limit order that turns into a purchase at the close if it hasn't filled, half now and half on a dip, and not chasing a jump on the first day.
Sell: profit targets of 30 to 100%, alone and with the 25% stop. A level is printed as the main one only if it does at least as well as the simple rule in BOTH halves."""
src=open("entry_exit.py").read(); exec(src.split('\nprint("new picks"')[0]); exec("def sim("+src.split("\ndef sim(")[1].split("\nb=spy")[0])
from concurrent.futures import ProcessPoolExecutor
def fb(p,n): return lambda i,k:next(((j,(1-p)*A_[i,k]) for j in range(i+1,i+n+1) if Ll[j,k]<=(1-p)*A_[i,k]),(i+n,A_[i+n,k]))
cap=lambda p:lambda i,k:(i+1,A_[i+1,k]) if A_[i+1,k]<=(1+p)*A_[i,k] else None
BUY={"next close (simple rule)":[(1,RU["buy next close (baseline)"])]}|{f"limit {int(100*p)}% below for {n} sessions, then buy at the close":[(1,fb(p,n))] for p in(.02,.03,.05) for n in(5,21)}|{"half next close, half 5% lower (21 sessions, then close)":[(.5,RU["buy next close (baseline)"]),(.5,fb(.05,21))],"next close, skip if up over 3%":[(1,cap(.03))],"next close, skip if up over 5%":[(1,cap(.05))]}
SELL={"ranking only":{},"25% stop":dict(stop=.25)}|{f"{int(100*t)}% target":dict(target=t) for t in(.3,.5,.75,1.)}|{f"25% stop, {int(100*t)}% target":dict(stop=.25,target=t) for t in(.3,.5,.75,1.)}
def go(n): return n,sim(**SELL[n])
if __name__=="__main__":
    base=None
    for n,F in BUY.items():
        v=[]
        for x,i,k in ev:
            T=i+63; q=0
            for a,f in F:
                e=f(i,k); q+=a*((sp[e[0]]/sp[i]*A_[T,k]/e[1]) if e else sp[T]/sp[i])
            v.append((x,q-sp[T]/sp[i]))
        m=pd.DataFrame(v,columns=["x","g"]).dropna(); a=m.g.mean(); m=m.groupby("x").g.mean(); base=m if base is None else base; z=m-base; H1=m.index<pd.Timestamp("2020-01-01")
        print(f"{n:58s} vs SPY {100*a:+.2f}% (2014-19 {100*m[H1].mean():+.2f}, 2020-26 {100*m[~H1].mean():+.2f}) vs simple {100*z.mean():+.2f} t {z.mean()/z.std()*len(z)**.5 if z.std()>0 else 0:.1f}")
    b=spy[(spy.index>=S0)&(spy.index<last)]; an=lambda v:100*((1+v).prod()**(12/len(v))-1)
    with ProcessPoolExecutor(4) as e: o=dict(e.map(go,SELL))
    for n,r in o.items(): r=r.reindex(b.index); f=r-b; c=(1+r).cumprod(); print(f"{n:26s}{an(r):5.1f}%/yr drop {100*(c/c.cummax()-1).min():.0f}% | vs SPY 14-19 {1200*f[f.index<'2019-12-20'].mean():+.1f} 20-26 {1200*f[f.index>='2019-12-20'].mean():+.1f}")
    print(f"SPY {an(b):.1f}")
    # what normally happens to a new pick, for context: best gain, worst dip and result over 63 sessions
    u=np.array([(np.nanmax(Hh[i+1:i+64,k])/A_[i+1,k]-1,np.nanmin(Ll[i+1:i+64,k])/A_[i+1,k]-1,A_[i+63,k]/A_[i+1,k]-1) for x,i,k in ev]); u=u[~np.isnan(u).any(axis=1)]
    print("63 sessions: median best gain %.0f%%, median worst dip %.0f%%, median result %+.1f%%, share up %.0f%%, reached +20%% %.0f%%, fell 25%% %.0f%%"%(100*np.median(u[:,0]),100*np.median(u[:,1]),100*np.median(u[:,2]),100*(u[:,2]>0).mean(),100*(u[:,0]>=.2).mean(),100*(u[:,1]<=-.25).mean()))
