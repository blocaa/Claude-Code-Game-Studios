# US stock scanner: prototype

**Status: UNPROVEN.** A research watchlist and paper tracker. It places no orders and is not financial advice. It is
unrelated to the game project.

## Hypothesis
Ranking about 1,000 large US stocks each month on value, quality, momentum and risk, using only filings available at the
time, picks a portfolio that beats the S&P 500 after costs.

## Results (July 2011 to Dec 24, 2026, 15 bp cost per side)
| Version | Return a year | SPY, same period | Result |
|---|---|---|---|
| Main model, 30 stocks (rules fixed first) | 9.3% | 13.7% | Failed |
| Quality only, 30 stocks | 14.5% | 13.7% | Not proven (t 1.4 against equal weight, 0.6 against SPY) |
| **S&P-style mix tilted to quality, value and momentum** | **14.5%** | 13.7% | Not proven (t 0.35 against the same-data index) |
| 50 large quality and momentum stocks | 14.6% | 13.7% | Not proven (t 0.18 against the same-data index) |
| Machine learning, 30 stocks, from 2016 | 17.8% | 14.3% | Fails robustness: lead is mostly 2020, behind since 2021 |

- About 0.5 points a year of any lead is probably data bias: the rebuilt index itself beats SPY by that much.
- No chart signal reliably improved entry timing among good-quality, reasonably priced stocks.
- More than 40 versions have been tried on this history, so it can no longer give a clean test. **Do not tune further on it.**

## Earnings-surprise test (July 2012 to Dec 24, 2026, `earnings_test.py`)
Rules were fixed first. Buy the close of the session after the signal is known, hold 60 sessions, 15 bp cost per side.

| Version | Return a year | t against SPY |
|---|---|---|
| Top 10% price reaction to earnings news | 12.2% | -0.4 |
| Top 10% improvement in reported earnings | 14.4% | 0.3 |
| Strong on both | 14.4% | 0.3 |
| SPY | 14.4% | |

All failed. Adding earnings to the tilted version cut it from 14.5% to 14.3% a year.

## Machine-learning model (`ml_model.py`, frozen; 2014 to Dec 24, 2026, 15 bp cost per side)
Trees trained on all past years, retrained yearly, average of five random 80% company subsets, 30 stocks, kept while ranked in the top 90.

| Version | Return a year | SPY, same period | Test |
|---|---|---|---|
| **Frozen original** | **15.2%** | 13.1% | Not proven (t 0.9). Its five parts range from -0.8 to +2.5 points against SPY |
| Trained on the last 5 / 3 years | 11.9% / 10.9% | 13.1% | `ml_windows.py`, failed |
| With sector-rotation inputs | 5.7% | 13.1% | `ml_sectors.py`, failed |
| Leading industries only | 9.7% | 13.1% | `ml_sectors.py`, failed |

Prices only, 1993 to 2026 (`ml_long_history.py`): looked strong, but if 5 to 8% of picks a year had collapsed the lead is gone
(`ml_long_stress.py`). Sector-fund rotation alone (`sector_rotation.py`) has trailed SPY since 2013.

### Buy and sell points (`entry_exit.py`, 1,965 past picks)
| Buy rule | Average lead over SPY after 63 sessions |
|---|---|
| **Next close after the ranking** | **+0.80%** |
| Only if above the 200-day average | +0.71% |
| Limit order 3%, 5% or 10% below | +0.47% to +0.48% |
| RSI under 35 | +0.33% |
| New 20-day high | +0.16% |

| Sell rule | Return a year |
|---|---|
| **When the monthly ranking drops it** | **15.2%** |
| Plus a 25% stop | 14.7% |
| Plus a 20% / 15% stop | 14.2% / 10.8% |
| 15% stop and 20% target | 7.5% |

So: buy at the next close, sell on the ranking, with a 25% safety stop. 1,965 counts new additions (about 13 a month); 30 are always held.

### Printed price levels (`price_levels.py`)
| Level | Result on past picks |
|---|---|
| **Buy up to 3% above the ranking-day close**, skip if higher | +0.86% over SPY after 63 sessions against +0.80%; better in both halves, t 1.0 |
| Limit 2 to 5% below, then buy at the close anyway | +0.60 to +0.70%; no better |
| 25% stop, plus a target of +75% / +50% / +30% | 14.8% / 14.6% / 13.5% a year against 14.7% with the stop alone |

So the email prints a buy limit (3% above), the 25% stop and an optional +75% profit point. The paper record ignores the limit and the profit point.
Over 63 sessions 58% of new picks rose and 13% fell 25% or more at some point.

### Why a stock is on the list (`explain.py`, `why.py`)
`explain.py` refits the frozen model, checks it reproduces every rank, and measures how much each group of inputs lifts each pick. `why.py` turns that
and the filed figures into a case for and against. `companies.json` has one plain sentence per company; `review_notes.json` holds risks the
committee found (used for 45 days). The model often likes loss-making companies that pay nothing out: those picks beat the average company
by a lot in 2020 but trailed it by about 1 point a year since 2021, while its other picks led by about 5.

### Committee rules on past picks (`committee_test.py`)
| Version, 2014 to 2026 | Return a year | SPY |
|---|---|---|
| All 30 picks | 15.2% | 13.1% |
| Picks passing the hard rules, 1/30 each, rest in SPY | 12.1% | 13.1% |
| Passing picks only, fully invested | 5.2% | 13.1% |
| Passing picks, 1/30 each, rest in cash earning nothing | 0.5% | 13.1% |

- A median of 4 picks a month pass, and none in 13 of 156 months. Passed minus rejected is -9.8 points a year (t -1.8): not proven, and
  missing failed companies flatter the rejected ones. 21% of picks couldn't be fully checked and count as fails. The analysts' judgement can't be replayed.
- The 15.2% trades at the same close it ranks on. At the next close it is 15.5%, against 13.2% for SPY.
- Without 2020 the model made 12.3% against 12.7% for SPY. Turnover is 44% a month; at double the cost the return is 13.4%.

## Other tests that failed
- **Exit rules on random picks** (`exit_rules.py`, `exit_search.py`): 92 rules, none beat SPY since 2019. +20% / -15% trailed by about 3 points a year.
- **Insider buying** (`insider_test.py`, `insider_exits.py`, `insider_vs_spy.py`; 14 months, 2,031 companies): 0.6 to 1.0% better than
  similar-sized stocks over 60 sessions, which could be luck. These three need `data/ins.json`, an insider-trade download that isn't included.

## Morning email
`daily.py` turns `ml_picks.json` and `committee.csv` into `out/email.html` and charts. It sends nothing itself: a Claude scheduled task sends it
on weekdays. The model's list leads: buy at the first close after it, sell on the ranking or the stop. The five-agent committee is a second opinion and blocks nothing. Verdicts expire after 30 days. Rows tagged
`[ml quick check]` failed a hard rule (earnings growth, P/E, or price below both averages) and did not get the full committee. `committee.csv` compares with
SPY because these are US stocks.

## Fundamentals score (`fund_score.py`)
0 to 100 for each pick: equal thirds value, quality and earnings change, as a percentile of about 1,000 large US companies. Extra information; the
frozen model doesn't use it. On the model's past picks (2014 to 2026, before costs) the best 10 of 30 made 13.9% a year, the middle 10 12.3% and the
worst 10 29.4% (best minus worst t -2.2; missing failed companies flatter the worst group). **Not a buy signal.**

## Three-way paper record (`ml_track.py`)
Starts at the first close after the Dec 31, 2026 list: all 30 picks, committee BUYs only (spare money in cash) and SPY. The rules are fixed in
the file's header. `ml_prices.csv` is append-only so a stock that is later delisted stays in the record. Commit it with `ml_log.csv`.
The committee is a second opinion under test, not a proven filter; don't loosen its rules to get more BUYs.

## Limits
- Failed and acquired companies are mostly missing, which flatters every result.
- No foreign filers or TSX-only stocks. Berkshire Hathaway is missing (no usable share count).
- Prices come from Yahoo and filings from the SEC. Questrade was only used to spot-check 15 P/E ratios.

## Errors found and fixed
Share counts in the wrong units, non-audited filings overriding annual reports, companies whose SEC ID changed, and a broken
F-score. After the fixes the rebuilt index has a 0.997 monthly correlation with SPY.

## How to run
`pip install -r requirements.txt`, then from this folder:

| Command | What it does |
|---|---|
| `python3 data.py --refresh` | Downloads filings and prices (about 10 minutes, no key needed) |
| `python3 features.py` | Builds the monthly dataset. Run before anything below |
| `python3 scan.py` | Saves today's ranked list in `data/` |
| `python3 backtest.py`, `tilt.py`, `entry_timing.py`, `earnings_test.py` | Repeat the tests |
| `python3 machine_learning.py`, `ml_robustness.py` | Repeat the learning tests (set `OMP_NUM_THREADS=1` for the second) |
| `python3 ml_model.py preview` | Current machine-learning ranking, nothing logged |
| `python3 ml_model.py pick` | Before the first session of a month: logs the official 30 paper picks to `ml_log.csv` |
| `python3 explain.py` | Why the model ranks each current pick where it does. Run after `ml_model.py` |
| `python3 fund_score.py` | Scores the current picks. Run after `ml_model.py`; add `test` to repeat the test |
| `python3 ml_track.py` | Updates and prints the three-way paper record |
| `python3 committee_test.py` | Tests the committee's hard rules on past picks. Run `ml_windows.py` first |
| `python3 daily.py` | Builds the morning email in `out/` |
| `python3 long_prices.py` | Long price history, needed by `ml_long_history.py` and `ml_long_stress.py` |
| `python3 track.py pick` | After the last trading day of a month, logs the tilted version's holdings |
| `python3 track.py report` | Compares the paper picks with SPY |

`data/` is not committed. Commit `paper_log.csv` to keep your record. `universe.json` holds the company list as of Dec 2026.

## Decision rule
- The machine-learning model is frozen. Drop it if it trails SPY by more than 10 points over any 12 months. Good
  paper results alone don't move it to real money: tracking error is about 12 points a year, so even 36 months can't prove a small lead.
- The tilted version (`tilt.py`: TILT, QVM) is frozen. Do not change it during the paper test.
- The first 12 months only check that the process works. A lead this small would take decades to prove.
- Stop if it trails SPY by more than 5 points over any 12 months.

## Findings
See `Results`. Nothing here has earned the right to replace an index fund.
