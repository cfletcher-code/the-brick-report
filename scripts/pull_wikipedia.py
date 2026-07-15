"""Pull monthly Wikipedia pageviews for LEGO-related articles across WE language editions.

Second demand proxy alongside Google Trends. Free Wikimedia REST API, no key.
Outputs one CSV per language into data/raw/wikipedia/. Resumable (skips existing).
Missing articles on a given wiki are logged and skipped.
"""
import sys
import time
from pathlib import Path
from urllib.parse import quote

import pandas as pd
import requests

OUT = Path(__file__).resolve().parent.parent / "data" / "raw" / "wikipedia"
OUT.mkdir(parents=True, exist_ok=True)

API = ("https://wikimedia.org/api/rest_v1/metrics/pageviews/per-article/"
       "{project}/all-access/user/{article}/monthly/2015070100/2026070100")
HEADERS = {"User-Agent": "lego-portfolio-analysis (charles.w.fletcher@outlook.com)"}

# language edition -> WE market proxy
PROJECTS = ["en.wikipedia", "de.wikipedia", "fr.wikipedia",
            "nl.wikipedia", "es.wikipedia", "it.wikipedia"]

ARTICLES = ["Lego", "Lego Star Wars", "Lego Technic", "Lego City",
            "Lego Duplo", "Lego Harry Potter", "The Lego Group"]


def main() -> int:
    for project in PROJECTS:
        lang = project.split(".")[0]
        path = OUT / f"pageviews_{lang}.csv"
        if path.exists():
            print(f"skip {path.name} (exists)")
            continue
        frames = []
        for article in ARTICLES:
            url = API.format(project=project, article=quote(article.replace(" ", "_"), safe=""))
            r = requests.get(url, headers=HEADERS, timeout=60)
            if r.status_code == 404:
                print(f"  missing on {lang}: {article}")
                continue
            r.raise_for_status()
            items = r.json().get("items", [])
            frames.append(pd.DataFrame([
                {"article": article, "month": it["timestamp"][:6], "views": it["views"]}
                for it in items
            ]))
            time.sleep(0.5)
        if frames:
            df = pd.concat(frames, ignore_index=True)
            df.to_csv(path, index=False)
            print(f"OK {path.name}: {len(df)} rows")
    return 0


if __name__ == "__main__":
    sys.exit(main())
