# Design Brief — "The Brick Report"
### A Western Europe commercial insight dashboard · Brick Editorial art direction

## What this is
A one-page interactive analytics experience presenting real commercial insight on the LEGO product portfolio across Western Europe (UK, DE, FR, NL, ES, IT). It is a job-application portfolio piece: it must read as a **premium editorial data product** — the love child of a beautifully printed magazine and a modern analytics tool. Audience: senior commercial leaders. First impression target: *"this is the most polished analytics page I've seen this year."*

## Art direction: "Brick Editorial"
Warm, confident, tactile print-editorial design built from the visual language of construction-toy instruction manuals — without using any protected trade dress.

- **Canvas:** warm paper `#FAF7F0`; cards on white `#FFFFFF`
- **Keylines:** chunky, honest black `#1A1A18` borders (2–3px) around cards and section frames — instruction-manual diagram energy
- **Ink:** near-black `#1A1A18` primary text; `#6B6B64` secondary
- **Brand accents (UI only):** brick red `#D01012` for the masthead kicker, section numbers, and emphasis; brick yellow `#FFCF00` strictly as a highlight/marker background behind black text; blue `#0055BF` and green `#237841` sparingly
- **Chart palette (data series — accessibility-validated, do not substitute):** blue `#0055BF` · red `#C4281C` · ochre `#A98600` · green `#237841`, in that fixed order. Positive deltas `#237841`, negative `#C4281C`
- **Motifs:** rows of 4 circular "stud" dots as section markers; 8px brick-corner radius on cards; a subtle 2×4 grid rhythm in layout spacing. **Never** use the LEGO logo, wordmark, minifigure silhouettes, or actual brick photography as UI chrome
- **Type:** rounded geometric sans in the spirit of Cera Pro — use **Poppins** (800/900 for display, tight tracking) + **Inter** for body/UI; tabular numerals for all data. Big editorial scale contrast: massive section numerals, small disciplined labels, generous whitespace

## Components to design (the system)
1. **Masthead** — kicker line ("WESTERN EUROPE · INSIGHT PRODUCT"), title "The Brick Report", stud-row motif, date stamp
2. **Executive summary block** — numbered "so what / now what" calls, editorial pull-quote styling
3. **KPI stat tile** — label, huge numeral, delta chip (▲/▼ + % in green/red), optional micro-sparkline
4. **Section divider** — oversized section number, title, stud motif, one-line dek
5. **Chart frame** — title stating the insight (not the metric), subtitle, plot area, legend chips (colour dot + label), source line footer
6. **Insight callout card** — yellow-highlight "So what" box with black keyline
7. **Event annotation pill** — small marker + label for chart timelines (e.g. "Hogwarts Legacy release")
8. **Filter chip row** — market selector (UK/DE/FR/NL/ES/IT), time range, theme picker; selected = black fill/white text
9. **Explorer panel** — scatter/table hybrid card for browsing 27K sets
10. **Choropleth map card** — regional demand map frame with sequential-scale legend
11. **Footer** — data-source credits and the independence disclaimer ("Independent analysis. Not affiliated with or endorsed by the LEGO Group.")
12. **Loading state** — stacking-bricks micro-animation (CSS only)

## Chart rules (non-negotiable)
Thin marks; 2px lines; bars with 4px rounded ends and 2px gaps; one y-axis only, never dual; recessive hairline grid `#E8E4DA`; direct labels on ≤4 key points, never every point; hover crosshair + tooltip on all time series; legend always present for 2+ series; text never coloured in series hues.

## Feel of interaction
Scroll-triggered chart builds (respectful, once, no scroll-jacking); tooltips that feel print-annotated (black keyline, paper background); smooth 200ms ease transitions; everything keyboard-accessible; WCAG AA minimum. Light mode only for v1.

## Deliverables wanted from this brief
Design tokens (colour, type scale, spacing, radii, borders), then each component above as a specimen card with realistic LEGO-portfolio content (e.g. "Sets live: 1,400 · +8.2% YoY", "Avg UK RRP £42.30", themes like Icons/Technic/Star Wars in examples).
