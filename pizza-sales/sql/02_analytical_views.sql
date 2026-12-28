-- ============================================================================
-- Pizza Sales 2015 — Analytical Views / Transformations
-- Builds every metric the Tableau workbook shows, in SQL, so the dashboard
-- is a thin presentation layer over tested logic.
-- Grain note: ORDERS and QUANTITY are different measures. An order can hold
-- several pizzas; "orders per pizza type" counts order LINES an item appears
-- on, while revenue uses SUM(quantity * price). Mixing COUNT(order_id) with
-- SUM(quantity) is how the scatter plot and the table disagree — every view
-- below names its measure explicitly to prevent exactly that.
-- ============================================================================

-- Daypart definition (single source of truth — the dashboard's Dayparts
-- chart uses these exact boundaries):
--   Early Lunch 09:00–10:59 | Lunch 11:00–13:59 | Afternoon 14:00–16:59
--   Dinner 17:00–20:59      | Late Night 21:00–22:59
CREATE OR REPLACE VIEW v_order_lines AS
SELECT
  o.order_id,
  o.order_date,
  o.order_time,
  EXTRACT(HOUR FROM o.order_time) AS order_hour,
  CASE
    WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 9  AND 10 THEN 'Early Lunch'
    WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 11 AND 13 THEN 'Lunch'
    WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 14 AND 16 THEN 'Afternoon'
    WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 17 AND 20 THEN 'Dinner'
    WHEN EXTRACT(HOUR FROM o.order_time) BETWEEN 21 AND 22 THEN 'Late Night'
    ELSE 'Other'
  END AS daypart,
  d.pizza_id,
  p.pizza_type_id,
  t.name     AS pizza_name,
  t.category AS category,
  p.size,
  p.price,
  d.quantity,
  d.quantity * p.price AS line_revenue
FROM orders o
JOIN order_details d USING (order_id)
JOIN pizzas p        USING (pizza_id)
JOIN pizza_types t   USING (pizza_type_id);

-- KPI band: total revenue, orders, average order value, pizzas per order
CREATE OR REPLACE VIEW v_kpis AS
SELECT
  SUM(line_revenue)                          AS total_revenue,
  COUNT(DISTINCT order_id)                   AS total_orders,
  SUM(line_revenue) / COUNT(DISTINCT order_id) AS avg_order_value,
  SUM(quantity) * 1.0 / COUNT(DISTINCT order_id) AS avg_pizzas_per_order
FROM v_order_lines;

-- Menu engineering (Kasavana & Smith): popularity = order lines the pizza
-- appears on; "margin" axis uses MEDIAN unit price across sizes as the
-- documented proxy for margin (the dataset has no COGS).
-- Quadrants (medians split both axes):
--   Stars      high popularity, high price   Plowhorses high pop., low price
--   Puzzles    low popularity,  high price   Dogs       low pop.,  low price
CREATE OR REPLACE VIEW v_menu_engineering AS
WITH per_pizza AS (
  SELECT
    pizza_name,
    category,
    COUNT(*)              AS order_lines,          -- popularity measure
    SUM(quantity)         AS pizzas_sold,
    AVG(price)            AS mean_price,
    SUM(line_revenue)     AS revenue
  FROM v_order_lines
  GROUP BY pizza_name, category
),
priced AS (
  SELECT *,
    -- median price per pizza across its sizes (S/M/L/XL/XXL)
    (SELECT APPROX_QUANTILES(price, 2)[OFFSET(1)]  -- BigQuery median
     FROM pizzas p JOIN pizza_types t USING (pizza_type_id)
     WHERE t.name = per_pizza.pizza_name) AS median_price
  FROM per_pizza
),
medians AS (
  SELECT
    APPROX_QUANTILES(median_price, 2)[OFFSET(1)] AS price_median,
    APPROX_QUANTILES(order_lines, 2)[OFFSET(1)]  AS popularity_median
  FROM priced
)
SELECT
  p.*,
  CASE
    WHEN p.order_lines >= m.popularity_median AND p.median_price >= m.price_median THEN 'Star'
    WHEN p.order_lines >= m.popularity_median AND p.median_price <  m.price_median THEN 'Plowhorse'
    WHEN p.order_lines <  m.popularity_median AND p.median_price >= m.price_median THEN 'Puzzle'
    ELSE 'Dog'
  END AS quadrant
FROM priced p CROSS JOIN medians m;

-- Weekly orders with the 4-week moving average the Demand Planning view draws
CREATE OR REPLACE VIEW v_weekly_orders AS
WITH weekly AS (
  SELECT
    DATE_TRUNC(order_date, ISOWEEK) AS week_start,
    COUNT(*)                        AS orders
  FROM orders
  GROUP BY week_start
)
SELECT
  week_start,
  orders,
  AVG(orders) OVER (
    ORDER BY week_start
    ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
  ) AS orders_4wk_moving_avg,
  AVG(orders) OVER () AS annual_weekly_avg   -- ~411 orders/week in 2015
FROM weekly;
