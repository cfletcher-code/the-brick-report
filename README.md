# The Brick Report

**Live: [cfletcher-code.github.io/the-brick-report](https://cfletcher-code.github.io/the-brick-report/)**

An independent commercial analysis of the LEGO product portfolio across Western Europe: demand, pricing, promotions and portfolio health. Built as a working prototype of a Business Unit insight product, from public data, with SQL.

## What it shows

Seven findings, each with a business takeaway:

1. **France is searching fastest.** LEGO search demand grew in all six WE markets; France leads at +37.5% YoY from the region's lowest intensity base. Headroom, if sell-out confirms it.
2. **Big and fast beats fast alone.** Formula 1 is the only theme with both a large search audience and high growth (+69% in FR). Botanicals grows +1,433% from a near-zero base.
3. **The shelf grew up.** 18+ sets went from nothing in 2019 to 16% of SKUs carrying 36% of assortment value.
4. **The 9p brick never got dearer.** Median price per piece is flat in cash for twenty years and down 52% in real terms since 2010. Bigger boxes, not dearer bricks.
5. **Discounts before the feast.** Street discounts peak in September to November (~23%) and tighten in December (17.6%). Licensed sets discount ~8 points shallower than unlicensed.
6. **The 2004 lesson, quietly unlearned.** The crisis-era colour rationalisation held (113 to ~75 colours), but unique elements have more than doubled past the crisis peak (14,765 in 2025).
7. **Demand doesn't stop at retirement.** Retired licensed sets reach a median 2.5x price premium; want-vs-own gaps point at unmet demand in Education, Trains and big display models.

Plus an explorer of all 6,912 UK-priced building sets (price vs pieces, log-log, searchable).

## How it's built

| Layer | What |
|---|---|
| Data | Rebrickable catalog dumps (27,345 sets, 1949-2027) · Brickset API (23,243 sets, UK/DE/US RRP) · CC-BY academic price panel, 615,864 set-months ([DOI 10.34808/s25h-sx91](https://doi.org/10.34808/s25h-sx91)) · Google Trends (6 WE markets, weekly, 5y) · ONS CPI + ECB HICP/FX |
| Pipeline | Python pull scripts (`scripts/pull_*.py`) → DuckDB → SQL transforms (`sql/01_staging.sql`, `sql/02_marts.sql`): 18 staging tables, 12 analysis marts |
| Export | `scripts/export_data.py` → `site/data.json` |
| Front end | One hand-built HTML page, no chart libraries. SVG + canvas, accessibility-validated palette, keyboard-reachable tooltips |

## Reproduce it

```
pip install requests pandas openpyxl pyarrow duckdb trendspy
python scripts/pull_trends.py            # Google Trends, 6 markets
python scripts/pull_wikipedia.py         # Wikipedia pageviews
python scripts/pull_macro.py             # ONS CPI, ECB HICP + FX
python scripts/pull_brickset.py          # needs BRICKSET_API_KEY in .env
# Rebrickable dumps: https://rebrickable.com/downloads/ -> data/raw/rebrickable/
# Price panel xlsx: https://doi.org/10.34808/s25h-sx91 -> data/raw/pricing/
python scripts/run_sql.py sql/01_staging.sql sql/02_marts.sql
python scripts/export_data.py
```

Then open `site/index.html` with any static server.

## Honesty notes

Search interest is a demand proxy, not sell-out. The promo panel is Polish retail, used as a WE behaviour proxy and labelled as such. Pricing analyses start 2005 where RRP coverage is dense. Building sets only.

---

Independent analysis. Not affiliated with or endorsed by the LEGO Group. LEGO is a trademark of the LEGO Group.
