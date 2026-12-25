# SPY 0DTE straddle: paper-trading prototype

**Status: UNPROVEN.** Paper trading only. It places no orders and is not financial advice. It is unrelated to the game
project.

## Hypothesis
On days when the model expects SPY to move more from 10:15 a.m. ET to the close than options imply (the top 20% of
scores), buying the at-the-money call and put and holding to the close is profitable after costs, at real prices.

## Results so far (simulated option prices)
SPY prices are real. Option prices are estimated from the VIX1D open. One contract, average per trade:

| Option prices | Development (Apr 2023-Jun 2025), 110 trades | Final test (Jul 2025-Dec 2026), 100 trades |
|---|---|---|
| As estimated | +$29 (48% wins) | +$36 (43% wins) |
| 5% higher (most realistic) | +$17 (44% wins) | +$20 (40% wins) |
| 10% higher | +$5 (41% wins) | +$5 (39% wins) |

- **It missed the pass mark set beforehand:** t >= 2.6 at every price level, because five designs were tried. It reached
  1.8 as estimated and 1.0 at prices 5% higher.
- **A few big wins carry it.** At prices 5% higher, removing the best 5 of 210 trades turns the total negative.
- **It is uneven.** At prices 5% higher, 2024 and 2026 made money, and 2023 and 2025 lost.
- Real end-of-day straddles cost about 2-6% more than the estimate (15 days, Nov 24-Dec 23, 2026). Real 10:15 prices
  have not been tested.
- The final-test period has been looked at many times, so it is no longer a clean test.
- In its favor, it beat about 98% of random picks of the same number of days. It was also profitable on 2019-2023 data
  priced from VIX9D, a rough stand-in that probably flatters it.

## What failed before
**Selling an iron fly on calm days (the previous version of this prototype).** Its earlier results were inflated by a data
error: Yahoo sometimes reports the previous close as today's VIX1D open. On 2026-11-23 that created a fake profit of about
$1,300. With those days removed:

- The total fell from +$5,056 to +$3,720 in the final test, and from +$2,144 to +$1,904 in development.
- With Questrade SPY prices for June 30-Dec 22, 2026 (36 trades), it lost $127.
- With option volatility set 12.5% lower, development lost $799.

Also failed: a wider iron fly, a stricter iron fly, an iron condor, and models that predict direction.

## How to run
Needs `curl`, Python 3.12, `pip install -r requirements.txt`, and a Tauric key. In a cloud session the saved key is used
automatically. Elsewhere, set `TAURIC_API_KEY` in your terminal. Never commit it.

| When (ET) | Command | What it does |
|---|---|---|
| 10:15-10:30 a.m. | `python3 model.py signal` | Logs today's signal and strike |
| Right after | `python3 model.py cost 2.95` | Saves the real cost per share: call ask plus put ask |
| After 4:15 p.m. | `python3 model.py settle` | Fills in the results |
| Any time | `python3 model.py report` | Compares estimated prices with real prices |

Enter the cost every day, including no-trade days, because that measures the price gap fastest. Skip days when the market
closes early, which the test excluded.

`signal --dry-run` logs nothing. `backtest` repeats the test; run `update` first. The first download takes about 14 minutes
and 650 Tauric credits. Price data stays in `data/`, which is not committed. Commit `paper_log.csv` to keep your record.

## Decision rule
- **Stop** if, after 20 logged days, the real cost averages 10% or more above the estimate.
- **Stop** if it loses money on real historical 10:15 prices, if those are bought.
- **Judge** paper results only after at least 40 settled trades at real prices.
- **Do not** change the locked settings during the test.
- SPY options can be assigned, so a real position would need closing before 4:00 p.m. ET.

## Findings
None yet.
