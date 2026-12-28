# Albania Tourism — the Cycling Case: Data Pack + SQL Companion

**Live dashboard (Tableau Public):** https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/3TheCyclingCase
*"Albania Tourism: Growth, Seasons, Source Markets — and the Case for Cycling"*

## The decision memo (1 page)

**Business question:** Is Albania the right place — and is this the right moment — for a cycling tour business (Vlora Cycling Camp, on the Albanian Riviera)?

**Verdict (as printed on the dashboard):** Go, carefully — the shoulder season is now big enough to fill a tour calendar, provided the business sells to Germany, the UK, France and Poland first.

**The evidence, in five numbers:**
- Foreign-citizen border entries: 4,131,242 (2015) → 12,466,038 (2025), +94.6% vs 2019, CAGR 11.7%/yr (INSTAT).
- Bank of Albania travel receipts: €1.35bn (2015) → €5.7235bn (2025); receipts per entry €325 (2019) → €459 (2025) — volume is booming faster than per-visitor value, the gap a higher-value niche sells into.
- Seasonality: August alone is 19.1% of the year's entries; June–September is 54.5% of entries and 67.0% of accommodation nights. September hotel occupancy doubled from 26.9% (2019) to 54.2% (2025) — the shoulder season, prime cycling months, is where growth is heading.
- Markets: the top 5 (Kosovo, Italy, North Macedonia, Greece, Montenegro) supply 68.2% of entries — mostly regional/diaspora traffic. Core fly-in targets (Germany, UK, France, Poland) are 1,384,197 entries (11.1%) and the fastest growers (France +299%, Germany +173%, UK +163% vs 2019).
- Access: Tirana airport throughput ~3.33m (2019) → 11,640,044 (2025); air border entries up 4.6× since 2019.

**What would change the verdict** (printed on the dashboard, not estimated anywhere): cycling-specific search demand; shoulder-season direct flight capacity from DACH/UK/France/Benelux; competitor pricing and occupancy; the operator's own conversion and unit economics. This workbook proves visitors come to Albania; it does not by itself prove they will buy a cycling tour — that sentence ships on the dashboard.

## Data dictionary & lineage

All figures retrieved Dec 20, 2026 from the named sources. Nothing is estimated; gaps are left blank and say so.

| File | Grain | Contents | Source |
|---|---|---|---|
| `data/arrivals_by_year.csv` | year | Foreign-citizen border entries, 2015–2025 | INSTAT "Movements of Citizens" via Prendi & Murrja (2026), cross-checked vs INSTAT Dec 2025 release |
| `data/tourism_revenue_by_year.csv` | year | Travel receipts, €bn, 2015–2025 | Bank of Albania via GlobalTourismStatistics (precise anchors: 2019 €2.0833bn, 2024 €4.9917bn, 2025 €5.7235bn) |
| `data/arrivals_by_country.csv` | country (2025) | Top-10 source markets, entries + share | INSTAT database TU05 via Tripplo / GlobalTourismStatistics, Jan 2026 |
| `data/arrivals_monthly.csv` | month (2025) | Entries for Jan/Jul/Aug only (the only months retrieved exactly) + full 12-month hotel bed-place occupancy % | INSTAT press releases (Jul/Aug 2025); INSTAT accommodation survey |
| `data/tia_passengers_by_year.csv` | year | Tirana airport passengers, 2019/2023/2024/2025 | INSTAT transport statistics; airport's own count for 2025 |

**Why market × month cannot be joined:** INSTAT publishes entries by month and entries by country as separate tables; no sourced market × month cross-tab was retrieved. The dashboard therefore never restates the seasonality curve by market — it carries the tag "All entries — not restated by Market Lens" rather than fabricating the join.

## Assumptions & limitations log

- **Border entries ≠ unique tourists.** INSTAT counts every foreign-citizen crossing (day trips, transit, repeat diaspora visits included). Labelled "foreign citizen border entries" throughout.
- **Nominal €.** Receipts are not inflation-adjusted; lek appreciation and European inflation flatter the series. This caveat is printed on the dashboard's revenue view.
- **Airport passengers count flight legs** — arrivals + departures, all nationalities, including outbound Albanian residents — not unique foreign visitors. Printed next to the airport chart.
- **Italy is a mixed market** (ferry via Durrës/Vlorë as well as air); it is grouped as a marketing audience, not on a claim that all Italian arrivals fly.
- **National occupancy is a proxy** for coastal shoulder-season demand; no prefecture-level monthly series is published. Tirana airport is ~2–2.5 hrs from Vlora.
- **No cycling-tourism statistic exists** for Albania (INSTAT publishes none). The dashboard claims the raw material (EuroVelo 8, Trans Dinarica, the 2025 Giro Grande Partenza) and the demand tide — never an invented market size.

## The SQL

`albania_kpis.sql` reproduces every headline KPI from the CSVs: YoY growth and the 2019 index (`LAG()`), receipts per entry, the three market tiers with window-function shares (`SUM() OVER ()`, `CASE WHEN`), the season banding, and three data-quality checks (share sum, duplicate years, null counts) that run before any figure is trusted.

## Verified run (Dec 28, 2026)

Dialect: standard SQL — executed as shipped against the five CSVs in SQLite (window functions `LAG()` / `SUM() OVER ()` are portable to DuckDB, Postgres and BigQuery). To reproduce: load each CSV in `/data` as a table of the same name and run `albania_kpis.sql` top to bottom.

Expected output, spot-checked against the dashboard:

| Check | Result |
|---|---|
| Q1 — 2025 entries index (2019 = 100) | 194.6 (+94.6% vs 2019); 2025 YoY +6.6% |
| Q2 — receipts per entry, 2025 | €459 (2019: €325; 2024: €427) |
| Q3 — Core Fly-In Targets total | 1,384,197 entries = 11.1% of all entries |
| Q5a — top-10 share sum | 81.8% (≤ 100% ✓) |
| Q5b — duplicate years | none ✓ |
| Q5c — null arrival counts | 0 ✓ |

## The three views

![1 Growth](images/view1-growth.png)
![2 Season & Markets](images/view2-season-markets.png)
![3 The Cycling Case](images/view3-cycling-case.png)

Live, in order: [1 Growth](https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/1Growth) · [2 Season & Markets](https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/2SeasonMarkets) · [3 The Cycling Case](https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/3TheCyclingCase) — View 2's market bars are clickable (highlight action).

## Verified run (Dec 28, 2026)

Dialect: standard SQL — executed as shipped against the five CSVs in SQLite (window functions `LAG()` / `SUM() OVER ()` are portable to DuckDB, Postgres and BigQuery). To reproduce: load each CSV in `/data` as a table of the same name and run `albania_kpis.sql` top to bottom.

Expected output, spot-checked against the dashboard:

| Check | Result |
|---|---|
| Q1 — 2025 entries index (2019 = 100) | 194.6 (+94.6% vs 2019); 2025 YoY +6.6% |
| Q2 — receipts per entry, 2025 | €459 (2019: €325; 2024: €427) |
| Q3 — Core Fly-In Targets total | 1,384,197 entries = 11.1% of all entries |
| Q5a — top-10 share sum | 81.8% (≤ 100% ✓) |
| Q5b — duplicate years | none ✓ |
| Q5c — null arrival counts | 0 ✓ |

## The three views

Live, in order: [1 Growth](https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/1Growth) · [2 Season & Markets](https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/2SeasonMarkets) · [3 The Cycling Case](https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/3TheCyclingCase) — View 2's market bars are clickable (highlight action).
