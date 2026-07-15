# Design Brief v2 — "The Brick Report"
### A playful, state-of-the-art LEGO portfolio dashboard · Western Europe

## The one-line brief
Design a data-storytelling dashboard that feels the way opening a LEGO box feels — bright, joyful, precise — while delivering commercial insight sharp enough for a boardroom. **Serious insight, joyful delivery.** Guiding spirit: *"Only the best is good enough."*

## What it presents (real findings — use these as specimen content)
1. **Western Europe demand is accelerating everywhere** — France fastest: **+37.5% YoY** search demand (3× Germany's pace). Spain is the most Christmas-loaded market (2.8× December lift).
2. **Botanicals is the breakout theme** — +287% (UK) to **+1,433% (FR)** YoY. F1's second wave is building. Technic is softening at home (DE −9%).
3. **The adult pivot** — 18+ sets: 0% → **16% of SKUs carrying 36% of assortment value** in six years. Average set: 145 pieces (1995) → **648 (2026)**.
4. **The price-per-piece myth, busted** — flat at ~9p nominal for 20 years, **−40% in real terms since 2010**. Bigger sets, not dearer bricks.
5. **Promotions** — discounts peak Sep–Nov (23%) then *tighten* in December (17.6%). **Licensed sets discount half as deep** (11.5% vs 19.1%).
6. **Complexity creep** — the 2004 crisis fixed 113 colours down to 60; unique elements have since climbed to **14,765 — 2.2× the crisis peak**.
7. **Unmet demand pockets** — retired licensed sets reach **2.5× median aftermarket premium**; Education & Trains lead want-vs-own gaps.

## Art direction: "Playroom Precision"
Bright, tactile, toy-box joyful — with instruction-manual rigour underneath.

- **Canvas:** clean bright white `#FFFFFF` with warm-paper section bands `#FAF7F0`; generous whitespace
- **Hero colours (use with confidence, not restraint):** brick red `#D01012`, sunshine yellow `#FFCF00`, bright blue `#0055BF`, green `#237841` — big colour-blocked section headers, yellow highlight sweeps behind key numbers, red masthead energy
- **Keylines:** friendly 2–3px near-black `#1A1A18` outlines with 8px "brick-corner" radius — everything feels like a drawn diagram from a build manual
- **Chart palette (data series only — accessibility-validated, never substitute):** blue `#0055BF` · red `#C4281C` · ochre `#A98600` · green `#237841` in fixed order. Deltas: green up, red down
- **Motifs:** stud rows (4 circles) as section markers; 2×4 brick proportions in card grids; brick-stack progress indicator; scroll progress as a row of studs filling in
- **Type:** Poppins 800/900 display (rounded, Cera-Pro-spirited) at editorial scale — insight headlines are HUGE; Inter for body; tabular numerals everywhere data lives
- **Trademark guardrails (hard):** no LEGO logo/wordmark, no minifigure silhouettes, no photographed bricks as chrome. Footer disclaimer: "Independent analysis. Not affiliated with or endorsed by the LEGO Group."

## Playfulness — where the fun lives (and where it doesn't)
**Fun lives in:**
- **Motion:** bars assemble like bricks clicking into place (staggered, 250ms, once per scroll); KPI numerals count up; the section studs "pop in" one by one; a stacking-brick loading animation
- **Copy:** playful microcopy — section deks like "27,345 sets. 75 years. One very patient database." Chart titles state the insight with wit: "France is building fastest"
- **Colour:** confident colour-blocking, yellow marker-pen sweeps behind hero numbers
- **Details:** hover a KPI tile and its corner studs light up; an easter-egg brick hides in the footer
**Fun never touches:** chart accuracy, axis honesty, label legibility, or the data palette. No cartoon 3D bars, no skeuomorphic brick-charts as data marks, no scroll-jacking.

## Components to design
1. **Masthead** — kicker "WESTERN EUROPE · PORTFOLIO INTELLIGENCE", title "The Brick Report", stud row, date stamp, playful dek
2. **Hero stat band** — 3–4 huge count-up KPIs with yellow highlight sweeps (e.g. "+37.5% France demand YoY")
3. **Insight section header** — oversized numbered ("01–07"), colour-blocked, with witty dek
4. **Chart frame** — insight-as-title, subtitle, plot, legend chips, source footnote; the workhorse
5. **KPI stat tile** — label, big numeral, delta chip, corner-stud hover detail
6. **"So what" callout** — yellow highlight card, black keyline: the business takeaway
7. **Event annotation pill** — for timeline moments ("Hogwarts Legacy", "F1 launch")
8. **Market filter chips** — UK/DE/FR/NL/ES/IT toggle row, selected = black fill
9. **Theme momentum "league table"** — ranked rows with momentum arrows and mini-sparklines
10. **Choropleth map card** — WE regional demand with sequential legend
11. **Explorer panel** — scatter of 15,663 sets (price vs pieces), tier filter, tooltip card
12. **Caveats & method block** — honest, small, well-designed (data sources, proxy limitations)
13. **Footer** — sources, disclaimer, "built brick by brick with SQL" credit line
14. **Loading state** — CSS stacking-bricks micro-animation

## Chart rules (non-negotiable, all charts)
One y-axis, never dual. Thin marks: 2px lines, bars with 4px rounded tops and 2px gaps. Recessive hairline grid `#EEE9DD`. Direct labels on ≤4 key points. Hover crosshair + print-style annotated tooltip (paper bg, black keyline) on every time series. Legend chips whenever 2+ series. Text in ink colours only, never series colours. WCAG AA.

## Deliverables
Design tokens (colour, type scale, spacing, radii, motion timing), then every component above as a specimen card using the real findings content from this brief.
