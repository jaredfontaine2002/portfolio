-- ============================================================================
-- Pizza Sales 2015 — Data Quality & Profiling Checks
-- Dataset: Maven Analytics Pizza Sales (2015), 4 raw tables:
--   orders (order_id, order_date, order_time)
--   order_details (order_details_id, order_id, pizza_id, quantity)
--   pizzas (pizza_id, pizza_type_id, size, price)
--   pizza_types (pizza_type_id, name, category, ingredients)
-- Dialect: standard SQL (written for BigQuery; percentile syntax noted).
-- Purpose: profile the raw data BEFORE any dashboard metric is trusted.
-- ============================================================================

-- 1. Null / completeness check on the join keys and measures
SELECT
  COUNT(*)                                   AS order_detail_rows,
  COUNTIF(order_id IS NULL)                  AS null_order_id,
  COUNTIF(pizza_id IS NULL)                  AS null_pizza_id,
  COUNTIF(quantity IS NULL OR quantity <= 0) AS bad_quantity
FROM order_details;

-- 2. Duplicate order_ids in the orders table (would fan out every join)
SELECT order_id, COUNT(*) AS n
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 3. Orphan check: order_details rows whose order_id has no orders row
SELECT COUNT(*) AS orphan_detail_rows
FROM order_details d
LEFT JOIN orders o USING (order_id)
WHERE o.order_id IS NULL;

-- 4. Date-range coverage: which months are partial?
--    (Explains why January revenue of $37,357 is roughly half an average
--     month: the dataset's first order is 2015-01-01 but January is a
--     partial trading month in this extract — verify with the counts below
--     before annotating any chart.)
SELECT
  EXTRACT(YEAR  FROM order_date) AS yr,
  EXTRACT(MONTH FROM order_date) AS mo,
  COUNT(DISTINCT order_date)     AS trading_days,
  COUNT(*)                       AS orders
FROM orders
GROUP BY yr, mo
ORDER BY yr, mo;

-- 5. Partial calendar weeks at the year edges (Week 1 and Week 53 are
--    truncated by the calendar, NOT demand collapses — this is why the
--    weekly chart annotates them instead of letting a stakeholder panic)
SELECT
  EXTRACT(ISOYEAR FROM order_date)     AS iso_year,
  EXTRACT(ISOWEEK FROM order_date)     AS iso_week,
  COUNT(DISTINCT order_date)           AS trading_days,
  COUNT(*)                             AS orders
FROM orders
GROUP BY iso_year, iso_week
ORDER BY iso_year, iso_week;

-- 6. Price sanity: any pizza priced at or below zero, and the price range
SELECT MIN(price) AS min_price, MAX(price) AS max_price, COUNT(*) AS pizza_rows
FROM pizzas
WHERE price <= 0;
