# Builds a month-end panel. Fundamentals use only filings dated on or before the day before the signal date.
import json,os,glob,numpy as np,pandas as pd,datetime as D,sys
from concurrent.futures import ProcessPoolExecutor
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"data","")
spy=json.load(open(B+"etf/SPY.json")); CAL=np.array(spy["t"]); dt=pd.to_datetime(CAL,unit="D")
ME=[i for i in range(len(CAL)-1) if dt[i].month!=dt[i+1].month]+([len(CAL)-1]); ME=[i for i in ME if dt[i]>=pd.Timestamp("2011-06-01")]
day=lambda s:(D.date.fromisoformat(s)-D.date(1970,1,1)).days
REV=["Revenues","RevenueFromContractWithCustomerExcludingAssessedTax","RevenueFromContractWithCustomerIncludingAssessedTax","SalesRevenueNet","SalesRevenueGoodsNet","RevenuesNetOfInterestExpense"]
class F:
    def __init__(s,f): s.f={k:sorted([(None if a is None else day(a),day(e),v,day(fi)) for a,e,v,fi,fm in x if v is not None and fm[:4] in("10-K","10-Q","20-F","40-F")],key=lambda r:r[3]) for k,x in f.items()}
    def known(s,tag,t): return [r for r in s.f.get(tag,()) if r[3]<t]
    def inst(s,tags,t,back=0):   # latest balance-sheet value (or the one about a year earlier)
        best=None
        for g in tags:
            r=[x for x in s.known(g,t) if x[1]>t-560-back]
            if not r: continue
            e=max(x[1] for x in r)
            if back:
                c=[x for x in r if abs(x[1]-(e-365))<=20]
                if not c: continue
                r=c; e=max(x[1] for x in r)
            v=[x for x in r if x[1]==e][-1]
            if best is None or e>best[0]: best=(e,v[2])
        return best[1] if best and (back or best[0]>t-400) else np.nan
    def ttm(s,tags,t,back=0):
        best=None
        for g in tags:
            m={}
            for a,e,v,fi in s.known(g,t):
                if a is not None: m[(a,e)]=v
            if not m: continue
            if back:
                emax=max(e for _,e in m); m={k:v for k,v in m.items() if k[1]<=emax-back+20}
                if not m: continue
            yr=[k for k in m if 350<=k[1]-k[0]<=380]
            if not yr: continue
            y=max(yr,key=lambda k:k[1]); val,end=m[y],y[1]
            ytd=[k for k in m if abs(k[0]-y[1]-1)<=8 and 60<k[1]-k[0]<300]
            if ytd:
                q=max(ytd,key=lambda k:k[1]); p=[k for k in m if abs(k[0]-y[0])<=8 and abs((k[1]-k[0])-(q[1]-q[0]))<=8]
                if p: val,end=m[y]+m[q]-m[p[0]],q[1]
            if best is None or end>best[0]: best=(end,val)
        return best[1] if best and best[0]>t-400-back else np.nan
    def sue(s,t):   # seasonal earnings surprise, only if reported in the past 95 days
        q={}
        for a,e,v,fi in s.known("EarningsPerShareDiluted",t):
            if a is not None and 80<=e-a<=100: q.setdefault(e,(v,fi))
        if len(q)<8: return np.nan
        E=sorted(q); d=[]
        for e in E:
            p=[x for x in E if abs(e-365-x)<=12]
            if p: d.append((e,q[e][0]-q[p[0]][0],q[e][1]))
        if len(d)<5 or d[-1][2]<t-95: return np.nan
        sd=np.std([x[1] for x in d[-9:-1]]); return np.clip(d[-1][1]/sd,-10,10) if sd>0 else np.nan
def one(cik):
    try:
        x=json.load(open(B+f"facts/{cik}.json")); p=json.load(open(B+f"px/{cik}.json"))
    except Exception: return []
    fm=sorted((r[3],r[4]) for r in x["f"].get("Assets",[]))
    if not fm or fm[-1][1][:4] in("20-F","6-K","40-F"): return []
    f=F(x["f"]); g=lambda k:pd.Series(p[k],index=p["t"],dtype=float); 
    ix=lambda s:s[~s.index.duplicated()].reindex(CAL)
    c,a,v,h,l=(ix(g(k)) for k in "cavhl"); cv,av=c.values,a.values
    lr=np.log(a).diff(); ma=lambda n:a.rolling(n,min_periods=int(n*.9)).mean().values
    vol=lr.rolling(252,min_periods=200).std().values*252**.5; hi=c.rolling(252,min_periods=200).max().values
    up=a.diff().clip(lower=0).ewm(alpha=1/14).mean();dn=(-a.diff().clip(upper=0)).ewm(alpha=1/14).mean(); rsi=(100*up/(up+dn)).values
    mac=(a.ewm(span=12).mean()-a.ewm(span=26).mean()); mh=((mac-mac.ewm(span=9).mean())/a).values
    m20=a.rolling(20).mean();s20=a.rolling(20).std(); bb=((a-m20)/(2*s20)).values
    dv=(c*v).rolling(60,min_periods=40).median().values; vr=(v.rolling(20).mean()/v.rolling(250,min_periods=200).mean()).values
    mx=lr.rolling(21,min_periods=15).max().values; m50,m200=ma(50),ma(200)
    sic=int(x["sic"] or 0); out=[]
    for j,i in enumerate(ME):
        if np.isnan(av[i]) or np.isnan(vol[i]) or i<260: continue
        t=CAL[i]
        sp=lambda dd:np.prod([q for dy,q in p["split"] if dy>dd]) if p["split"] else 1
        r=[q for q in f.known("WeightedAverageNumberOfDilutedSharesOutstanding",t) if q[0] is not None and q[1]>t-800 and q[2]>0]
        eps={(q[0],q[1],q[3]):q[2] for q in f.known("EarningsPerShareDiluted",t) if q[1]>t-800}
        im=[(q[1],q[2]/eps[(q[0],q[1],q[3])]*sp(q[3])) for q in f.known("NetIncomeLoss",t) if (q[0],q[1],q[3]) in eps and abs(eps[(q[0],q[1],q[3])])>=.15 and q[2]*eps[(q[0],q[1],q[3])]>0]
        de=[(q[1],q[2]*sp(q[3])) for q in f.known("dei",t) if q[1]>t-800 and q[2]>0]
        wa=[(q[1],q[2]*sp(q[3])) for q in r]; al=wa+im+de
        if not al or max(q[0] for q in al)<t-400: continue
        med=np.median([q[1] for q in al])          # typical share count over two years, all three sources, today's split basis
        ok=[q for q in al if med/3<q[1]<med*3 and q[0]>t-400]
        if not ok: continue
        for src in(wa,de,im):
            k=[q for q in src if q in ok]
            if k: n_sh=max(k,key=lambda q:q[0])[1]; break
        cap=cv[i]*n_sh
        if cap<3e8 or not(dv[i]>2e6): continue
        T=lambda tags,b=0:np.float64(f.ttm(tags,t,b)); I=lambda tags,b=0:np.float64(f.inst(tags,t,b)); n0=lambda z:0 if np.isnan(z) else z
        A=I(["Assets"]);A1=I(["Assets"],365);BE=I(["StockholdersEquity"]);rev=T(REV);ni=T(["NetIncomeLoss"])
        gp=T(["GrossProfit"])
        if np.isnan(gp): gp=rev-T(["CostOfRevenue","CostOfGoodsAndServicesSold","CostOfGoodsSold"])
        eb=T(["OperatingIncomeLoss"])
        if np.isnan(eb): eb=T(["IncomeLossFromContinuingOperationsBeforeIncomeTaxesExtraordinaryItemsNoncontrollingInterest"])+n0(T(["InterestExpense"]))
        da=T(["DepreciationDepletionAndAmortization","DepreciationAmortizationAndAccretionNet","DepreciationAndAmortization"])
        cfo=T(["NetCashProvidedByUsedInOperatingActivities","NetCashProvidedByUsedInOperatingActivitiesContinuingOperations"]);cx=T(["PaymentsToAcquirePropertyPlantAndEquipment","PaymentsToAcquireProductiveAssets"])
        debt=I(["LongTermDebt"]); 
        if np.isnan(debt): debt=n0(I(["LongTermDebtNoncurrent"]))+n0(I(["LongTermDebtCurrent"]))+n0(I(["DebtCurrent"]))
        ev=cap+debt-n0(I(["CashAndCashEquivalentsAtCarryingValue"])); fin=6000<=sic<6800
        pay=n0(T(["PaymentsForRepurchaseOfCommonStock"]))+n0(T(["PaymentsOfDividendsCommonStock","PaymentsOfDividends"]))
        ni1=T(["NetIncomeLoss"],365);rev1=T(REV,365);cfo1=np.nan;d1=I(["LongTermDebt","LongTermDebtNoncurrent"],365);d0=I(["LongTermDebt","LongTermDebtNoncurrent"])
        cr=I(["AssetsCurrent"])/I(["LiabilitiesCurrent"]);cr1=I(["AssetsCurrent"],365)/I(["LiabilitiesCurrent"],365)
        fs=np.nan if np.isnan(ni) or np.isnan(cfo) or np.isnan(A) else float(sum(int(bool(z)) for z in (ni>0,cfo>0,cfo>ni,ni/A>ni1/A1,(d0/A<=d1/A1 if not np.isnan(d0+d1) else True),cr>cr1,rev/A>rev1/A1,pay>0)))
        nx=av[ME[j+1]]/av[i]-1 if j+1<len(ME) else np.nan
        if j+1<len(ME) and np.isnan(nx):
            z=av[i:ME[j+1]+1]; z=z[~np.isnan(z)]; nx=z[-1]/av[i]-1
        W=lambda n,m:av[i-m]/av[i-n]-1 if not np.isnan(av[i-n]) else np.nan
        out.append(dict(cik=cik,sym=p["s"],name=x["name"],sic=sic,fin=fin,j=j,date=dt[i],ret=nx,cap=cap,adv=dv[i],price=cv[i],
          v_ey=ni/cap,v_ebitda=np.nan if fin or ev<=0 else (eb+n0(da))/ev,v_fcf=np.nan if fin else (cfo-n0(cx))/cap,v_bm=BE/cap,v_sales=np.nan if fin else rev/cap,v_payout=pay/cap,
          q_gpa=np.nan if fin else gp/A,q_roe=ni/BE if BE>0 else np.nan,q_cfoa=np.nan if fin else cfo/A,q_accr=np.nan if fin else -(ni-cfo)/A,q_growth=-(A/A1-1),q_f=fs,
          m_12_1=W(252,21),m_6_1=W(126,21),m_hi=cv[i]/hi[i],m_sue=f.sue(t),r_vol=-vol[i],r_max=-mx[i],
          t_ma200=av[i]/m200[i]-1,t_cross=m50[i]/m200[i]-1,t_rsi=-rsi[i],t_macd=mh[i],t_bb=-bb[i],t_volu=vr[i],t_rev=-W(21,0) if i>21 else np.nan,
          x_size=-np.log(cap)))
    return out
if __name__=="__main__":
    C=[int(os.path.basename(x)[:-5]) for x in glob.glob(B+"px/*.json")]
    with ProcessPoolExecutor() as ex: R=[r for o in ex.map(one,C,chunksize=8) for r in o]
    d=pd.DataFrame(R).replace([np.inf,-np.inf],np.nan); d.to_pickle(B+"panel.pkl"); print(len(d),d.cik.nunique(),d.date.min(),d.date.max()); print(d.groupby(d.date.dt.year).cik.nunique().to_dict()); print(d.isna().mean().round(2).to_dict())
