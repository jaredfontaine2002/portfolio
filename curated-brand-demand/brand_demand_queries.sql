-- ============================================================================
-- Brand Demand Queries — portfolio recreation (SYNTHETIC DATA)
-- ============================================================================
-- GitHub-ready SQL evidencing the SQL / BigQuery half of a paid data
-- analytics consulting engagement from May 2023, in which product
-- request/demand data was cleaned in SQL and BigQuery and brand-level
-- dashboards were built in Looker showing product requests by SKU/model
-- for three snowboard brands (Jones, Bataleon, Nidecker), to show product
-- demand to prospective brand partners.
--
-- This file contains QUERIES ONLY. It makes no claim about the results of
-- the original engagement, and it must never be run against, or described
-- as, real company data. Q0 reads the synthetic RAW demo table in this
-- package (`product_requests_raw_demo`), whose structure mirrors the raw
-- request exports the original pipeline received — mess included:
--
--     line_id       STRING    export line id; a re-exported duplicate line
--                             arrives twice under the SAME line_id
--     request_date  DATE      day the product request was made
--     brand         STRING    raw, e.g. 'jones', 'JONES ', 'Jones'
--     model         STRING    raw, e.g. 'Mountain twin', 'MTN TWIN',
--                             'EvilTwin', 'Escape'
--     sku           STRING    raw export code, size segment in whatever
--                             format the export used ('jon-mou-twi-158wide')
--     size          STRING    raw free text: '158', '158W', '158 Wide',
--                             '158.0', ' 158 '
--     category      STRING    raw casing, e.g. 'snowboards'
--     source        STRING    raw, e.g. 'website', 'EXPERT CHAT', and on
--                             some lines '' or 'NULL' (channel not recorded)
--     requests      INT64     number of product requests (the demand signal)
--
-- Q0 turns that into the clean view every other query reads:
--
--     request_date  DATE      as exported
--     brand         STRING    'Jones' / 'Bataleon' / 'Nidecker'
--     model         STRING    canonical model, e.g. 'Mountain Twin'
--     sku           STRING    rebuilt brand-model-size code,
--                             e.g. 'JON-MOU-TWI-158W'
--     size_cm       INT64     board size in cm, parsed out of the raw text
--     category      STRING    'Snowboards'
--     source        STRING    'Website' / 'Expert chat' / 'Phone', or
--                             'Unknown' where the export recorded no channel
--     requests      INT64     product requests at the clean grain
--
-- IMPORTANT SEMANTICS: `requests` counts product REQUESTS — customers
-- asking for a product. Requests are NOT units sold, NOT orders, and NOT
-- revenue. No query in this file may be relabelled as a sales query.
--
-- Dialect: Google BigQuery (GoogleSQL). Run order: Q0 first (cleaning),
-- then Q1-Q7 in any order; each is self-contained against the clean view.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Q0. Cleaning layer — raw export -> clean view
-- ----------------------------------------------------------------------------
-- The unglamorous half of the original work. Raw request exports arrive
-- with every mess below, and this view fixes each one explicitly, so it is
-- the single cleaned source every dashboard number is computed from and a
-- figure can always be traced back to the same definition of a "request":
--
--   MESS 1  duplicate re-export lines — the same export line delivered
--           twice under the same line_id.
--   MESS 2  inconsistent brand casing and stray whitespace
--           ('jones', 'JONES ', ' Jones').
--   MESS 3  misspelled / variant model names — case variants
--           ('Mountain twin'), run-together names ('EvilTwin',
--           'MountainTwin') and abbreviations ('MTN TWIN').
--   MESS 4  size-format variants in free text — '158W' vs '158 Wide' vs
--           '158.0' vs ' 158 ' for the same board size.
--   MESS 5  SKUs that embed those same inconsistent size formats (and
--           arrive in mixed case), so a raw SKU cannot be trusted as a key.
--   MESS 6  null / blank source values — the export writes '', 'NULL' or
--           nothing at all when the channel was not recorded.
--   MESS 7  fragmented lines — one request batch split across two export
--           lines at the same date x SKU x source grain.
CREATE OR REPLACE VIEW `portfolio_demo.brand_demand_clean` AS
WITH
-- MESS 3 (mapping): canonical model lookup. raw_key strips a raw model
-- name to uppercase alphanumerics, which collapses the case and spacing
-- variants; the abbreviation 'MTNTWIN' is mapped explicitly.
model_map AS (
  SELECT 'MOUNTAINTWIN' AS raw_key, 'Mountain Twin' AS model, 'MOU-TWI' AS model_code UNION ALL
  SELECT 'MTNTWIN',      'Mountain Twin', 'MOU-TWI' UNION ALL
  SELECT 'FRONTIER',     'Frontier',      'FRO' UNION ALL
  SELECT 'STRATOS',      'Stratos',       'STR' UNION ALL
  SELECT 'FLAGSHIP',     'Flagship',      'FLA' UNION ALL
  SELECT 'HOVERCRAFT',   'Hovercraft',    'HOV' UNION ALL
  SELECT 'TWINSISTER',   'Twin Sister',   'TWI-SIS' UNION ALL
  SELECT 'DREAMWEAVER',  'Dream Weaver',  'DRE-WEA' UNION ALL
  SELECT 'PRODIGY',      'Prodigy',       'PRO' UNION ALL
  SELECT 'EVILTWIN',     'Evil Twin',     'EVI-TWI' UNION ALL
  SELECT 'WHATEVER',     'Whatever',      'WHA' UNION ALL
  SELECT 'GOLIATH',      'Goliath',       'GOL' UNION ALL
  SELECT 'DISASTER',     'Disaster',      'DIS' UNION ALL
  SELECT 'CAMELTWO',     'Camel Two',     'CAM-TWO' UNION ALL
  SELECT 'SPIRIT',       'Spirit',        'SPI' UNION ALL
  SELECT 'SURFER',       'Surfer',        'SUR' UNION ALL
  SELECT 'ESCAPE',       'Escape',        'ESC' UNION ALL
  SELECT 'SENSOR',       'Sensor',        'SEN' UNION ALL
  SELECT 'PLAY',         'Play',          'PLA' UNION ALL
  SELECT 'THRUSTER',     'Thruster',      'THR' UNION ALL
  SELECT 'VENUS',        'Venus',         'VEN' UNION ALL
  SELECT 'ALPHA',        'Alpha',         'ALP'
),
deduped AS (
  -- MESS 1: deduplication — keep exactly one copy of each export line.
  SELECT *
  FROM `portfolio_demo.product_requests_raw_demo`
  QUALIFY ROW_NUMBER() OVER (PARTITION BY line_id) = 1
),
normalised AS (
  SELECT
    d.request_date,
    -- MESS 2: brand casing / whitespace -> canonical brand.
    CASE UPPER(TRIM(d.brand))
      WHEN 'JONES'    THEN 'Jones'
      WHEN 'BATALEON' THEN 'Bataleon'
      WHEN 'NIDECKER' THEN 'Nidecker'
    END AS brand,
    CASE UPPER(TRIM(d.brand))
      WHEN 'JONES'    THEN 'JON'
      WHEN 'BATALEON' THEN 'BAT'
      WHEN 'NIDECKER' THEN 'NID'
    END AS brand_code,
    -- MESS 3: model-name mapping to the canonical model.
    m.model,
    m.model_code,
    -- MESS 4: size standardisation — numeric size and wide flag parsed
    -- out of the raw free-text size ('158 Wide' and '158W' are the
    -- same board; '158.0' and ' 158 ' are the same number).
    CAST(REGEXP_EXTRACT(d.size, r'(\d+)') AS INT64) AS size_cm,
    (UPPER(d.size) LIKE '%WIDE%'
     OR REGEXP_CONTAINS(d.size, r'(?i)\d\s*W\b')) AS is_wide,
    INITCAP(TRIM(d.category)) AS category,
    -- MESS 6: null-channel handling — casing normalised, and a blank /
    -- 'NULL' / missing channel becomes 'Unknown'. The request still
    -- counts; only its channel was never recorded.
    CASE UPPER(TRIM(COALESCE(d.source, '')))
      WHEN 'WEBSITE'    THEN 'Website'
      WHEN 'EXPERT CHAT' THEN 'Expert chat'
      WHEN 'PHONE'      THEN 'Phone'
      ELSE 'Unknown'
    END AS source,
    d.requests
  FROM deduped AS d
  JOIN model_map AS m
    ON REGEXP_REPLACE(UPPER(TRIM(d.model)), r'[^A-Z0-9]', '') = m.raw_key
),
with_sku AS (
  SELECT
    *,
    -- MESS 5: SKU rebuilt from the canonical brand / model / size parts
    -- instead of trusting the raw export SKU as a key.
    CONCAT(brand_code, '-', model_code, '-',
           CAST(size_cm AS STRING), IF(is_wide, 'W', '')) AS sku
  FROM normalised
)
-- MESS 7: fragmented lines summed back to one row per
-- date x SKU x source — the clean grain.
SELECT
  request_date, brand, model, sku, size_cm, category, source,
  SUM(requests) AS requests
FROM with_sku
WHERE brand IN ('Jones', 'Bataleon', 'Nidecker')
  AND category = 'Snowboards'
  AND request_date BETWEEN DATE '2022-11-01' AND DATE '2023-04-30'
GROUP BY request_date, brand, model, sku, size_cm, category, source
HAVING requests > 0;


-- ----------------------------------------------------------------------------
-- Q1. Brand demand overview — requests by brand and month, with share
-- ----------------------------------------------------------------------------
-- Feeds View 1 (Brand Demand Overview): the season trend lines and the
-- request-share figures. Shares are recomputed from counts with a window
-- function at whatever grain is on screen — never an average of monthly
-- percentages.
SELECT
  brand,
  DATE_TRUNC(request_date, MONTH)                                AS season_month,
  SUM(requests)                                                  AS brand_month_requests,
  SUM(SUM(requests)) OVER (PARTITION BY brand)                   AS brand_season_requests,
  SUM(SUM(requests)) OVER ()                                     AS season_requests,
  ROUND(100 * SUM(requests)
        / SUM(SUM(requests)) OVER (), 1)                         AS share_of_season_pct,
  ROUND(100 * SUM(requests)
        / SUM(SUM(requests)) OVER (PARTITION BY brand), 1)       AS share_of_brand_pct
FROM `portfolio_demo.brand_demand_clean`
GROUP BY brand, season_month
ORDER BY brand, season_month;


-- ----------------------------------------------------------------------------
-- Q2. Season KPI rollup — one row per brand
-- ----------------------------------------------------------------------------
-- Feeds the View 1 KPI band: total requests, request share, model and SKU
-- breadth, and peak month per brand.
WITH brand_totals AS (
  SELECT
    brand,
    SUM(requests)          AS total_requests,
    COUNT(DISTINCT model)  AS models,
    COUNT(DISTINCT sku)    AS skus
  FROM `portfolio_demo.brand_demand_clean`
  GROUP BY brand
),
monthly AS (
  SELECT
    brand,
    DATE_TRUNC(request_date, MONTH) AS season_month,
    SUM(requests)                   AS month_requests
  FROM `portfolio_demo.brand_demand_clean`
  GROUP BY brand, season_month
),
peak AS (
  SELECT brand, season_month AS peak_month, month_requests AS peak_month_requests
  FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY brand
                                 ORDER BY month_requests DESC) AS rn
    FROM monthly
  )
  WHERE rn = 1
)
SELECT
  t.brand,
  t.total_requests,
  ROUND(100 * t.total_requests / SUM(t.total_requests) OVER (), 1)
    AS request_share_pct,
  t.models,
  t.skus,
  p.peak_month,
  p.peak_month_requests
FROM brand_totals AS t
JOIN peak AS p USING (brand)
ORDER BY t.total_requests DESC;


-- ----------------------------------------------------------------------------
-- Q3. Model ranking within brand — RANK() window
-- ----------------------------------------------------------------------------
-- Feeds View 2 (Model / SKU Deep Dive): models ranked inside their own
-- brand, because a partner conversation is always "within your line,
-- what are customers asking for?" — not a cross-brand league table.
SELECT
  brand,
  model,
  SUM(requests)                                                AS model_requests,
  COUNT(DISTINCT sku)                                          AS sku_count,
  ROUND(100 * SUM(requests)
        / SUM(SUM(requests)) OVER (PARTITION BY brand), 1)     AS share_of_brand_pct,
  RANK() OVER (PARTITION BY brand ORDER BY SUM(requests) DESC) AS rank_in_brand
FROM `portfolio_demo.brand_demand_clean`
GROUP BY brand, model
ORDER BY brand, rank_in_brand;


-- ----------------------------------------------------------------------------
-- Q4. Request concentration (Pareto) — how few SKUs carry the demand?
-- ----------------------------------------------------------------------------
-- Feeds the View 2 Pareto chart: SKUs sorted by requests descending with a
-- running cumulative share of season requests (RUNNING window via SUM OVER
-- with an explicit frame). Read with the 80% reference line on the chart:
-- the SKU count where the curve crosses 80% is the concentration headline.
WITH sku_totals AS (
  SELECT
    brand, model, sku,
    SUM(requests) AS sku_requests
  FROM `portfolio_demo.brand_demand_clean`
  GROUP BY brand, model, sku
)
SELECT
  brand,
  model,
  sku,
  sku_requests,
  ROW_NUMBER() OVER (ORDER BY sku_requests DESC)               AS sku_rank,
  SUM(sku_requests) OVER (ORDER BY sku_requests DESC
                          ROWS BETWEEN UNBOUNDED PRECEDING
                                   AND CURRENT ROW)            AS cumulative_requests,
  ROUND(100 * SUM(sku_requests) OVER (ORDER BY sku_requests DESC
                                      ROWS BETWEEN UNBOUNDED PRECEDING
                                               AND CURRENT ROW)
        / SUM(sku_requests) OVER (), 1)                        AS cumulative_share_pct
FROM sku_totals
ORDER BY sku_rank;


-- ----------------------------------------------------------------------------
-- Q5. Top-model concentration per brand
-- ----------------------------------------------------------------------------
-- Feeds the "top-model concentration" KPI: the share of each brand's
-- requests carried by its single biggest model, and by its top three.
-- A partner whose demand sits in one model has a different conversation
-- from a partner whose demand is spread across the line.
WITH model_totals AS (
  SELECT
    brand, model,
    SUM(requests) AS model_requests,
    RANK() OVER (PARTITION BY brand ORDER BY SUM(requests) DESC) AS rnk
  FROM `portfolio_demo.brand_demand_clean`
  GROUP BY brand, model
)
SELECT
  brand,
  SUM(model_requests)                                            AS brand_requests,
  ROUND(100 * MAX(IF(rnk = 1, model_requests, 0))
        / SUM(model_requests), 1)                                AS top1_share_pct,
  ROUND(100 * SUM(IF(rnk <= 3, model_requests, 0))
        / SUM(model_requests), 1)                                 AS top3_share_pct
FROM model_totals
GROUP BY brand
ORDER BY brand_requests DESC;


-- ----------------------------------------------------------------------------
-- Q6. Partner pitch extract — the one-pager table for ONE brand
-- ----------------------------------------------------------------------------
-- Feeds View 3 (Partner Pitch): for a single prospective brand partner,
-- their models ranked by requests, each model's share of the brand, and
-- its monthly trend pivoted into columns (one row per model). Change the
-- parameter to re-cut the same extract for another brand — the partner
-- only ever sees their own line, never a competitor's numbers.
DECLARE partner_brand STRING DEFAULT 'Jones';

WITH model_month AS (
  SELECT
    model,
    DATE_TRUNC(request_date, MONTH) AS season_month,
    SUM(requests)                   AS requests
  FROM `portfolio_demo.brand_demand_clean`
  WHERE brand = partner_brand
  GROUP BY model, season_month
),
model_totals AS (
  SELECT
    model,
    SUM(requests) AS model_requests,
    RANK() OVER (ORDER BY SUM(requests) DESC) AS rank_in_brand
  FROM model_month
  GROUP BY model
)
SELECT
  t.rank_in_brand,
  t.model,
  t.model_requests,
  ROUND(100 * t.model_requests / SUM(t.model_requests) OVER (), 1)
    AS share_of_brand_pct,
  SUM(IF(m.season_month = DATE '2022-11-01', m.requests, 0)) AS nov_2022,
  SUM(IF(m.season_month = DATE '2022-12-01', m.requests, 0)) AS dec_2022,
  SUM(IF(m.season_month = DATE '2023-01-01', m.requests, 0)) AS jan_2023,
  SUM(IF(m.season_month = DATE '2023-02-01', m.requests, 0)) AS feb_2023,
  SUM(IF(m.season_month = DATE '2023-03-01', m.requests, 0)) AS mar_2023,
  SUM(IF(m.season_month = DATE '2023-04-01', m.requests, 0)) AS apr_2023
FROM model_totals AS t
JOIN model_month  AS m USING (model)
GROUP BY t.rank_in_brand, t.model, t.model_requests
ORDER BY t.rank_in_brand;


-- ----------------------------------------------------------------------------
-- Q7. Request source mix — where demand signals arrive from
-- ----------------------------------------------------------------------------
-- Supporting cut for View 1: requests by source (Website / Expert chat /
-- Phone / Unknown) per brand. 'Unknown' is the residue the cleaning layer
-- (Q0) assigns where the raw export recorded no channel — it is reported,
-- never silently dropped. A demand signal that arrives through expert
-- chat is a customer actively asking an expert for the product — the
-- strongest form of the request signal this dataset carries.
SELECT
  brand,
  source,
  SUM(requests)                                                  AS source_requests,
  ROUND(100 * SUM(requests)
        / SUM(SUM(requests)) OVER (PARTITION BY brand), 1)     AS share_of_brand_pct
FROM `portfolio_demo.brand_demand_clean`
GROUP BY brand, source
ORDER BY brand, source_requests DESC;
