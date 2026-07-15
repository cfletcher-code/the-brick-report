"""Pull sub-national Google Trends interest for 'lego' in each WE market.

Gives region-level demand maps (UK regions, German Laender, etc.).
Outputs one CSV per market into data/raw/trends/. Resumable.
"""
import sys
import time
from pathlib import Path

from trendspy import Trends

OUT = Path(__file__).resolve().parent.parent / "data" / "raw" / "trends"
OUT.mkdir(parents=True, exist_ok=True)

MARKETS = ["GB", "DE", "FR", "NL", "ES", "IT"]


def main() -> int:
    t = Trends()
    failures = 0
    for market in MARKETS:
        path = OUT / f"regions_{market}.csv"
        if path.exists():
            print(f"skip {path.name} (exists)")
            continue
        try:
            df = t.interest_by_region(["lego"], timeframe="today 5-y", geo=market)
            df.to_csv(path)
            print(f"OK {path.name}: {len(df)} regions")
        except Exception as e:  # noqa: BLE001
            failures += 1
            print(f"FAIL {path.name}: {e}")
        time.sleep(10)
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
