# SPY 0DTE iron fly: paper-trading prototype

**Status:** in progress, paper trading only. It places no orders and is not financial advice. It is unrelated to the game project.

## Hypothesis
On days when the model expects SPY to move less from 10:15 a.m. ET to the close than options imply, selling a
limited-risk iron fly is profitable after costs, at real prices.

## Biggest open problem
On the first day checked (2026-12-22), real trades around 10:15 gave a credit of about $2.45. The model assumed $2.80,
so the real credit was 12.5% lower. In testing, option prices about 14% below the assumption erased the development
profit. If this gap is typical, the strategy probably does not work.

## Results so far (simulated option prices)

| | Development (Apr 2023-Jun 2025) | Final test (Jul 2025-Dec 2026) |
|---|---|---|
| Trades | 138 | 105 |
| Win rate | 62% | 60% |
| Average per trade | +$16 | +$47 |
| Worst trade | -$948 | -$431 |

- SPY prices are real. Option prices are estimated from the VIX1D open, with the level set from two trades on one day.
- About 10 model strategies were tried, so some of this may be luck.
- It lost about $1,100 across 2024. An extra $16 of cost per trade erased the development profit.
- Models that predicted direction (calls or puts) failed.
- The test holds to the close. SPY options can be assigned, so a real position would need closing before 4:00 p.m. ET.

## How to run
Needs `curl`, Python 3.12, `pip install -r requirements.txt`, and a Tauric key. In a cloud session the saved key is used
automatically. Elsewhere, set `TAURIC_API_KEY` in your terminal. Never commit it.

| When (ET) | Command | What it does |
|---|---|---|
| 10:15-10:30 a.m. | `python3 model.py signal` | Logs today's signal and strikes |
| Right after | `python3 model.py credit 2.35` | Saves the real credit per share from your broker |
| After 4:15 p.m. | `python3 model.py settle` | Fills in the results |
| Any time | `python3 model.py report` | Compares model prices with real prices |

Enter the credit every day, including no-trade days, because that measures the price gap fastest. Use the bid for the two
options sold and the ask for the two bought.

`signal --dry-run` logs nothing. `backtest` repeats the test; run `update` first. The first download takes about 14 minutes
and 650 Tauric credits. Price data stays in `data/`, which is not committed. Commit `paper_log.csv` to keep your record.

## Decision rule
- **Stop** if, after 20 logged days, the real credit averages 10% or more below the model credit.
- **Judge** only after at least 40 settled trades at real prices.
- **Do not** change the locked settings during the test.

## Findings
None yet.
