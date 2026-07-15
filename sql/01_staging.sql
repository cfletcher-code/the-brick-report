-- ============================================================
-- 01_staging.sql — land every raw source as a clean staging table
-- Run from the project root against lego.duckdb
-- ============================================================

CREATE SCHEMA IF NOT EXISTS stg;

-- ---------- Rebrickable catalog ----------
CREATE OR REPLACE TABLE stg.rb_sets AS
SELECT set_num, name, year, theme_id, num_parts, img_url
FROM read_csv_auto('data/raw/rebrickable/sets.csv', header = true);

CREATE OR REPLACE TABLE stg.rb_themes AS
SELECT id, name, parent_id
FROM read_csv_auto('data/raw/rebrickable/themes.csv', header = true);

-- Resolve every theme to its root ancestor (max depth in practice is 3)
CREATE OR REPLACE TABLE stg.rb_theme_roots AS
WITH RECURSIVE walk AS (
    SELECT id, name, parent_id, id AS root_id, name AS root_name, 0 AS depth
    FROM stg.rb_themes
    WHERE parent_id IS NULL
    UNION ALL
    SELECT t.id, t.name, t.parent_id, w.root_id, w.root_name, w.depth + 1
    FROM stg.rb_themes t
    JOIN walk w ON t.parent_id = w.id
)
SELECT id AS theme_id, name AS theme_name, root_id, root_name, depth
FROM walk;

CREATE OR REPLACE TABLE stg.rb_colors AS
SELECT id, name, rgb, is_trans
FROM read_csv_auto('data/raw/rebrickable/colors.csv', header = true);

CREATE OR REPLACE TABLE stg.rb_inventories AS
SELECT * FROM read_csv_auto('data/raw/rebrickable/inventories.csv', header = true);

CREATE OR REPLACE TABLE stg.rb_inventory_parts AS
SELECT * FROM read_csv_auto('data/raw/rebrickable/inventory_parts.csv', header = true);

CREATE OR REPLACE TABLE stg.rb_minifigs AS
SELECT * FROM read_csv_auto('data/raw/rebrickable/minifigs.csv', header = true);

CREATE OR REPLACE TABLE stg.rb_inventory_minifigs AS
SELECT * FROM read_csv_auto('data/raw/rebrickable/inventory_minifigs.csv', header = true);

-- ---------- Brickset catalog with RRP ----------
CREATE OR REPLACE TABLE stg.bs_sets AS
SELECT
    s.setID                                   AS set_id,
    s.number                                  AS number,
    s.numberVariant                           AS number_variant,
    s.number || '-' || s.numberVariant        AS set_num,      -- joins to rb_sets
    s.name                                    AS name,
    s.year                                    AS year,
    s.theme                                   AS theme,
    s.themeGroup                              AS theme_group,  -- 'Licensed' flags IP sets
    s.subtheme                                AS subtheme,
    s.category                                AS category,
    TRY_CAST(s.pieces AS INTEGER)             AS pieces,
    TRY_CAST(s.minifigs AS INTEGER)           AS minifigs,
    TRY_CAST(s.LEGOCom.UK.retailPrice AS DOUBLE) AS uk_rrp,
    TRY_CAST(s.LEGOCom.DE.retailPrice AS DOUBLE) AS de_rrp,
    TRY_CAST(s.LEGOCom.US.retailPrice AS DOUBLE) AS us_rrp,
    TRY_CAST(s.LEGOCom.UK.dateFirstAvailable AS TIMESTAMP) AS uk_first_avail,
    TRY_CAST(s.LEGOCom.UK.dateLastAvailable AS TIMESTAMP)  AS uk_last_avail,
    TRY_CAST(s.rating AS DOUBLE)              AS rating,
    TRY_CAST(s.reviewCount AS INTEGER)        AS review_count,
    TRY_CAST(s.ageRange.min AS INTEGER)       AS age_min,
    s.packagingType                           AS packaging,
    s.availability                            AS availability
FROM (
    SELECT unnest(sets) AS s
    FROM read_json_auto('data/raw/brickset/sets_*.json', maximum_object_size = 33554432)
);

-- ---------- Monthly prices + aftermarket (academic CC-BY dataset) ----------
CREATE OR REPLACE TABLE stg.price_monthly AS
SELECT
    number, numberVariant AS number_variant, name, year, theme,
    themeGroup AS theme_group, pieces, minifigs,
    ownedBy AS owned_by, wantedBy AS wanted_by, rating,
    US_retailPrice AS us_rrp, UK_retailPrice AS uk_rrp,
    DE_retailPrice AS de_rrp, PL_retailPrice AS pl_rrp,
    UK_dateFirstAvailable AS uk_first_avail,
    UK_dateLastAvailable  AS uk_last_avail,
    "Date"          AS price_month,
    PriceMonthPLN   AS street_price_pln,
    status
FROM read_parquet('data/staged/pricing_monthly.parquet');

-- ---------- Google Trends ----------
CREATE OR REPLACE TABLE stg.trends_headline AS
SELECT
    regexp_extract(filename, 'headline_([A-Z]{2})', 1) AS market,
    "time [UTC]"::DATE AS week,
    lego AS interest
FROM read_csv_auto('data/raw/trends/headline_*.csv', header = true, filename = true)
WHERE isPartial = false;

CREATE OR REPLACE TABLE stg.trends_themes AS
SELECT
    regexp_extract(filename, 'themes_([A-Z]{2})', 1) AS market,
    "time [UTC]"::DATE AS week,
    "lego star wars"    AS star_wars,
    "lego technic"      AS technic,
    "lego harry potter" AS harry_potter,
    "lego botanicals"   AS botanicals,
    "lego f1"           AS f1
FROM read_csv_auto('data/raw/trends/themes_*.csv', header = true, filename = true)
WHERE isPartial = false;

CREATE OR REPLACE TABLE stg.trends_regions AS
SELECT
    regexp_extract(filename, 'regions_([A-Z]{2})', 1) AS market,
    geoName AS region, geoCode AS region_code, lego AS interest
FROM read_csv_auto('data/raw/trends/regions_*.csv', header = true, filename = true);

-- ---------- Wikipedia pageviews ----------
CREATE OR REPLACE TABLE stg.wiki_pageviews AS
SELECT
    regexp_extract(filename, 'pageviews_([a-z]{2})', 1) AS lang,
    article,
    strptime(month::VARCHAR, '%Y%m') AS month,
    views
FROM read_csv_auto('data/raw/wikipedia/pageviews_*.csv', header = true, filename = true);

-- ---------- Macro: deflators & FX ----------
CREATE OR REPLACE TABLE stg.uk_cpi AS
SELECT
    strptime(column0, '%Y %b') AS month,
    column1::DOUBLE AS cpi_index          -- 2015 = 100
FROM read_csv('data/raw/macro/uk_cpi.csv', header = false, all_varchar = true, skip = 1)
WHERE regexp_matches(column0, '^\d{4} [A-Z]{3}$');

CREATE OR REPLACE TABLE stg.de_hicp AS
SELECT strptime(TIME_PERIOD, '%Y-%m') AS month, OBS_VALUE::DOUBLE AS hicp_index
FROM read_csv_auto('data/raw/macro/de_hicp.csv', header = true);

CREATE OR REPLACE TABLE stg.fx_monthly AS
SELECT
    regexp_extract(filename, 'fx_([a-z]{3})_eur', 1) AS currency,
    strptime(TIME_PERIOD, '%Y-%m') AS month,
    OBS_VALUE::DOUBLE AS per_eur
FROM read_csv_auto('data/raw/macro/fx_*.csv', header = true, filename = true);

-- ---------- Event annotations ----------
CREATE OR REPLACE TABLE stg.events AS
SELECT strptime(date, '%Y-%m') AS month, event, category, themes_affected, note
FROM read_csv_auto('data/reference/events.csv', header = true);
