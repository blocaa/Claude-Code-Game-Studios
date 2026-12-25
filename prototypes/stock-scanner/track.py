"""Paper tracker for the FROZEN tilted version (tilt.py: TILT, score QVM). Places no orders.
After the last trading day of a month:  python3 data.py --refresh && python3 features.py && python3 track.py pick
Any time:                              python3 track.py report"""
import sys,os,csv,json
from collections import defaultdict
HERE=os.path.dirname(os.path.abspath(__file__)); LOG=os.path.join(HERE,"paper_log.csv")
def rows(): return list(csv.DictReader(open(LOG))) if os.path.exists(LOG) else []
def pick():
    from tilt import run,pd
    run("TILT","QVM"); x,w=run.weights; day=str(pd.Timestamp(x).date())
    if (pd.Timestamp(x)+pd.offsets.BDay(3)).month==pd.Timestamp(x).month: sys.exit(f"Latest prices are from {day}, not a month end. Nothing logged.")
    if any(r["date"]==day for r in rows()): sys.exit(f"{day} is already logged.")
    new=not os.path.exists(LOG)
    with open(LOG,"a",newline="") as f:
        o=csv.writer(f)
        if new: o.writerow(["date","cik","symbol","weight"])
        from backtest import d
        s=dict(zip(d[d.date==x].cik,d[d.date==x].sym))
        for c,v in sorted(w.items(),key=lambda z:-z[1]): o.writerow([day,c,s[c],f"{v:.6f}"])
    print(f"Logged {len(w)} holdings for {day}. Largest:",", ".join(f"{s[c]} {100*v:.1f}%" for c,v in sorted(w.items(),key=lambda z:-z[1])[:8]))
def report():
    import pandas as pd
    D=os.path.join(HERE,"data",""); P=defaultdict(dict)
    for r in rows(): P[r["date"]][r["cik"]]=float(r["weight"])
    if not P: sys.exit("Nothing logged yet.")
    def px(p):
        j=json.load(open(D+p)); return pd.Series(j["a"],index=pd.to_datetime(j["t"],unit="D")).dropna()
    spy=px("etf/SPY.json"); K=sorted(P); ends=K[1:]+[str(spy.index[-1].date())]; a=b=1.; H={}
    for x,e in zip(K,ends):
        w=P[x]; cost=.0015*sum(abs(w.get(c,0)-H.get(c,0)) for c in set(w)|set(H)); g={}
        for c in w: s=px(f"px/{c}.json"); g[c]=w[c]*s.asof(pd.Timestamp(e))/s.asof(pd.Timestamp(x))
        t=sum(g.values()); H={c:v/t for c,v in g.items()}; q=spy.asof(pd.Timestamp(e))/spy.asof(pd.Timestamp(x)); a*=t-cost; b*=q
        print(f"{x} to {e}: paper {100*(t-cost-1):+.2f}%  SPY {100*(q-1):+.2f}%")
    print(f"Total: paper {100*(a-1):+.2f}%  SPY {100*(b-1):+.2f}%  over {len(K)} pick(s). Fewer than 36 months says almost nothing.")
if __name__=="__main__": {"pick":pick,"report":report}.get(sys.argv[1] if len(sys.argv)>1 else "",lambda:sys.exit(__doc__))()
