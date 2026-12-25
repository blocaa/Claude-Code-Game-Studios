import sys; from backtest import *
z=d.dropna(subset=["ret"]); print("largest monthly returns",z.nlargest(8,"ret")[["sym","date","ret","price","cap"]].to_string()); print("F-score bottom group size",z[pr("q_f")<=.2].groupby("date").size().describe()[["min","mean"]].to_dict())
f=pr("q_f"); w=d.assign(r=d.ret.clip(-.6,1)); a=(w[f>.8].groupby("date").r.mean()-w[f<=.2].groupby("date").r.mean()); print("F-score long-short with returns capped",ex(a,0*a))
d["r3"]=d.groupby("cik").ret.transform(lambda s:(1+s).rolling(3).apply(np.prod,raw=True).shift(-2)-1)
d["comp"]=d[["Quality","Value"]].mean(axis=1); q=d[pr("comp")>.7]
base1=q.groupby("date").ret.mean();base3=q.groupby("date").r3.mean()
print("\nEntry timing within the best 30% on quality+value: next-month and next-3-month return vs simply buying all of them")
for n,m in(("above 200-day average",q.t_ma200>0),("below 200-day average",q.t_ma200<0),("within 5% of 52-week high",q.m_hi>.95),("20%+ below 52-week high",q.m_hi<.8),("RSI under 30",q.t_rsi>-30),("RSI over 70",q.t_rsi<-70),("uptrend dip: >200d, RSI<45",(q.t_ma200>0)&(q.t_rsi>-45)),("golden cross (50d>200d)",q.t_cross>0),("strong 12-1 momentum top third",q.Momentum>.67),("earnings surprise > +1",q.m_sue>1),("volume surge >1.5x",q.t_volu>1.5)):
    g=q[m].groupby("date");k=g.size();a=(g.ret.mean()-base1.reindex(k.index))[k>=5].dropna();b=(g.r3.mean()-base3.reindex(k.index))[k>=5].dropna()
    print(f"{n:32s} share {100*m.mean():3.0f}%  1-mo {100*a.mean():+.2f}% (t {a.mean()/a.std()*len(a)**.5:4.1f}; to 2018 {100*a[a.index<CUT].mean():+.2f}, since {100*a[a.index>=CUT].mean():+.2f})  3-mo {100*b.mean():+.2f}% (t~{b.mean()/b.std()*(len(b)/3)**.5:4.1f})")
print("\nReal factor funds, monthly, after fees")
for s in("MTUM","QUAL","VLUE","USMV","RSP"):
    p=etf(s).reindex(dates,method="ffill"); r=p.shift(-1)/p-1; r=r.dropna(); b=spy[r.index]; print(s,"from",r.index[0].date(),st(r),"| SPY same period",st(b),"|",ex(r,b))
