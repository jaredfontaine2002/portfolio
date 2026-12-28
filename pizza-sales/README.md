# Pizza Sales 2015 — Tableau Dashboard + SQL Case Study

**Live dashboard:** https://public.tableau.com/app/profile/jared.fontaine/viz/Pizza_sales_2/Home
*"When Does a Pizza Restaurant Actually Make Its Money? — Demand, Dayparts & Menu Engineering"*
Dataset: Maven Analytics 2015 Pizza Sales — 21,350 orders, 49,574 pizzas, $817,860 revenue, one store, one year.

## The three views

![Home — KPIs, order size, dayparts](images/home.png)
![Menu Engineering — Kasavana & Smith quadrants, Food Cost % slider](images/menu-engineering.png)
![Demand Planning — hour × weekday heatmap with totals](images/demand-planning.png)

## The business problem

A single-store pizza restaurant makes its money in narrow windows — which hours, which days, and which menu items actually carry the year? This project answers three questions a GM can act on: **when** demand lands (dayparts and the hour × weekday heatmap), **what** carries the menu (a Kasavana & Smith menu-engineering classification of all 32 pizzas), and **how big** the typical order is (the 1–2 pizza core is 66.8% of all orders).

## Assumptions, stated out loud

- **Unit price is the margin proxy.** The dataset has no COGS, so the menu-engineering "margin" axis is median unit price across sizes. That limitation is printed on the dashboard itself, not buried here.
- **Dayparts** are defined once and used everywhere: Lunch 11am–1pm, Dinner 5–8pm (peaks 12–1pm and 6–7pm), per the workbook's own definitions.
- **Orders ≠ pizzas.** Popularity counts order lines; revenue is `SUM(quantity × price)`. The SQL in this repo names its measure in every view — the classic way dashboards contradict themselves is mixing the two.

## What the dashboard shows

- **Home:** KPI band ($817,860 revenue · 21,350 orders · $38.31 AOV · 2.32 pizzas/order), order-size distribution (1: 8,111 · 2: 6,152 · 3: 3,207 · 4: 3,122 · 5+: 758), dayparts (Dinner is 47.3% of revenue), revenue mix (Classic 26.9%, Supreme 25.5%, Chicken 24.0%, Veggie 23.7%).
- **Menu Engineering:** 32 pizzas classified — Stars 6, Plowhorses 7, Puzzles 10, Dogs 9 — split at the medians (1,485 pizzas sold, $17 average unit price). Top revenue: The Thai Chicken, $43,434.
- **Demand Planning:** hour × weekday heatmap (busiest cell: Thursday 1pm, 438 orders) and weekly orders with a 4-week moving average (annual weekly average 402.8; first and last calendar weeks are partial and are labelled as such, not mistaken for demand collapses).

## Recommendations (quantified from the workbook's own numbers)

1. **Staff the two peaks, not the day.** Thu–Fri 12–1pm and the dinner window carry the week; the heatmap's busiest cell (Thu 1pm, 438 orders) is the scheduling anchor.
2. **Convert single-pizza orders.** 8,111 orders (38%) are one pizza. Moving just 10% of them to two pizzas adds ~811 pizzas ≈ **+$13.8K/year** at the $17 average unit price — a lunch/dinner combo offer is the cheapest revenue in the building.
3. **Work the quadrants:** protect the 6 Stars, reprice or bundle the 7 Plowhorses (popular but cheap), promote the 10 Puzzles (the margin is there, the orders aren't), cut or re-engineer the 9 Dogs.

## What's in this folder

| Path | What it is |
|---|---|
| `sql/01_data_quality_checks.sql` | Profiling before any metric is trusted: nulls, duplicate order_ids, orphan lines, partial months/weeks, price sanity |
| `sql/02_analytical_views.sql` | Every dashboard metric rebuilt in SQL — daypart CASE definitions, the Kasavana & Smith classification with median splits, weekly orders with the 4-week moving-average window function |
| `docs/schema.md` | The 4-table model, the analytical grain, and the fan-out trap the joins avoid |

*Practice dataset (Maven Analytics) — a portfolio piece demonstrating method: profiling first, measures named explicitly, assumptions printed on the dashboard.*
