-- ============================================================
-- 02_marts.sql — analysis-ready marts, one per job-spec lens
-- ============================================================

CREATE SCHEMA IF NOT EXISTS mart;

-- ---------- Core set dimension (real building sets only) ----------
CREATE OR REPLACE TABLE mart.sets AS
SELECT
    b.set_num, b.name, b.year, b.theme, b.theme_group, b.subtheme,
    COALESCE(NULLIF(b.pieces, 0), r.num_parts)          AS pieces,
    b.minifigs, b.uk_rrp, b.de_rrp, b.us_rrp,
    b.rating, b.review_count, b.age_min, b.availability,
    b.theme_group = 'Licensed'                          AS is_licensed,
    COALESCE(b.age_min >= 18, false)                    AS is_adult,
    CASE WHEN b.uk_rrp IS NOT NULL AND COALESCE(NULLIF(b.pieces,0), r.num_parts) > 0
         THEN b.uk_rrp / COALESCE(NULLIF(b.pieces,0), r.num_parts) END AS ppp_uk,
    CASE
        WHEN b.uk_rrp < 10   THEN '£0–10'
        WHEN b.uk_rrp < 25   THEN '£10–25'
        WHEN b.uk_rrp < 50   THEN '£25–50'
        WHEN b.uk_rrp < 100  THEN '£50–100'
        WHEN b.uk_rrp < 250  THEN '£100–250'
        WHEN b.uk_rrp >= 250 THEN '£250+'
    END AS price_tier
FROM stg.bs_sets b
LEFT JOIN stg.rb_sets r USING (set_num)
WHERE b.category = 'Normal';

-- ---------- Lens 1: assortment & portfolio mix ----------
CREATE OR REPLACE TABLE mart.assortment_yearly AS
SELECT
    year,
    count(*)                                            AS sku_count,
    avg(pieces)                                         AS avg_pieces,
    median(pieces)                                      AS med_pieces,
    avg(is_licensed::INT)                               AS licensed_share,
    avg(is_adult::INT)                                  AS adult_share,
    count(uk_rrp)                                       AS skus_with_rrp,
    median(uk_rrp)                                      AS med_uk_rrp,
    median(ppp_uk)                                      AS med_ppp_uk
FROM mart.sets
GROUP BY year;

-- ---------- Lens 1b: supply complexity (the 2004 turnaround story) ----------
CREATE OR REPLACE TABLE mart.complexity_yearly AS
SELECT
    s.year,
    count(DISTINCT ip.part_num)                         AS unique_parts,
    count(DISTINCT ip.color_id)                         AS unique_colors,
    count(DISTINCT ip.part_num || '|' || ip.color_id)   AS unique_elements
FROM stg.rb_sets s
JOIN stg.rb_inventories i ON i.set_num = s.set_num AND i.version = 1
JOIN stg.rb_inventory_parts ip ON ip.inventory_id = i.id
WHERE s.year BETWEEN 1970 AND 2026
GROUP BY s.year;

-- ---------- Lens 2: pricing (nominal vs real, UK vs DE) ----------
-- UK CPI rebased so the latest month = 1.0 (prices expressed in today's £)
CREATE OR REPLACE TABLE mart.pricing_yearly AS
WITH cpi AS (
    SELECT year(month) AS yr, avg(cpi_index) AS cpi
    FROM stg.uk_cpi GROUP BY 1
), latest AS (
    SELECT cpi FROM cpi ORDER BY yr DESC LIMIT 1
)
SELECT
    s.year,
    count(s.uk_rrp)                                     AS n_priced,
    median(s.uk_rrp)                                    AS med_rrp,
    median(s.ppp_uk)                                    AS med_ppp,
    median(s.ppp_uk) * (SELECT cpi FROM latest) / c.cpi AS med_ppp_real,
    median(s.uk_rrp) * (SELECT cpi FROM latest) / c.cpi AS med_rrp_real
FROM mart.sets s
JOIN cpi c ON c.yr = s.year
WHERE s.uk_rrp IS NOT NULL
GROUP BY s.year, c.cpi;

-- UK vs DE price parity on identical sets (EUR converted at monthly FX)
CREATE OR REPLACE TABLE mart.uk_de_parity AS
WITH fx AS (
    SELECT year(month) AS yr, avg(per_eur) AS gbp_per_eur
    FROM stg.fx_monthly WHERE currency = 'gbp' GROUP BY 1
)
SELECT
    s.year,
    count(*)                                            AS n_sets,
    median(s.de_rrp * f.gbp_per_eur / s.uk_rrp)         AS de_premium_ratio
FROM mart.sets s
JOIN fx f ON f.yr = s.year
WHERE s.uk_rrp > 0 AND s.de_rrp > 0
GROUP BY s.year;

-- ---------- Lens 3: promotions (street price vs RRP) ----------
CREATE OR REPLACE TABLE mart.promo_monthly AS
SELECT
    price_month,
    month(strptime(price_month, '%Y-%m'))               AS cal_month,
    theme,
    theme_group,
    count(*)                                            AS n_obs,
    avg(1 - street_price_pln / pl_rrp)                  AS avg_discount
FROM stg.price_monthly
WHERE status IN ('Available now', 'Temporarily out of stock')
  AND pl_rrp > 0 AND street_price_pln > 0
  AND street_price_pln BETWEEN pl_rrp * 0.3 AND pl_rrp * 1.5   -- drop data glitches
GROUP BY 1, 2, 3, 4;

-- ---------- Lens 3b: aftermarket premium after retirement ----------
CREATE OR REPLACE TABLE mart.aftermarket AS
SELECT
    number, name, theme, theme_group, year, pl_rrp,
    max(street_price_pln / pl_rrp)                      AS peak_premium,
    max(street_price_pln)                               AS peak_street
FROM stg.price_monthly
WHERE status = 'Retired Product'
  AND pl_rrp > 0 AND street_price_pln > 0
GROUP BY 1, 2, 3, 4, 5, 6;

-- ---------- Lens 4: WE market demand momentum ----------
CREATE OR REPLACE TABLE mart.demand_momentum AS
WITH ranked AS (
    SELECT market, week, interest,
           row_number() OVER (PARTITION BY market ORDER BY week DESC) AS rn
    FROM stg.trends_headline
)
SELECT
    market,
    avg(interest) FILTER (rn <= 52)                     AS last_52w,
    avg(interest) FILTER (rn BETWEEN 53 AND 104)        AS prior_52w,
    avg(interest) FILTER (rn <= 52)
      / NULLIF(avg(interest) FILTER (rn BETWEEN 53 AND 104), 0) - 1 AS yoy_growth
FROM ranked
GROUP BY market;

CREATE OR REPLACE TABLE mart.demand_seasonality AS
SELECT
    market,
    avg(interest) FILTER (month(week) = 12)
      / avg(interest) FILTER (month(week) BETWEEN 2 AND 10) AS december_lift
FROM stg.trends_headline
GROUP BY market;

CREATE OR REPLACE TABLE mart.theme_momentum AS
WITH long AS (
    SELECT market, week, term, interest FROM (
        SELECT market, week,
               star_wars, technic, harry_potter, botanicals, f1
        FROM stg.trends_themes
    ) UNPIVOT (interest FOR term IN (star_wars, technic, harry_potter, botanicals, f1))
), ranked AS (
    SELECT *, row_number() OVER (PARTITION BY market, term ORDER BY week DESC) AS rn
    FROM long
)
SELECT
    market, term,
    avg(interest) FILTER (rn <= 52)                     AS last_52w,
    avg(interest) FILTER (rn BETWEEN 53 AND 104)        AS prior_52w,
    avg(interest) FILTER (rn <= 52)
      / NULLIF(avg(interest) FILTER (rn BETWEEN 53 AND 104), 0) - 1 AS yoy_growth
FROM ranked
GROUP BY market, term;

-- ---------- Lens 5: consumer shift & engagement funnel ----------
CREATE OR REPLACE TABLE mart.adult_shift AS
SELECT
    year,
    avg(is_adult::INT)                                  AS adult_sku_share,
    sum(uk_rrp) FILTER (is_adult) / NULLIF(sum(uk_rrp), 0) AS adult_value_share,
    avg(pieces) FILTER (is_adult)                       AS adult_avg_pieces,
    avg(pieces) FILTER (NOT is_adult)                   AS kids_avg_pieces
FROM mart.sets
WHERE year BETWEEN 2010 AND 2026
GROUP BY year;

CREATE OR REPLACE TABLE mart.engagement AS
SELECT
    theme, theme_group,
    count(DISTINCT number)                              AS n_sets,
    sum(wanted_by)  / count(*)                          AS avg_wanted,
    sum(owned_by)   / count(*)                          AS avg_owned,
    sum(wanted_by)::DOUBLE / NULLIF(sum(owned_by), 0)   AS want_own_ratio,
    avg(rating) FILTER (rating > 0)                     AS avg_rating
FROM (SELECT DISTINCT number, name, theme, theme_group, wanted_by, owned_by, rating
      FROM stg.price_monthly)
GROUP BY theme, theme_group
HAVING count(DISTINCT number) >= 20;
