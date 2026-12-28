# Data Model — Pizza Sales 2015

Four raw tables, joined into one analytical grain.

```
orders (order_id PK, order_date, order_time)
  1 ──< order_details (order_details_id PK, order_id FK, pizza_id FK, quantity)
          >── 1 pizzas (pizza_id PK, pizza_type_id FK, size, price)
                  >── 1 pizza_types (pizza_type_id PK, name, category, ingredients)
```

**Analytical grain:** one row per order line (`v_order_lines`) — an order
(`order_id`) × a pizza (`pizza_id`). 48,620 order lines roll up to 21,350
orders.

**The fan-out trap this model avoids:** `orders` → `order_details` is
one-to-many, so joining through to `pizzas` multiplies nothing as long as
measures are taken at the right grain:

- **Orders** = `COUNT(DISTINCT order_id)` — never `COUNT(*)` on the joined
  table, which counts lines and inflates "orders" for multi-pizza orders.
- **Pizzas sold** = `SUM(quantity)`.
- **Revenue** = `SUM(quantity * price)` at line grain.

The scatter plot vs. table mismatch this project once shipped (3,114 vs
2,633 for the same pizza) came from plotting `SUM(quantity)` against a table
counting order lines. Both are legitimate measures; they are not
interchangeable, and every view in `02_analytical_views.sql` names which one
it uses.

**Known dataset limits:** no COGS (unit price is the documented margin
proxy), a single store, a single year (2015), and partial calendar weeks at
both year edges plus a partial January — all flagged in
`01_data_quality_checks.sql` rather than discovered by a stakeholder.
