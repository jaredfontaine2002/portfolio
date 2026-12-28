# Curated Brand-Demand Analytics — BigQuery SQL + Tableau Recreation

Architectural recreation of a B2B brand-demand reporting suite originally delivered in BigQuery and Looker during a 2023 e-commerce client engagement. Rebuilt in Tableau on simulated multi-channel inquiry data to showcase the SQL transformation pipeline, SKU-level Pareto modeling, and brand-isolated partner views without exposing confidential client figures.

**Live dashboard (Tableau Public):** https://public.tableau.com/app/profile/jared.fontaine/viz/WhichSnowboardBrandsandModelsAreCustomersActuallyAskingFor/ExecutiveSummary

## Architecture

Raw product-request exports land in BigQuery exactly as the source system emits them — variant model spellings, inconsistent brand casing, free-text sizes, duplicate re-export lines, and requests with no recorded channel. A single cleaning view (`brand_demand_queries.sql`, Q0) normalises that mess into an analysis-ready table: deduplication on the export line id, canonical brand and model mapping, standardised size formats, rebuilt SKUs, and null channels kept and labelled "Unknown" rather than dropped. Seven aggregation queries (Q1–Q7) sit on top of the cleaned view and feed every dashboard number — brand and model demand, monthly seasonality with month-over-month change, channel mix, and the top-8 Pareto concentration — so the Tableau workbook is a thin presentation layer over tested SQL, and any figure on screen can be traced back to one query.

## What's here

| File | What it is |
|---|---|
| `brand_demand_queries.sql` | BigQuery (GoogleSQL) queries only: Q0, the full raw→clean cleaning view with a comment naming each mess type it fixes; Q1–Q7, the aggregations behind the dashboard (CTEs, `RANK()` / `ROW_NUMBER()` / running-total window functions, a partner-pitch extract). No results are claimed. |

## The original work (verified facts — nothing beyond these is claimed)

- In May 2023, Jared Fontaine was a paid data analytics consultant for Curated.com (contractor agreement dated 22–23 May 2023; the company is now out of business).
- He cleaned product request/demand data in SQL and BigQuery.
- He built brand-level dashboards in Looker showing product requests by SKU/model for three snowboard brands: Jones, Bataleon, and Nidecker.
- The purpose was to show product demand to prospective brand partners.
- The engagement's data was titled "Total Requests" — request counts, not units sold.

## Honest framing

> "Rebuilt in Tableau from a 2023 BigQuery + Looker client engagement to demonstrate B2B brand-demand architecture. All data is synthetic and modelled on the original schema to preserve client confidentiality."

- Requests are a demand signal — never describe them as sales, units sold, orders, or revenue.
- Every figure in the recreation (25,412 requests, brand shares, top models) describes the invented dataset only.
- The original dashboards were built in Looker; the recreation is built in Tableau. Never "Looker Studio" for this work.
