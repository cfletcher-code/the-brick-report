"""Export dashboard-ready JSON from lego.duckdb marts to site/data.json."""
import json
import sys
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parent.parent
con = duckdb.connect(str(ROOT / "lego.duckdb"), read_only=True)


def q(sql: str) -> list[dict]:
    cur = con.sql(sql)
    cols = cur.columns
    return [dict(zip(cols, row)) for row in cur.fetchall()]


data = {
    # 01 demand — weekly search interest per market (4-week smoothed)
    "demand_weekly": q("""
        SELECT market, week::VARCHAR AS week,
               round(avg(interest) OVER (PARTITION BY market ORDER BY week
                     ROWS BETWEEN 3 PRECEDING AND CURRENT ROW), 1) AS interest
        FROM stg.trends_headline ORDER BY market, week"""),
    "demand_momentum": q("""
        SELECT m.market, round(m.yoy_growth*100,1) AS yoy,
               round(s.december_lift,2) AS dec_lift
        FROM mart.demand_momentum m JOIN mart.demand_seasonality s USING (market)"""),

    # 02 themes — volume x momentum per market
    "theme_scatter": q("""
        SELECT market, term, round(last_52w,1) AS volume,
               round(yoy_growth*100,1) AS yoy
        FROM mart.theme_momentum WHERE last_52w IS NOT NULL"""),

    # 03 adult pivot
    "adult_shift": q("""
        SELECT year, round(adult_sku_share*100,1) AS sku_share,
               round(adult_value_share*100,1) AS value_share
        FROM mart.adult_shift WHERE year BETWEEN 2015 AND 2026 ORDER BY year"""),
    "set_size": q("""
        SELECT year, round(avg_pieces) AS avg_pieces
        FROM mart.assortment_yearly WHERE year BETWEEN 1980 AND 2026 ORDER BY year"""),

    # 04 pricing
    "ppp": q("""
        SELECT year, round(med_ppp*100,2) AS nominal_p,
               round(med_ppp_real*100,2) AS real_p,
               round(med_rrp,2) AS med_rrp
        FROM mart.pricing_yearly WHERE year BETWEEN 2005 AND 2026 ORDER BY year"""),

    # 05 promo
    "promo_calendar": q("""
        SELECT cal_month, round(sum(avg_discount*n_obs)/sum(n_obs)*100,1) AS discount
        FROM mart.promo_monthly GROUP BY cal_month ORDER BY cal_month"""),
    "promo_licensed": q("""
        SELECT CASE WHEN theme_group='Licensed' THEN 'Licensed' ELSE 'Unlicensed' END AS grp,
               round(sum(avg_discount*n_obs)/sum(n_obs)*100,1) AS discount
        FROM mart.promo_monthly WHERE theme_group IS NOT NULL GROUP BY 1"""),

    # 06 complexity
    "complexity": q("""
        SELECT year, unique_colors, unique_elements
        FROM mart.complexity_yearly WHERE year BETWEEN 1980 AND 2025 ORDER BY year"""),

    # 07 aftermarket + engagement
    "aftermarket": q("""
        SELECT theme_group, count(*) AS n, round(median(peak_premium),2) AS med_premium
        FROM mart.aftermarket GROUP BY 1 HAVING count(*) >= 150 ORDER BY 3 DESC"""),
    "engagement": q("""
        SELECT theme, round(want_own_ratio,2) AS want_own, n_sets
        FROM mart.engagement ORDER BY want_own_ratio DESC LIMIT 8"""),

    # explorer — every set with a UK price and a piece count
    "explorer": q("""
        SELECT set_num, name, year, theme, pieces, uk_rrp,
               is_licensed::INT AS lic, is_adult::INT AS adult
        FROM mart.sets
        WHERE uk_rrp IS NOT NULL AND pieces > 0 ORDER BY year, set_num"""),

    # assortment for context strip
    "assortment": q("""
        SELECT year, sku_count, round(licensed_share*100,1) AS licensed_pct
        FROM mart.assortment_yearly WHERE year BETWEEN 1980 AND 2026 ORDER BY year"""),

    "events": q("SELECT strftime(month,'%Y-%m') AS month, event, category, themes_affected FROM stg.events"),

    # true cross-country demand intensity (comparable: share of each country's searches)
    "countries": q("""
        WITH ranked AS (
            SELECT geoName AS country, geoCode AS code, lego AS intensity,
                   row_number() OVER (ORDER BY lego DESC) AS rk
            FROM read_csv_auto('data/raw/trends/countries_world.csv', header = true)
            WHERE lego > 0
        )
        SELECT country, code, intensity, rk FROM ranked
        WHERE rk <= 12 OR code IN ('GB','DE','FR','NL','ES','IT')
        ORDER BY intensity DESC"""),

    # sub-national demand within each WE market
    "regions": q("""
        SELECT market, region, interest FROM stg.trends_regions
        ORDER BY market, interest DESC"""),
}

out = ROOT / "site" / "data.json"
out.write_text(json.dumps(data, separators=(",", ":")), encoding="utf-8")
print(f"wrote {out} ({out.stat().st_size/1024:.0f} KB)")
for k, v in data.items():
    print(f"  {k}: {len(v)} rows")
sys.exit(0)
