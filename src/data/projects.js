// Portfolio projects — every claim here is sourced from the project's own
// README or a verified report. Sample / synthetic work is labelled as such.

export const projects = [
  {
    id: 'cx-agent',
    lane: 'cx',
    title: 'Bike Shop CX Agent',
    status: 'Demo — live',
    statusTone: 'live',
    description:
      'A working AI customer-service agent built specifically for bike shops and DTC cycling brands. It handles sizing and compatibility only from the shop\'s own catalogue, order and workshop status, and warranty triage — and it never invents a price, stock level, or compatibility verdict. Guardrail-first by design: it proposes, a human approves.',
    proof: 'Full 10-case test suite: 10/10 passed, including refusing a cross-brand compatibility confirmation under direct pressure.',
    tags: ['AI Agents', 'Botpress', 'Gorgias', 'Knowledge Base Design', 'CX'],
    links: [
      { label: 'Try the live demo', url: 'https://cdn.botpress.cloud/webchat/v3.7/shareable.html?configUrl=https://files.bpcontent.cloud/2026/10/22/15/20261022155825-43C70MZ8.json' },
      { label: 'Demo shop site', url: 'https://democycles-nsmr.sb.squidgy.chat' },
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/bike-shop-cx-agent' },
    ],
  },
  {
    id: 'curated-brand-demand',
    lane: 'data',
    title: 'Curated Brand Demand — Which Snowboard Brands Are Customers Asking For?',
    status: 'Sample — synthetic data (recreation of real client work)',
    statusTone: 'sample',
    image: {
      src: 'https://public.tableau.com/static/images/Wh/WhichSnowboardBrandsandModelsAreCustomersActuallyAskingFor/ExecutiveSummary/1.png',
      alt: 'Executive Summary view of the Curated brand-demand Tableau dashboard (synthetic data): 25,412 requests, Jones 48.4% share, top 8 models 60.4% of requests',
    },
    description:
      'A recreation of my real paid consulting work for Curated.com in May 2023: I cleaned product request data in SQL and BigQuery and built brand-level Looker dashboards by SKU and model for Jones, Bataleon, and Nidecker, to show product demand to prospective brand partners. This version is rebuilt in Tableau on fully synthetic data modelled on the original schema — no client data is shown. Requests are a demand signal, never sales or revenue.',
    proof: '25,412 synthetic requests, Nov 2022–Apr 2023, across 91 SKUs and 21 model lines. Jones took 48.4% of requests; the top 8 models account for 60.4%. Includes a Pareto deep dive and a brand-locked Partner Pitch view, so a partner sees only its own brand.',
    tags: ['Tableau', 'SQL', 'BigQuery', 'Looker', 'Data Cleaning', 'Pareto Analysis'],
    links: [
      { label: 'Tableau dashboard', url: 'https://public.tableau.com/app/profile/jared.fontaine/viz/WhichSnowboardBrandsandModelsAreCustomersActuallyAskingFor/ExecutiveSummary' },
      { label: 'GitHub — SQL & README', url: 'https://github.com/jaredfontaine2002/portfolio/tree/main/curated-brand-demand' },
    ],
  },
  {
    id: 'ridemetrics',
    lane: 'data',
    title: 'RideMetrics — Retention, Churn & A/B Test Analytics',
    status: 'Sample — synthetic data',
    statusTone: 'sample',
    image: {
      src: 'https://public.tableau.com/static/images/Ri/RideMetricsE-commerceCustomerAnalyticsTableau/ExecutiveOverview/1.png',
      alt: 'Executive Overview view of the rebuilt RideMetrics Tableau dashboard (synthetic data): $19,459,486 gross revenue, 11,841 orders, 2,500 customers',
    },
    description:
      'Built to answer four questions for a DTC bike shop: who comes back, who is about to churn, does a $75 free-shipping threshold actually sell more, and what does next season look like? Behind the answers: a DuckDB + dbt warehouse, cohort and RFM analysis, a properly powered A/B test, a leakage-free churn model, and a backtested revenue forecast. The analysis is now also delivered as a rebuilt 3-view Tableau workbook — Executive Overview, Customer Segments, and Retention & Churn Risk — on synthetic data.',
    proof: 'Tableau workbook (figures verified in-workbook): $19,459,486 gross revenue, 11,841 orders, $1,643.40 average order value, 2,500 customers, 88.6% repeat rate, and 874 customers flagged at risk. A/B test: the $75 free-shipping threshold lifted conversion 9.99% vs 8.48% (+17.7%, p<0.001) — ship decision.',
    tags: ['Tableau', 'SQL', 'dbt', 'DuckDB', 'Python', 'scikit-learn', 'A/B Testing', 'Cohort & RFM', 'Forecasting', 'Streamlit'],
    links: [
      { label: 'Live dashboard', url: 'https://ridemetrics.onrender.com' },
      { label: 'Tableau dashboard', url: 'https://public.tableau.com/app/profile/jared.fontaine/viz/RideMetricsE-commerceCustomerAnalyticsTableau/ExecutiveOverview' },
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/ridemetrics-analytics' },
    ],
  },
  {
    id: 'wju-operating-review',
    lane: 'data',
    title: 'Small Private University Operating Review',
    status: 'Sample — synthetic data',
    statusTone: 'sample',
    image: {
      src: 'https://public.tableau.com/static/images/Sm/SmallPrivateUniversityOperatingReviewEnrollmentFunnelAdvancementBudgetStewardship/CabinetExecutiveSummary/1.png',
      alt: 'Cabinet Executive Summary view of the Small Private University Operating Review Tableau dashboard (synthetic data): 5,410 applications, 83.2% retention',
    },
    description:
      'A recreation of the marketing data analyst reporting I did at a small private university (Wheeling Jesuit), rebuilt in Tableau on fully synthetic data — no real institution or student data. Four views cover the enrollment funnel, retention, advancement, and budget stewardship, with every rate recomputed from record-level counts.',
    proof: '5,410 applications, 64.9% admit rate, 28.6% yield, and 83.2% first-to-second-year retention (weighted) — all on synthetic demo data.',
    tags: ['Tableau', 'SQL', 'Higher Education', 'Enrollment Analytics'],
    links: [
      { label: 'Tableau dashboard', url: 'https://public.tableau.com/app/profile/jared.fontaine/viz/SmallPrivateUniversityOperatingReviewEnrollmentFunnelAdvancementBudgetStewardship/CabinetExecutiveSummary' },
    ],
  },
  {
    id: 'pizza-sales',
    lane: 'data',
    title: 'When Does a Pizza Restaurant Actually Make Its Money?',
    status: 'Sample — synthetic/demo data',
    statusTone: 'sample',
    image: {
      src: 'https://public.tableau.com/static/images/Pi/Pizza_sales_2/Home/1.png',
      alt: 'Home view of the pizza sales Tableau dashboard (demo data): 21,350 orders and $817,860.05 revenue, with demand by daypart',
    },
    description:
      'A Tableau dashboard on demand, dayparts, and menu engineering (Kasavana & Smith) for a pizza restaurant. Three views — Home, Menu Engineering, and Demand Planning — with an interactive food-cost parameter and quadrant shares, so menu decisions can be tested instead of guessed.',
    proof: '21,350 orders, $817,860.05 in revenue, and a $38.31 average order value on demo data.',
    tags: ['Tableau', 'SQL', 'Menu Engineering', 'Restaurant Analytics'],
    links: [
      { label: 'Tableau dashboard', url: 'https://public.tableau.com/app/profile/jared.fontaine/viz/Pizza_sales_2/Home' },
      { label: 'GitHub — SQL & README', url: 'https://github.com/jaredfontaine2002/portfolio/tree/main/pizza-sales' },
    ],
  },
  {
    id: 'albania-tourism',
    lane: 'data',
    title: 'Albania Tourism — Growth, Seasons, Source Markets and the Case for Cycling',
    status: 'Live — real published data',
    statusTone: 'live',
    image: {
      src: 'https://public.tableau.com/static/images/Al/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling/3TheCyclingCase/1.png',
      alt: 'The Cycling Case view of the Albania Tourism Tableau dashboard (real INSTAT and Bank of Albania data), with the verdict: go, carefully',
    },
    description:
      'A Tableau dashboard built on real INSTAT and Bank of Albania data, answering whether Albania is the right place — and this the right moment — for a cycling tour business. Three views cover growth, seasons and source markets, and the cycling case, with an honest verdict panel: the data proves visitors come to Albania; it does not by itself prove they will buy a cycling tour.',
    proof: 'Foreign entries rose from 4,131,242 in 2015 to 12,466,038 in 2025, and travel receipts from €1.35bn to €5.724bn. Regional Neighbours are 57.9% of entries and the top 10 markets 81.8%. Verdict on the dashboard: go, carefully.',
    tags: ['Tableau', 'SQL', 'Tourism Analytics', 'Market Analysis'],
    links: [
      { label: 'Tableau dashboard', url: 'https://public.tableau.com/app/profile/jared.fontaine/viz/AlbaniaTourismGrowthSeasonsSourceMarketsandtheCaseforCycling' },
      { label: 'GitHub — data & SQL', url: 'https://github.com/jaredfontaine2002/portfolio/tree/main/albania-tourism' },
    ],
  },
  {
    id: 'tenantpost',
    lane: 'data',
    title: 'TenantPost — Tenant Email Delivery Prototype',
    status: 'Prototype — live demo',
    statusTone: 'live',
    description:
      'A working prototype of the tenant side of an email delivery system for a tour-operator CRM, built as a work sample in Flask/Python. A domain setup wizard generates a tenant\'s SPF, DKIM, and DMARC records and then verifies them with live DNS lookups; a deliverability checker audits any domain\'s MX, SPF, DKIM, and DMARC and explains each result in plain English; a ZeptoMail test-send lane and a design page for OAuth-based send-as complete the picture.',
    proof: 'Verified against live DNS on the deployed app: google.com scores 6 pass / 1 warn / 0 fail, and the checker flags a real gap on my own domain — vloracycling.com has no DMARC record. The test-send lane is intentionally left unconfigured and says so rather than faking a send.',
    tags: ['Python', 'Flask', 'DNS', 'Email Deliverability', 'Render'],
    links: [
      { label: 'Live demo', url: 'https://tenant-email-delivery-demo.onrender.com' },
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/tenant-email-delivery-demo' },
    ],
  },
  {
    id: 'black-in-albania',
    lane: 'products',
    title: 'Black in Albania — Guide & Directory',
    status: 'Live',
    statusTone: 'live',
    description:
      'A React + Vite web app built for the Black American expat community in Albania: a member-vouched directory with one-tap WhatsApp contact, plus practical guides for buses, housing, and hair care. It was built to answer the same questions the community\'s WhatsApp groups had asked 478 times in eight months — once, in a place that does not scroll away.',
    proof: 'Live on GitHub Pages; listings are published only after the provider consents and a member vouches — enforced in code.',
    tags: ['React', 'Vite', 'GitHub Pages', 'UX', 'Community Product'],
    links: [
      { label: 'Live site', url: 'https://jaredfontaine2002.github.io/black-in-albania/' },
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/black-in-albania' },
    ],
  },
  {
    id: 'ai-visibility',
    lane: 'data',
    title: 'AI Visibility Audit — Sample Report',
    status: 'Sample — not commissioned',
    statusTone: 'sample',
    description:
      'A sample audit of how AI shopping assistants talk about a brand, using State Bicycle Co. as the study subject. Forty real buyer prompts were run across ChatGPT, Perplexity, and Gemini — 120 runs total — and every answer was scored against facts verified from the brand\'s own site.',
    proof: 'Headline finding: named mentions 30/30 in every tool, but unprompted category mentions only 11/30 — and the same bike was quoted at $1,399.99 vs $1,195 depending on the chat.',
    tags: ['AI Research', 'ChatGPT', 'Perplexity', 'Gemini', 'E-commerce', 'Reporting'],
    links: [
      { label: 'Read the findings', url: '#ai-visibility-report' },
      { label: 'Full sample report (in this repo)', url: 'https://github.com/jaredfontaine2002/portfolio/blob/main/AI-VISIBILITY-SAMPLE-REPORT.md' },
    ],
  },
  {
    id: 'neto-sync',
    lane: 'data',
    title: 'Neto Supplier Sync',
    status: 'Sample — synthetic data only',
    statusTone: 'sample',
    description:
      'A Python tool that closes the gap between supplier emails and a Neto (Maropost) store. It reads supplier invoice and dispatch emails — including PDF attachments — matches them to the right order, and writes tracking and parts back as safe internal notes, so staff can answer "where\'s that part?" from the order itself instead of searching inboxes.',
    proof: 'Safe Inbound Mode: a supplier shipment never marks a customer order as dispatched and never emails the customer. Low-confidence matches go to a human review queue.',
    tags: ['Python', 'PDF Parsing', 'Neto / Maropost API', 'Automation', 'E-commerce Ops'],
    links: [
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/neto-supplier-sync' },
    ],
  },
  {
    id: 'gorgias-analytics',
    lane: 'data',
    title: 'Gorgias CX Analytics',
    status: 'Sample — synthetic data',
    statusTone: 'sample',
    image: {
      src: 'https://raw.githubusercontent.com/jaredfontaine2002/gorgias-cx-analytics/main/charts/frt_by_tag.png',
      alt: 'Bar chart from Gorgias CX Analytics (synthetic data): median first response time by ticket tag — order-status slowest at about 2.0 hours, warranty fastest at about 1.6 hours',
    },
    description:
      'A helpdesk analytics toolkit for a cycling retailer\'s Gorgias instance. Feed it a ticket export and it returns first-response, resolution, and CSAT metrics, SLA breach rates, and staffing recommendations — broken down by the ticket tags bike shops actually use, like sizing, compatibility, and warranty.',
    proof: '900 synthetic tickets: median first response 1.8h, CSAT 4.06/5. Warranty has the lowest CSAT (3.67); sizing is the top volume driver. The same pipeline runs on a real Gorgias export.',
    tags: ['Python', 'pandas', 'Gorgias', 'Data Analysis', 'CX Operations'],
    links: [
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/gorgias-cx-analytics' },
    ],
  },
  {
    id: 'sales-dashboard',
    lane: 'data',
    title: 'Bike Shop Sales Dashboard',
    status: 'Sample — synthetic data',
    statusTone: 'sample',
    image: {
      src: 'https://raw.githubusercontent.com/jaredfontaine2002/bike-shop-sales-dashboard/main/assets/dashboard-thumbnail.png',
      alt: 'Bike Shop Sales Dashboard (synthetic data): $22.3M net revenue across 13,858 orders, with revenue by month and category and return rate by category — apparel highest at about 18%',
    },
    description:
      'An end-to-end e-commerce analytics project for a cycling retailer: a pandas analysis pipeline and an interactive Streamlit + Plotly dashboard with KPI cards, revenue trends, and return-rate breakdowns across categories, brands, and channels. Earlier project — RideMetrics (above) is the deeper follow-up.',
    proof: 'Runs on two years of synthetic, reproducible order data. Sample finding: apparel drives high volume but the highest return rate (~18%) — fit guidance is the obvious lever.',
    tags: ['Python', 'pandas', 'Streamlit', 'Plotly', 'E-commerce Analytics'],
    links: [
      { label: 'GitHub', url: 'https://github.com/jaredfontaine2002/bike-shop-sales-dashboard' },
    ],
  },
  {
    id: 'vlora',
    lane: 'products',
    title: 'Vlora Cycling Camp',
    status: 'Live — founder',
    statusTone: 'live',
    description:
      'Founder of a road cycling tour company running guided and self-guided tours. The portfolio work behind the business includes the website rebuild, tour product and pricing pages, and a verified Google tracking setup — GTM and GA4 with the lead event firing only on the enquiry thank-you page, so enquiries are measured accurately.',
    proof: 'Live business site. No testimonials are used on this portfolio — ask for references directly.',
    tags: ['Founder', 'Squarespace', 'Google Tag Manager', 'GA4', 'Product & Pricing', 'Cycling Tours'],
    links: [
      { label: 'vloracycling.com', url: 'https://vloracycling.com' },
    ],
  },
  {
    id: 'board-game',
    lane: 'products',
    title: 'Black American Achievement — Board Game',
    status: 'Product in production',
    statusTone: 'product',
    description:
      'An educational family board game designed from scratch: a 64-space board, a 50-card Fate deck, and 200 trivia cards. Every one of the 250 cards was cross-checked against primary sources, and a complete proof-order pack — board, cards, rulebook, and box — is ready for The Game Crafter.',
    proof: 'All 250 cards fact-checked (42 corrections applied during the check). Proof order targeted for November 2026.',
    tags: ['Product Design', 'Game Design', 'Research & Fact-Checking', 'Publishing'],
    links: [],
  },
]

export const services = [
  {
    name: 'Gorgias Helpdesk Audit',
    price: '$595',
    unit: 'fixed · 7 days',
    buyUrl: 'https://www.upwork.com/services/product/2112592691981473414',
    description: 'Full teardown of macros, rules, views, tags, SLAs, and AI agent quality, plus ticket-data analysis and a prioritised fix list with a walkthrough.',
  },
  {
    name: 'Optimization Sprint',
    price: '$1,800',
    unit: 'fixed · 2 weeks',
    buyUrl: 'https://www.upwork.com/services/product/admin-customer-support-gorgias-optimization-sprint-your-audit-fixes-implemented-in-2-weeks-2112602481755444870',
    description: 'The audit fixes, implemented: Gorgias configuration, AI agent setup with guardrails, macros, and routing — built and tested in your own helpdesk.',
  },
  {
    name: 'Monthly CX Retainer',
    price: '$700',
    unit: '/mo',
    buyUrl: 'https://www.upwork.com/services/product/2112605293147084422',
    description: 'Ongoing tuning: weekly flag-report review, new intents and macros, and continuous improvement of your support operation and AI agent.',
  },
  {
    name: 'AI Visibility Audit',
    price: '$395',
    unit: 'fixed',
    buyUrl: 'https://www.upwork.com/services/product/2117562658396700448',
    description: 'The 120-run method from the sample report, applied to your brand: how ChatGPT, Perplexity, and Gemini answer buyers about you — and what to fix first.',
  },
  {
    name: 'Hostel Guest-Experience Audit',
    price: '$395',
    unit: 'audit · 7 days',
    link: { label: 'Read the free Playbook', url: 'https://jaredfontaine2002.github.io/portfolio/playbook.html' },
    description: 'Guest-experience systems for independent hostels, from a manager and work-trader across 10+ hostels in the US and Europe. Built on the five fixes in my free Playbook — the ~$50 bed-bug prevention protocol, the one live roster that cut overbookings 30%, and the deep-clean rota behind the cleanliness scores guests filter by.',
    tiers: [
      { name: 'Audit', price: '$395', unit: 'fixed · 7 days', description: 'Listings and ratings review, your last 90 days of guest reviews mined, booking and overbooking setup tested end to end, work-trader and cleanliness systems checked — a prioritised fix list, ready-to-use templates, and a recorded walkthrough.' },
      { name: 'Deep-Dive', price: '$995', unit: 'fixed · 14 days', description: 'The audit\u2019s top fixes, implemented: one live bed-level roster, deep-clean rota and SOPs, review-reply and welcome templates, and work-trader terms in writing.' },
      { name: 'Ongoing Care', price: '$350', unit: '/mo', description: 'Monthly review monitoring and reply QA, a scorecard re-run, and one systems call — so the fixes hold when staff change and the season turns.' },
    ],
  },
]

export const credentials = [
  'Google Data Analytics Professional Certificate (2021)',
  'Gorgias Admin Certified',
  'Gorgias CX Certified',
  'MBA — Wheeling Jesuit University, 2014',
  'Shimano Tech Certified',
  'SRAM Technical University (Elite)',
]

export const experience = [
  { org: 'Tune Cycles (Australia)', role: 'Customer service — current, via Upwork' },
  { org: 'Curated.com', role: 'Cycling expert — $500K+ in bike sales' },
  { org: 'Planet Cyclery', role: 'Customer service' },
  { org: 'Cambria Bike', role: 'Customer service' },
  { org: 'Vlora Cycling Camp', role: 'Founder' },
]
