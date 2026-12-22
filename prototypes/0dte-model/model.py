"""Paper-trading prototype: SPY 0DTE iron fly on days the model expects to be calm. Places no trades."""
import argparse, csv, datetime as DT, json, math, os, subprocess, time, warnings
from collections import defaultdict
from pathlib import Path
from zoneinfo import ZoneInfo
import numpy as np
from sklearn.ensemble import HistGradientBoostingRegressor

warnings.filterwarnings("ignore")
HERE = Path(__file__).resolve().parent
DATA, LOG = HERE / "data", HERE / "paper_log.csv"
NY = ZoneInfo("America/New_York")
# Locked settings from the test. Changing them invalidates the README results.
DECAY, ATM_RATIO, QUANTILE, WARMUP, CUT = 0.98, 0.87, 0.4, 60, DT.date(2025, 7, 1)
HIST_START = "2017-01-03"
FIELDS = ["date", "logged_at", "signal", "late", "score", "threshold", "spot", "put_wing", "strike", "call_wing",
          "model_credit", "last_trade_credit", "real_credit", "spy_close", "pnl_model", "pnl_real"]


def curl(url, *extra):
    r = subprocess.run(["curl", "-sS", "-m", "40", *extra, url], capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(f"Download failed: {r.stderr.strip()[:300]}")
    return r.stdout


def tauric(tool, args):
    """In the cloud the saved key is added by the network proxy; elsewhere set TAURIC_API_KEY."""
    head = ["-H", "Content-Type: application/json", "-H", "Accept: application/json, text/event-stream",
            "-H", "MCP-Protocol-Version: 2025-06-18"]
    cfg = None
    if os.environ.get("TAURIC_API_KEY"):
        # Passed on stdin so the key never appears in the process list.
        cfg = f'header = "Authorization: Bearer {os.environ["TAURIC_API_KEY"]}"\n'
        head += ["-K", "-"]
    body = json.dumps({"jsonrpc": "2.0", "id": 1, "method": "tools/call", "params": {"name": tool, "arguments": args}})
    r = subprocess.run(["curl", "-sS", "-m", "40", "-X", "POST", *head, "-d", body, "https://mcp.tauric.ai/mcp"],
                       capture_output=True, text=True, input=cfg)
    for line in r.stdout.splitlines():
        line = line[5:].strip() if line.startswith("data:") else line
        try:
            d = json.loads(line)
        except ValueError:
            continue
        out = d.get("result", {}).get("structuredContent")
        if out and "error" not in out:
            return out
    raise SystemExit(f"Tauric request failed: {(r.stdout or r.stderr)[:300]}")


def yahoo(symbol, interval, rng):
    d = json.loads(curl(f"https://query1.finance.yahoo.com/v8/finance/chart/{symbol}?interval={interval}&range={rng}",
                        "-A", "Mozilla/5.0"))
    r = (d["chart"]["result"] or [None])[0]
    if not r:
        raise SystemExit(f"Yahoo returned nothing for {symbol}")
    q = r["indicators"]["quote"][0]
    return [(DT.datetime.fromtimestamp(t, NY), q["open"][i], q["high"][i], q["low"][i], q["close"][i])
            for i, t in enumerate(r.get("timestamp") or [])], r["meta"]


def bars(start, end):
    out, cur = {}, None
    while True:
        a = {"symbol": "SPY", "interval": "15m", "start": start, "end": end, "limit": 100}
        if cur:
            a["after"] = cur
        t = time.time()
        r = tauric("list_security_history", a)
        for b in r["data"]:
            out[b["started_at"]] = [b[k] for k in ("open", "high", "low", "close", "volume")]
        cur = r.get("next_cursor")
        if not cur:
            return out
        time.sleep(max(0, 1.3 - (time.time() - t)))  # stay under 60 requests a minute


def update():
    DATA.mkdir(exist_ok=True)
    f, today = DATA / "spy15.json", DT.datetime.now(NY).date().isoformat()
    if not f.exists():
        print("First run: downloading SPY history (about 14 minutes, about 650 Tauric data credits)...")
        hist = bars(HIST_START, today)
    else:
        hist = json.loads(f.read_text())
        new = bars((DT.date.fromisoformat(max(hist)[:10]) - DT.timedelta(days=5)).isoformat(), today)
        k = min(x for x in new if x in hist)
        scale = new[k][3] / hist[k][3]  # history is dividend-adjusted, so rescale it after a new dividend
        if abs(scale - 1) > 1e-6:
            hist = {t: [*(x * scale for x in b[:4]), b[4]] for t, b in hist.items()}
        hist.update(new)
    f.write_text(json.dumps(hist))
    for name, sym, rng in (("vix", "%5EVIX", "10y"), ("vix9d", "%5EVIX9D", "10y"), ("vix1d", "%5EVIX1D", "5y")):
        rows = {b[0].date().isoformat(): [b[1], b[4]] for b in yahoo(sym, "1d", rng)[0] if b[1] and b[4]}
        (DATA / f"{name}.json").write_text(json.dumps(rows))


class Model:
    def __init__(self):
        days = defaultdict(list)
        for k, b in sorted(json.loads((DATA / "spy15.json").read_text()).items()):
            t = DT.datetime.fromisoformat(k.replace("Z", "+00:00")).astimezone(NY)
            if 570 <= t.hour * 60 + t.minute < 960:
                days[t.date()].append(b)
        self.today = DT.datetime.now(NY).date()
        vix, v9, v1 = ({DT.date.fromisoformat(d): x for d, x in json.loads((DATA / f"{n}.json").read_text()).items()}
                       for n in ("vix", "vix9d", "vix1d"))
        self.live = len(days.get(self.today, [])) >= 3 and self.today in v1
        # Today only ever uses its first three bars, so the signal cannot see later prices.
        ds = [d for d in sorted(days) if d != self.today and len(days[d]) == 26]
        if self.live:
            days[self.today] = days[self.today][:3]
            ds.append(self.today)
        self.O = np.array([days[d][0][0] for d in ds])
        self.S = np.array([days[d][2][3] for d in ds])
        self.C = np.array([days[d][-1][3] for d in ds])
        hi = np.array([max(b[1] for b in days[d]) for d in ds])
        lo = np.array([min(b[2] for b in days[d]) for d in ds])
        h3 = np.array([max(b[1] for b in days[d][:3]) for d in ds])
        l3 = np.array([min(b[2] for b in days[d][:3]) for d in ds])
        vol = np.array([sum(b[4] for b in days[d][:3]) for d in ds])
        O, S, C = self.O, self.S, self.C
        X, idx = [], []
        for i in range(21, len(ds)):
            p = ds[i - 1]
            if p not in vix or p not in v9:
                continue
            c, s = C[:i], vix[p][1] / 100 / 15.87
            r, rest = np.diff(np.log(c[-21:])), np.abs(np.log(C[i - 20:i] / S[i - 20:i]))
            X.append([math.log(O[i] / c[-1]) / s, math.log(S[i] / O[i]) / s, (h3[i] - l3[i]) / S[i] / s,
                      (S[i] - l3[i]) / max(h3[i] - l3[i], .01), r[-1] / s, sum(r[-5:]) / s, sum(r) / s, r.std() / s,
                      vix[p][1], v9[p][1] / vix[p][1], math.log(vol[i] / vol[i - 20:i].mean()),
                      (S[i] - hi[i - 1]) / S[i] / s, (S[i] - lo[i - 1]) / S[i] / s, rest.mean() / s,
                      rest[-5:].mean() / s, ds[i].weekday() == 0, ds[i].weekday() == 4, ds[i].weekday() == 2])
            idx.append(i)
        self.X, self.idx, self.days = np.array(X, float), np.array(idx), [ds[i] for i in idx]
        self.sd0 = np.array([vix[ds[i - 1]][1] / 100 / 15.87 for i in idx])
        self.target = np.abs(np.log(C[self.idx] / S[self.idx]) / self.sd0)
        self.iv = np.array([v1[d][0] / 100 / 15.87 * DECAY * math.sqrt(345 / 390) if d in v1 else np.nan
                            for d in self.days])

    def scores(self):
        """Predicted move / option-implied move, always fitted on earlier days only."""
        n = len(self.target) - self.live  # today's outcome is unknown, so it is never trained on
        pred = np.full(len(self.target), np.nan)
        for a in range(500, len(self.target), 21):
            m = HistGradientBoostingRegressor(max_depth=3, learning_rate=.03, max_iter=120, min_samples_leaf=60,
                                              l2_regularization=10, random_state=0)
            pred[a:a + 21] = m.fit(self.X[:min(a, n)], self.target[:min(a, n)]).predict(self.X[a:a + 21])
        return pred * self.sd0 / self.iv

    def signals(self):
        R, seen, out = self.scores(), [], []
        for k, r in enumerate(R):
            if np.isnan(r):
                continue
            if len(seen) >= WARMUP:
                th = np.quantile(seen, QUANTILE)
                out.append((k, r, th, r < th))
            seen.append(r)
        return out


def option(S, K, s, sg):
    x = sg * (S - K)
    d = x / s
    return x * .5 * (1 + math.erf(d / 2 ** .5)) + s * math.exp(-d * d / 2) / math.sqrt(2 * math.pi)


def fly(S, sd):
    """Strikes and model credit per share, after 1 cent of slippage per leg."""
    K, w = round(S), max(1, round(1.5 * sd))
    credit = (option(S, K, sd, 1) + option(S, K, sd, -1) - option(S, K + w, sd * .95, 1)
              - option(S, K - w, sd * 1.15, -1) - .04)
    return K, w, credit


def result(credit, K, w, close):
    return (credit - min(abs(close - K), w)) * 100 - 5.2  # $5.20 = estimated fees


def backtest(_):
    m = Model()
    rows = [(m.days[k], result(*[(c, K, w) for K, w, c in [fly(m.S[m.idx[k]], m.S[m.idx[k]] * m.iv[k] * ATM_RATIO)]][0],
                               m.C[m.idx[k]]))
            for k, _, _, go in m.signals() if go and not (m.live and k == len(m.days) - 1)]
    for name, v in (("Development", [p for d, p in rows if d < CUT]), ("Final test", [p for d, p in rows if d >= CUT])):
        v = np.array(v)
        print(f"{name}: {len(v)} trades, {100 * (v > 0).mean():.0f}% wins, average ${v.mean():.2f}, "
              f"total ${v.sum():.0f}, worst ${v.min():.0f}")


def read_log():
    return list(csv.DictReader(LOG.open())) if LOG.exists() else []


def write_log(rows):
    with LOG.open("w", newline="") as f:
        w = csv.DictWriter(f, FIELDS)
        w.writeheader()
        w.writerows(rows)


def last_trades(day, K, w):
    total, now = 0, DT.datetime.now(NY)
    for sg, right, strike in ((1, "C", K), (1, "P", K), (-1, "C", K + w), (-1, "P", K - w)):
        sym = f"SPY{day:%y%m%d}{right}{strike * 1000:08d}"
        meta = yahoo(sym, "5m", "1d")[1]
        t = DT.datetime.fromtimestamp(meta["regularMarketTime"], NY)
        print(f"  {'SELL' if sg > 0 else 'BUY '} {strike} {'call' if right == 'C' else 'put '}  "
              f"last ${meta['regularMarketPrice']:.2f} at {t:%H:%M}")
        if t.date() != day or (now - t).total_seconds() > 1800:
            total = None
        elif total is not None:
            total += sg * meta["regularMarketPrice"]
    return total


def signal(a):
    now = DT.datetime.now(NY)
    if now.hour * 60 + now.minute < 615:
        raise SystemExit("Too early: run this between 10:15 and 10:30 a.m. ET.")
    if any(r["date"] == now.date().isoformat() for r in read_log()):
        raise SystemExit("Today is already logged.")
    update()
    m = Model()
    if not m.live:
        raise SystemExit("No complete 9:30-10:15 data for today. Is the market open?")
    k, score, th, go = m.signals()[-1]
    if m.days[k] != m.today:
        raise SystemExit("Could not score today: VIX data for the previous session is missing.")
    late = now.hour * 60 + now.minute > 630
    S = float(m.S[-1])
    K, w, credit = fly(S, S * m.iv[k] * ATM_RATIO)
    print(f"{m.today}: {'PAPER TRADE' if go else 'NO TRADE'} (score {score:.3f}, trades when below {th:.3f})")
    if late:
        print("Late run: the signal uses 10:15 data, but option prices are from now. Excluded from the report.")
    print(f"SPY at 10:15: {S:.2f}. Iron fly {K - w}/{K}/{K + w}, model credit ${credit:.2f}")
    traded = last_trades(m.today, K, w)
    print(f"Credit from last trades: {'unavailable or stale' if traded is None else f'${traded:.2f}'}")
    if a.dry_run:
        return print("Dry run: nothing logged.")
    row = dict.fromkeys(FIELDS, "")
    row.update(date=m.today, logged_at=f"{now:%H:%M}", signal="trade" if go else "none", late=int(late),
               score=f"{score:.4f}", threshold=f"{th:.4f}", spot=f"{S:.2f}", put_wing=K - w, strike=K, call_wing=K + w,
               model_credit=f"{credit:.2f}", last_trade_credit="" if traded is None else f"{traded:.2f}")
    write_log(read_log() + [row])
    print("Logged. Now add the real credit from your broker: python3 model.py credit AMOUNT")


def credit(a):
    rows, day = read_log(), a.date or DT.datetime.now(NY).date().isoformat()
    hit = [r for r in rows if r["date"] == day]
    if not hit:
        raise SystemExit(f"No log entry for {day}.")
    width = int(hit[0]["call_wing"]) - int(hit[0]["strike"])
    if not 0 < a.amount < width:
        raise SystemExit(f"Enter the credit per share, between 0 and {width} (for example 2.35).")
    hit[0]["real_credit"] = f"{a.amount:.2f}"
    write_log(rows)
    print(f"Saved a real credit of ${a.amount:.2f} for {day}.")


def settle(_):
    rows, now, n = read_log(), DT.datetime.now(NY), 0
    closes = {b[0].date().isoformat(): b[4] for b in yahoo("SPY", "1d", "1y")[0] if b[4]}
    for r in rows:
        done = r["date"] < now.date().isoformat() or now.hour * 60 + now.minute >= 975
        if not done or r["date"] not in closes:
            continue
        K, w = int(r["strike"]), int(r["call_wing"]) - int(r["strike"])
        r["spy_close"] = f"{closes[r['date']]:.2f}"
        r["pnl_model"] = f"{result(float(r['model_credit']), K, w, closes[r['date']]):.2f}"
        if r["real_credit"]:
            r["pnl_real"] = f"{result(float(r['real_credit']), K, w, closes[r['date']]):.2f}"
        n += 1
    write_log(rows)
    print(f"Settled {n} day(s).")


def report(_):
    rows = [r for r in read_log() if r["late"] == "0"]
    trades = [r for r in rows if r["signal"] == "trade"]
    print(f"{len(rows)} on-time days logged, {len(trades)} trade signals")
    ratio = [float(r["real_credit"]) / float(r["model_credit"]) for r in rows if r["real_credit"]]
    if ratio:
        print(f"Real credit / model credit: {np.mean(ratio):.2f} over {len(ratio)} days (below 1.00 is worse than tested)")
    for name, col in (("Model prices", "pnl_model"), ("Real prices", "pnl_real")):
        v = np.array([float(r[col]) for r in trades if r[col]])
        if len(v):
            print(f"{name}: {len(v)} trades, {100 * (v > 0).mean():.0f}% wins, average ${v.mean():.2f}, total ${v.sum():.2f}")
    if len([r for r in trades if r["pnl_real"]]) < 40:
        print("Fewer than 40 settled trades at real prices: too early to judge.")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    s = p.add_subparsers(required=True)
    x = s.add_parser("signal"); x.add_argument("--dry-run", action="store_true"); x.set_defaults(f=signal)
    x = s.add_parser("credit"); x.add_argument("amount", type=float); x.add_argument("--date"); x.set_defaults(f=credit)
    for n, f in (("settle", settle), ("report", report), ("backtest", backtest), ("update", lambda _: update())):
        s.add_parser(n).set_defaults(f=f)
    a = p.parse_args()
    a.f(a)
