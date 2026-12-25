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
- About 25 versions have been tried on this history, so it can no longer give a clean test. **Do not tune further on it.**

## Earnings-surprise test (July 2012 to Dec 24, 2026, `earnings_test.py`)
Rules were fixed first. Buy the close of the session after the signal is known, hold 60 sessions, 15 bp cost per side.

| Version | Return a year | t against SPY |
|---|---|---|
| Top 10% price reaction to earnings news | 12.2% | -0.4 |
| Top 10% improvement in reported earnings | 14.4% | 0.3 |
| Strong on both | 14.4% | 0.3 |
| SPY | 14.4% | |

All failed. Adding earnings to the tilted version cut it from 14.5% to 14.3% a year.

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
| `python3 track.py pick` | After the last trading day of a month, logs the tilted version's holdings |
| `python3 track.py report` | Compares the paper picks with SPY |

`data/` is not committed. Commit `paper_log.csv` to keep your record. `universe.json` holds the company list as of Dec 2026.

## Decision rule
- The tilted version (`tilt.py`: TILT, QVM) is frozen. Do not change it during the paper test.
- The first 12 months only check that the process works. A lead this small would take decades to prove.
- Stop if it trails SPY by more than 5 points over any 12 months.

## Findings
See `Results`. Nothing here has earned the right to replace an index fund.
