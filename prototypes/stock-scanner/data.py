"""Downloads SEC filings (free) and Yahoo daily prices into data/. Usage: python3 data.py [--refresh]"""
import json,subprocess,time,os,sys,random
from concurrent.futures import ThreadPoolExecutor
H=os.path.dirname(os.path.abspath(__file__)); B=os.path.join(H,"data",""); FRESH="--refresh" in sys.argv
U={int(k):v for k,v in json.load(open(os.path.join(H,"universe.json"))).items()}   # SEC id: [symbol, name, earlier SEC ids]
TAGS="""Revenues RevenueFromContractWithCustomerExcludingAssessedTax RevenueFromContractWithCustomerIncludingAssessedTax SalesRevenueNet SalesRevenueGoodsNet RevenuesNetOfInterestExpense GrossProfit CostOfRevenue CostOfGoodsAndServicesSold CostOfGoodsSold NetIncomeLoss OperatingIncomeLoss IncomeLossFromContinuingOperationsBeforeIncomeTaxesExtraordinaryItemsNoncontrollingInterest InterestExpense DepreciationDepletionAndAmortization DepreciationAmortizationAndAccretionNet DepreciationAndAmortization NetCashProvidedByUsedInOperatingActivities NetCashProvidedByUsedInOperatingActivitiesContinuingOperations PaymentsToAcquirePropertyPlantAndEquipment PaymentsToAcquireProductiveAssets Assets StockholdersEquity LongTermDebt LongTermDebtNoncurrent LongTermDebtCurrent DebtCurrent CashAndCashEquivalentsAtCarryingValue AssetsCurrent LiabilitiesCurrent WeightedAverageNumberOfDilutedSharesOutstanding PaymentsForRepurchaseOfCommonStock PaymentsOfDividendsCommonStock PaymentsOfDividends EarningsPerShareDiluted""".split()
SEC="research-client/1.0"
def get(u,ua):
    for k in range(4):
        r=subprocess.run(["curl","-sS","-m","90","--compressed","-A",ua,"-w","\n%{http_code}",u],capture_output=True,text=True).stdout
        b,_,c=r.rpartition("\n")
        if c=="200": return b
        if c=="404": return None
        time.sleep(3*(k+1)+random.random())
def save(p,o):
    json.dump(o,open(p+".tmp","w")); os.replace(p+".tmp",p); return 1
def facts(c):
    p=B+f"facts/{c}.json"
    if os.path.exists(p) and not FRESH: return 1
    o={}
    for k in [c]+U[c][2]:
        b=get(f"https://data.sec.gov/api/xbrl/companyfacts/CIK{k:010d}.json",SEC)
        if not b: continue
        d=json.loads(b)["facts"]; g=d.get("us-gaap",{})
        for t in TAGS:
            for unit,v in g.get(t,{}).get("units",{}).items():
                if unit in("USD","shares","USD/shares"): o.setdefault(t,[]).extend((x.get("start"),x["end"],x["val"],x["filed"],x["form"]) for x in v)
        if k==c:
            for v in d.get("dei",{}).get("EntityCommonStockSharesOutstanding",{}).get("units",{}).values(): o["dei"]=[(None,x["end"],x["val"],x["filed"],x["form"]) for x in v]
    s=get(f"https://data.sec.gov/submissions/CIK{c:010d}.json",SEC); s=json.loads(s) if s else {}
    return save(p,{"sic":s.get("sic"),"name":U[c][1],"f":o}) if o else 0
def announcements(c):   # 8-K item 2.02 times, used by earnings_test.py
    p=B+f"ann/{c}.json"
    if os.path.exists(p) and not FRESH: return 1
    o=set()
    for k in [c]+U[c][2]:
        b=get(f"https://data.sec.gov/submissions/CIK{k:010d}.json",SEC)
        if not b: continue
        f=json.loads(b)["filings"]; L=[f["recent"]]
        for x in f["files"]:
            if x["filingTo"]>="2011-01-01":
                z=get("https://data.sec.gov/submissions/"+x["name"],SEC)
                if z: L.append(json.loads(z))
        for r in L: o|={a for a,m,i in zip(r["acceptanceDateTime"],r["form"],r["items"]) if m=="8-K" and "2.02" in i}
    return save(p,sorted(o))
def price(sy,p):
    if os.path.exists(p) and not FRESH: return 1
    b=get(f"https://query1.finance.yahoo.com/v8/finance/chart/{sy}?interval=1d&period1=1230768000&period2={int(time.time())}&events=div%2Csplit","Mozilla/5.0")
    if not b: return 0
    r=json.loads(b)["chart"]["result"][0]
    if "timestamp" not in r: return 0
    q=r["indicators"]["quote"][0]; rd=lambda a:[None if v is None else float("%.6g"%v) for v in a]
    return save(p,{"s":sy,"t":[t//86400 for t in r["timestamp"]],"c":rd(q["close"]),"a":rd(r["indicators"]["adjclose"][0]["adjclose"]),"v":q["volume"],"h":rd(q["high"]),"l":rd(q["low"]),"split":[(e["date"]//86400,e["numerator"]/e["denominator"]) for e in r.get("events",{}).get("splits",{}).values()]})
if __name__=="__main__":
    for x in("facts","px","etf","ann"): os.makedirs(B+x,exist_ok=True)
    for s in("SPY","BIL","MTUM","VLUE","QUAL","USMV","RSP"): price(s,B+f"etf/{s}.json")
    with ThreadPoolExecutor(5) as a, ThreadPoolExecutor(4) as b:
        F=a.map(facts,U); P=b.map(lambda c:price(U[c][0],B+f"px/{c}.json"),U); print("filings",sum(x or 0 for x in F),"prices",sum(x or 0 for x in P),"of",len(U))
    with ThreadPoolExecutor(6) as a: print("announcement lists",sum(a.map(announcements,U)))
