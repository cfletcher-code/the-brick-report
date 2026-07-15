"""Pull the LEGO set catalog with RRP data from the Brickset API v3.

Reads BRICKSET_API_KEY from a .env file in the project root.
Saves one JSON file per (year, page) into data/raw/brickset/.
Resumable: skips files that already exist, stops cleanly if the daily
API quota (100 getSets calls) is exhausted — just re-run tomorrow.

Pulls newest years first: RRP coverage is richest post-2000, so if we
hit the quota, the most valuable data is already on disk.
"""
import json
import sys
import time
from pathlib import Path

import requests

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "data" / "raw" / "brickset"
OUT.mkdir(parents=True, exist_ok=True)

API = "https://brickset.com/api/v3.asmx/getSets"
PAGE_SIZE = 500
YEARS = list(range(2027, 1948, -1))  # newest first


def load_key() -> str:
    env = ROOT / ".env"
    if env.exists():
        for line in env.read_text().splitlines():
            if line.startswith("BRICKSET_API_KEY="):
                return line.split("=", 1)[1].strip().strip('"').strip("'")
    print("ERROR: put BRICKSET_API_KEY=<your key> in .env at the project root")
    sys.exit(1)


def get_page(key: str, year: int, page: int) -> dict:
    params = {"pageSize": PAGE_SIZE, "pageNumber": page, "year": str(year)}
    r = requests.get(API, params={
        "apiKey": key, "userHash": "", "params": json.dumps(params),
    }, timeout=60)
    r.raise_for_status()
    return r.json()


def main() -> int:
    key = load_key()
    calls = 0
    for year in YEARS:
        page = 1
        while True:
            path = OUT / f"sets_{year}_p{page}.json"
            if path.exists():
                data = json.loads(path.read_text(encoding="utf-8"))
            else:
                data = get_page(key, year, page)
                calls += 1
                if data.get("status") != "success":
                    msg = data.get("message", "")
                    print(f"STOP at {year} p{page}: {msg or data}")
                    print(f"(made {calls} calls this run; re-run to resume)")
                    return 1
                path.write_text(json.dumps(data), encoding="utf-8")
                print(f"OK {year} p{page}: {len(data.get('sets', []))} sets "
                      f"(matches={data.get('matches')})")
                time.sleep(2)
            if data.get("matches", 0) <= page * PAGE_SIZE:
                break
            page += 1
    print(f"Done. {calls} API calls this run.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
