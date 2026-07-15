"""Pull LEGO search-interest data from Google Trends for Western Europe markets.

Outputs one CSV per (market, query-group) into data/raw/trends/.
Resumable: skips files that already exist. Re-run until all pulls succeed.
"""
import sys
import time
from pathlib import Path

from trendspy import Trends

OUT = Path(__file__).resolve().parent.parent / "data" / "raw" / "trends"
OUT.mkdir(parents=True, exist_ok=True)

MARKETS = ["GB", "DE", "FR", "NL", "ES", "IT"]
TIMEFRAME = "today 5-y"

# One call per market: headline brand interest.
HEADLINE = ["lego"]
# One call per market: theme momentum, measured relative to each other.
THEMES = ["lego star wars", "lego technic", "lego harry potter",
          "lego botanicals", "lego f1"]

PULLS = [("headline", HEADLINE), ("themes", THEMES)]


def main() -> int:
    t = Trends()
    failures = 0
    for market in MARKETS:
        for label, keywords in PULLS:
            path = OUT / f"{label}_{market}.csv"
            if path.exists():
                print(f"skip {path.name} (exists)")
                continue
            try:
                df = t.interest_over_time(keywords, timeframe=TIMEFRAME, geo=market)
                df.to_csv(path)
                print(f"OK   {path.name}  rows={len(df)}")
            except Exception as e:  # noqa: BLE001 - log and continue, script is resumable
                failures += 1
                print(f"FAIL {path.name}: {e}")
            time.sleep(10)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
