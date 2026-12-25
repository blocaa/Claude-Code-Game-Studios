import os
# full Yahoo daily history from 1985 for the same companies -> compact npz
import json,subprocess,time,os,random,numpy as np
from concurrent.futures import ThreadPoolExecutor
B=os.path.join(os.path.dirname(os.path.abspath(__file__)),"data","")
S={p[:-5]:None for p in os.listdir(B+"px")}
def one(c):
    o=B+f"pxl/{c}.npz"
    if os.path.exists(o): return 1
    s="SPY" if c=="SPY" else json.load(open(B+f"px/{c}.json"))["s"]
    for k in range(4):
        r=subprocess.run(["curl","-sS","-m","60","--compressed","-A","Mozilla/5.0","-w","\n%{http_code}",f"https://query1.finance.yahoo.com/v8/finance/chart/{s}?interval=1d&period1=473385600&period2={int(time.time())}"],capture_output=True,text=True).stdout
        b,_,code=r.rpartition("\n")
        if code=="200":
            r=json.loads(b)["chart"]["result"][0]; q=r["indicators"]["quote"][0]; f=lambda a:np.array([np.nan if v is None else v for v in a],dtype="float64")
            np.savez(o,t=np.array(r["timestamp"])//86400,a=f(r["indicators"]["adjclose"][0]["adjclose"]),c=f(q["close"]),v=f(q["volume"])); return 1
        if code=="404": return 0
        time.sleep(3*(k+1)+random.random())
    return 0
t=time.time()
with ThreadPoolExecutor(5) as ex: r=list(ex.map(one,["SPY"]+list(S)))
print("done",sum(r),"of",len(r),round(time.time()-t),"s")
