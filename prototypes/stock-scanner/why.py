"""Plain-language case for and against each pick, built only from filed figures, the price and pick_reasons.json (what moved the frozen model's ranking).
Changes no list, price or rule."""
pct=lambda v:f"{100*v:.0f}%"
usd=lambda v:f"${abs(v)/1e9:,.1f}bn" if abs(v)>=1e9 else f"${abs(v)/1e6:,.0f}M"
def change(v): a,b=v[-2],v[-1]; return None if a is None or b is None or a<=0 else b/a-1
def case(r,E,note=None):
    """returns (reasons for, reasons against), strongest first"""
    f=r["fs"]; F=[]; A=[]; rv,ni=change(r["rev"]),r["ni"]; g=change(ni); pe=r["pe"]; num=isinstance(pe,(int,float)); e=lambda n:(E.get(n) or [0,None]); loss=pe=="loss"; pay=r["payout"] or 0
    spec=loss and pay<.01; note=note or {}
    if note: A.append(note["risk"])
    cash=r["fcf"] and r["fcf"]>=.05
    if num and pe<=22 and (f.get("value") or 0)>=60 and not note.get("pe_misleads"): F.append(f"it looks cheap at {pe:.1f} times the past year's earnings"+(f", and free cash flow is {pct(r['fcf'])} of its market value" if cash else ""))
    elif cash: F.append(f"free cash flow is {pct(r['fcf'])} of its market value")
    if pay>=.05: F.append(f"it returned {pct(pay)} of its market value to shareholders over the past year through dividends and buybacks")
    if g is not None and .05<=g<=1: F.append(f"profit rose {pct(g)} over the past 12 months, to {usd(ni[-1])}")
    elif g is None and ni[-2] is not None and ni[-1] and ni[-2]<=0<ni[-1]: F.append(f"it went from a {usd(ni[-2])} loss to a {usd(ni[-1])} profit")
    if loss and (r["fcf"] or 0)>=.02: F.append("it brings in cash even though it reports a loss")
    elif (f.get("quality") or 0)>=70 and not loss: F.append(f"it ranks above {f['quality']}% of large US companies for profitability and cash generation")
    if rv is not None and rv>=.10: F.append(f"revenue grew {pct(rv)}")
    if r["c"]>r["m50"] and r["c"]>r["m200"]: F.append("the price is above both its 50-day and 200-day averages")
    if e("dip")[0]>=.2 and (e("dip")[1] or 0)>=60: F.append("it fell recently, and the model expects part of that to come back")
    if spec: A.append(f"it loses money ({usd(ni[-1])} in the past year) and pays nothing out. The model likes this type because it soared in 2020, but since 2021 its picks like this have slightly trailed the average large company" if ni[-1] else "it loses money")
    elif loss: A.append(f"it lost {usd(ni[-1])} in the past year" if ni[-1] else "it loses money")
    if num and pe>=40: A.append(f"it's expensive at {pe:,.0f} times earnings")
    elif not loss and (f.get("value") if f.get("value") is not None else 50)<=25: A.append("it's expensive for its industry")
    if g is not None and g<=-.05: A.append(f"profit fell {pct(-g)} over the past 12 months")
    if g is not None and g>1: A.append(f"profit is {1+g:.1f} times last year's, a jump that often includes a one-time gain or follows a bad year")
    if g is None and ni[-2] is not None and ni[-1] and ni[-2]<=0<ni[-1]: A.append("last year's loss makes this year's improvement look bigger than it is")
    if r["c"]<r["m50"] and r["c"]<r["m200"]: A.append("the price is weak: it's below both its 50-day and 200-day averages")
    if (f.get("earnings") if f.get("earnings") is not None else 50)<=20: A.append("its latest quarter was weak against a year ago")
    if r["fcf"] is not None and r["fcf"]<0 and not spec: A.append("it spent more cash than it brought in")
    if (f.get("quality") if f.get("quality") is not None else 50)<=15 and not spec: A.append("its profitability is low for its industry")
    if rv is not None and rv<=-.02: A.append(f"revenue fell {pct(-rv)}")
    if r["roe"] and r["roe"]>1: A.append("its return on equity looks huge only because buybacks and debt have left it little equity")
    if not A: A.append("no single figure stands out, but it has had only a quick check and the model is unproven")
    return F,A
N={"value":("cheapness against its industry","its profile as an expensive stock","its valuation"),"payout":("high dividends and buybacks","its profile as a company that pays little out","its payouts"),"quality":("strong profitability","its low profitability","its profitability"),"growth":("disciplined spending","fast asset growth","its asset growth"),"earnings":("a strong latest quarter","a weak latest quarter","its latest quarter"),
   "momentum":("a strong run over the past year","a weak run over the past year","its price trend over the past year"),"trend":("being above its long-term average","being well below its long-term average","its position against its long-term average"),"dip":("a recent fall","a recent rise","its recent price moves"),"risk":("steady trading","big price swings","its price swings"),"size":("being smaller","being larger","its size")}
def driver(E):
    """the two input groups that lifted the model's ranking most"""
    z=sorted(((v[0],n,v[1]) for n,v in E.items() if v[0]>=.2),reverse=True)[:2]; w=lambda n,p:N[n][2 if p is None or 40<p<60 else 0 if p>=60 else 1]
    return " and ".join(w(n,p) for _,n,p in z)
