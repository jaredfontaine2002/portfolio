-- ============================================================================
-- Albania Tourism — SQL Analytical Companion
-- Reproduces, in plain SQL, the exact KPIs shown in the Tableau workbook
-- "Albania Tourism: Growth, Seasons, Source Markets — and the Case for
-- Cycling" (Tableau Public, Jared Fontaine).
-- Input tables are the CSVs in /data, loaded as-is:
--   arrivals_by_year(year, foreign_citizen_entries_instat, source_note)
--   tourism_revenue_by_year(year, travel_receipts_eur_billion, precision_note)
--   arrivals_by_country(rank, country, foreign_citizen_entries_2025,
--                       share_of_total_pct)
--   arrivals_monthly(month_2025, foreign_citizen_entries_2025,
--                    hotel_bed_place_occupancy_pct_2025, notes)
--   tia_passengers_by_year(year, tia_passengers, source_note)
-- Dialect: standard SQL (DuckDB / Postgres / BigQuery compatible).
-- ============================================================================

-- Q1. Year-on-year growth and the 2019 index (2019 = 100)
--     LAG() gives the prior year; the index divides by the 2019 value.
SELECT
  year,
  foreign_citizen_entries_instat AS entries,
  LAG(foreign_citizen_entries_instat) OVER (ORDER BY year) AS prior_year,
  ROUND(100.0 * (foreign_citizen_entries_instat
        - LAG(foreign_citizen_entries_instat) OVER (ORDER BY year))
        / LAG(foreign_citizen_entries_instat) OVER (ORDER BY year), 1)
        AS yoy_growth_pct,
  ROUND(100.0 * foreign_citizen_entries_instat
        / (SELECT foreign_citizen_entries_instat FROM arrivals_by_year
           WHERE year = 2019), 1) AS index_2019
FROM arrivals_by_year
ORDER BY year;
-- The workbook's headline: 2025 index = 194.6 (2019 = 100), +94.6% vs
-- 2019, CAGR 11.7%/yr; +201.8% vs 2015.

-- Q2. Revenue per border entry (indicative ratio of two different measures —
--     receipts include diaspora spending; the workbook labels it as such)
SELECT
  a.year,
  r.travel_receipts_eur_billion * 1e9 AS receipts_eur,
  a.foreign_citizen_entries_instat    AS entries,
  ROUND(r.travel_receipts_eur_billion * 1e9
        / a.foreign_citizen_entries_instat) AS receipts_per_entry_eur
FROM arrivals_by_year a
JOIN tourism_revenue_by_year r USING (year)
ORDER BY a.year;
-- 2019: EUR 325 | 2024: EUR 427 | 2025: EUR 459

-- Q3. Market tiers and shares (the workbook's Market Lens, as data)
--     CASE WHEN assigns each top-10 market its tier; SUM() OVER () gives
--     the all-entries denominator for the share.
SELECT
  country,
  foreign_citizen_entries_2025 AS entries_2025,
  CASE
    WHEN country IN ('Germany','United Kingdom','France','Poland')
      THEN 'Core Fly-In Targets'
    WHEN country IN ('Italy','Turkey')
      THEN 'Mixed / Secondary'
    ELSE 'Regional Neighbours'
  END AS market_tier,
  ROUND(100.0 * foreign_citizen_entries_2025
        / SUM(foreign_citizen_entries_2025) OVER (), 1) AS share_of_top10_pct,
  ROUND(100.0 * foreign_citizen_entries_2025 / 12466038, 1)
        AS share_of_all_entries_pct
FROM arrivals_by_country
ORDER BY foreign_citizen_entries_2025 DESC;
-- Core Fly-In Targets total 1,384,197 = 11.1% of all entries;
-- Mixed / Secondary 1,600,484 = 12.8%; Regional Neighbours 7,211,707 = 57.9%.
-- Italy is grouped as a marketing audience, not on a claim that all
-- Italian arrivals fly (ferry traffic via Durres and Vlore is material).

-- Q4. Season banding on the only complete monthly series that exists
--     (hotel bed-place occupancy 2025 — INSTAT does not publish a complete
--     market x month or entries x month table; the workbook says so)
SELECT
  month_2025,
  hotel_bed_place_occupancy_pct_2025 AS occupancy_pct,
  CASE
    WHEN month_2025 IN ('April','May','September','October')
      THEN 'Cycling window (shoulder)'
    WHEN month_2025 IN ('July','August')
      THEN 'Beach peak'
    WHEN month_2025 = 'June'
      THEN 'Peak shoulder'
    ELSE 'Off-season'
  END AS season_band
FROM arrivals_monthly
ORDER BY CASE month_2025
  WHEN 'January' THEN 1 WHEN 'February' THEN 2 WHEN 'March' THEN 3
  WHEN 'April' THEN 4 WHEN 'May' THEN 5 WHEN 'June' THEN 6
  WHEN 'July' THEN 7 WHEN 'August' THEN 8 WHEN 'September' THEN 9
  WHEN 'October' THEN 10 WHEN 'November' THEN 11 ELSE 12 END;

-- Q5. Data-quality checks (run before trusting any of the above)
-- (a) Top-10 shares must not exceed 100%
SELECT SUM(share_of_total_pct) AS top10_share_pct FROM arrivals_by_country;
-- expect 81.8 (top 10 of all entries; the rest of the world is the balance)
-- (b) No duplicate years
SELECT year, COUNT(*) FROM arrivals_by_year GROUP BY year HAVING COUNT(*) > 1;
-- expect: no rows
-- (c) No null arrival counts in the annual series
SELECT COUNT(*) FROM arrivals_by_year WHERE foreign_citizen_entries_instat IS NULL;
-- expect: 0 (monthly entries are legitimately partial — only Jan/Jul/Aug
-- 2025 were retrieved from INSTAT releases; they are left blank, not filled)
