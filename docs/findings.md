# The Brick Report — Analysis Findings
*Western Europe Insight Product · working prototype on public data · July 2026*

All figures computed in SQL (DuckDB) over: Rebrickable catalog (27,345 sets, 1949–2027), Brickset RRP data (23,243 sets, UK/DE/US), CC-BY monthly price panel (615,864 set-months, 2018–2023), Google Trends (6 WE markets, 5 years weekly), Wikipedia pageviews (6 language editions), ONS CPI / ECB HICP & FX. Building sets only (Brickset category "Normal") unless noted.

---

## 1. Demand momentum — Western Europe is accelerating everywhere, France fastest
Search interest for LEGO, last 52 weeks vs prior 52:

| Market | YoY growth | December lift vs baseline |
|---|---|---|
| **FR** | **+37.5%** | 2.37× |
| IT | +21.6% | 2.35× |
| ES | +21.3% | **2.81×** |
| GB | +20.6% | 1.84× |
| NL | +10.7% | 1.57× |
| DE | +10.5% | 1.93× |

**So what:** growth is broad-based — no WE market is declining — but France is compounding at 3× the pace of Germany. Spain is the most Christmas-concentrated market (2.8× December lift), the UK the flattest; seasonal inventory and media plans should not be uniform across the region.

## 2. Theme heat — Botanicals is the breakout; F1 wave building; Technic softening
YoY search growth by theme:

| Theme | GB | DE | FR | NL | ES | IT |
|---|---|---|---|---|---|---|
| Botanicals | +287% | +867% | **+1,433%** | +556% | n/a | +738% |
| F1 | +35% | +44% | +69% | −2% | +24% | +20% |
| Harry Potter | 0% | −5% | +21% | +3% | +4% | +3% |
| Star Wars | +1% | −2% | +17% | −1% | −3% | +9% |
| Technic | −1% | **−9%** | +3% | −6% | −6% | −4% |

**Volume context (rate without base misleads):** within each market's Trends payload, theme volumes are directly comparable. In France: Star Wars 22.6 index pts (+17%), F1 15.4 (+69%), Technic 15.2 (+3%), Harry Potter 15.1 (+21%), Botanicals 0.9 (+1,433%).

**So what:** **F1 is the real headline — the only theme that is both big and accelerating** (15.4 pts, +69% in FR). Botanicals is the question mark: explosive growth from a near-zero base — watch, don't over-rotate. Star Wars is the cash cow (+17% on the largest base). Technic softness matters most where its audience is biggest: Italy (25.3 pts, −4%) and the Netherlands (18.1 pts, −5.5%); the DE −9% is on a small base (7.8 pts). Merchandising F1 ahead of race weekends is an obvious play.

## 3. The adult pivot — 16% of SKUs, ~35–40% of assortment value
18+ sets barely existed before 2020. Now:

| Year | 18+ share of SKUs | 18+ share of assortment value (RRP-weighted) |
|---|---|---|
| 2020 | 4.5% | 21% |
| 2023 | 10.5% | 35% |
| 2026 | **15.9%** | **36%** |

Average set size grew 145 pieces (1995) → 648 (2026); median RRP £14 (2004) → £45 (2025).

**So what:** premiumisation is structural, not cyclical. The adult segment carries value share ~2.3× its SKU share — the portfolio's profit-density engine.

## 4. Pricing myth-bust — LEGO is *not* getting more expensive per piece
- Nominal median price-per-piece: **flat at ~9–10p for twenty years** (8.1p in 2002 → 9.2p in 2026)
- **Real** (CPI-deflated) price-per-piece: **−52% since 2010** (19.3p → 9.2p in today's money); −40% vs 2002 (15.3p)
- Rising ticket prices (£20 → £45 median) are entirely composition: bigger sets, not dearer bricks
- Germany is consistently **2–4% cheaper** than the UK on identical sets (FX-adjusted, 2016–2026)

**So what:** the "LEGO inflation" narrative is a size effect. There is a defensible external value story — and a measurable UK price premium worth understanding (VAT, channel mix, or strategy).

## 5. Promotions — discounts deepest *before* the peak, and licensed IP holds price
Street-price vs RRP (Polish retail panel, 2018–2023, ~35K monthly observations):
- Discount depth builds through autumn — **Sep–Nov average 22–23%** — then *tightens to 17.6% in December*: retail holds margin exactly when demand peaks
- **Licensed sets are discounted half as deep as unlicensed** (11.5% vs 19.1%)

**So what:** licensed IP is not just a demand driver, it is a *price-integrity* asset. Promo-calendar discipline in Q4 is real and exploitable in planning.

## 6. Complexity — the 2004 lesson is being unlearned
- Unique colours: 32 (1994) → **113 at the 2004 crisis peak** → cut to 60 by 2008 (the famous turnaround, visible in raw data)
- But unique *elements* (part × colour): 6,822 (2004) → **14,765 (2025), an all-time high**, 2.2× the crisis peak
- Driven by licensing (45% of 2026 SKUs) and set gigantism

**So what:** the exact metric the 2004 turnaround fixed has quietly doubled past its crisis level. Worth a supply-chain-cost lens before it becomes a margin problem.

## 7. Engagement funnel — pockets of unmet demand
Want-to-own ratios (community panel): Education (1.27), Monkie Kid (0.84), Advanced Models (0.76), Trains (0.67) lead — demand outstripping ownership. Aftermarket: retired **licensed** sets reach a median **2.5× peak price premium** — franchise heat and the retirement calendar are demand levers.

## Caveats (stated on the dashboard)
- Search interest and Wikipedia pageviews are demand *proxies*, not sell-out
- Wikipedia pageviews decline platform-wide (−7% to −29% YoY) and are used only directionally; note FR declines least, consistent with Trends
- Promo panel is Polish retail — treated as a WE promo-behaviour proxy, labelled as such
- RRP coverage pre-2005 is sparse; pricing analyses start at 2005 (n ≥ 36/yr)
- Independent analysis; not affiliated with or endorsed by the LEGO Group
