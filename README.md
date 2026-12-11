# Sales & Order Management Analytics System

An end-to-end SQL data-analytics project for an e-commerce/retail business:
a normalised PostgreSQL database, a realistic 24-month transactional dataset,
a complete analytical query library, a reusable reporting layer, measured query
optimisation, and a BI-ready dashboard specification.

> **Everything in this repository has been executed and verified against a live
> PostgreSQL 17.2 database.** Every number quoted in the documentation is real
> query output, not an estimate. The validation suite reports
> **16 aggregate checks, 0 failures.**

---

## Live

| | |
|---|---|
| **Live dashboard** — static build, 5 tabs, 24 charts, no server needed | https://jainesebastian.github.io/sales-order-management-analytics/dashboard/ |
| **Project handbook** (HTML) | https://jainesebastian.github.io/sales-order-management-analytics/documentation/project_handbook.html |
| **Compiled handbook** (PDF, 209 pages — every document below plus the complete SQL and Python source) | [`Sales_Order_Management_Analytics_System.pdf`](Sales_Order_Management_Analytics_System.pdf) |

The PDF is organised in eight parts; each part is a source file in this repository:

| Part | Content | Source |
|---|---|---|
| I | Project report | [`documentation/project_report.md`](documentation/project_report.md) |
| II | Project README & setup guide | this file |
| III | ER diagram & data model | [`documentation/er_diagram.md`](documentation/er_diagram.md) |
| IV | Database design | [`documentation/database_design.md`](documentation/database_design.md) |
| V | Business insights | [`reports/insights.md`](reports/insights.md) |
| VI | Dashboard documentation | [`dashboard/dashboard_documentation.md`](dashboard/dashboard_documentation.md) |
| VII | Appendix A — complete SQL source | [`database/`](database), [`sql/`](sql), [`reports/`](reports), [`scripts/`](scripts) |
| VIII | Appendix B — Python source | [`scripts/generate_data.py`](scripts/generate_data.py), [`webapp/app.py`](webapp/app.py) |

---

## Table of contents

1. [Project overview](#1-project-overview)
2. [Business problem](#2-business-problem)
3. [Objectives](#3-objectives)
4. [Technologies used](#4-technologies-used)
5. [Project structure](#5-project-structure)
6. [Database structure](#6-database-structure)
7. [ER / data model](#7-er--data-model)
8. [Dataset description](#8-dataset-description)
9. [SQL concepts demonstrated](#9-sql-concepts-demonstrated)
10. [Key business questions](#10-key-business-questions)
11. [Analytics performed](#11-analytics-performed)
12. [Views created](#12-views-created)
13. [Indexing](#13-indexing)
14. [Query optimisation](#14-query-optimisation)
15. [Dashboard preparation](#15-dashboard-preparation)
16. [Key business insights](#16-key-business-insights)
17. [Project workflow](#17-project-workflow)
18. [Installation & setup](#18-installation--setup)
19. [Running the SQL scripts](#19-running-the-sql-scripts)
20. [Connecting to Power BI / Tableau](#20-connecting-to-power-bi--tableau)
21. [Testing & validation](#21-testing--validation)
22. [Future enhancements](#22-future-enhancements)

---

## 1. Project overview

This project builds a complete analytics stack for an online retailer selling
across seven product categories in 25 Indian cities.

It covers the full workflow — business requirements → data model → schema →
data generation → CRUD → joins → aggregation → advanced SQL → window functions
→ views → indexing → optimisation → business reporting → dashboard design →
documentation.

**Scale:** 5 tables · 14,873 rows · 24 months of history · 14 views ·
13 custom indexes · 4 triggers · 20 CHECK constraints · ~35 automated tests ·
25 answered business questions.

---

## 2. Business problem

The business has transactional records but cannot answer basic commercial
questions from them:

- How much revenue did we actually make — and how much did we *lose* to
  cancellations and returns?
- Which products and categories are worth their shelf space?
- Who are our most valuable customers, and which of them are quietly leaving?
- Is growth coming from new customers or from repeat purchases?
- Where is money leaking out of the order-to-cash process?

Raw transactional tables cannot answer these directly. This project builds the
model, the queries and the reporting layer that can.

---

## 3. Objectives

| # | Objective | Delivered in |
|---|---|---|
| 1 | Design a normalised, constraint-enforced schema | `database/02_create_tables.sql` |
| 2 | Generate realistic, internally consistent data | `scripts/generate_data.py` |
| 3 | Demonstrate CRUD without compromising integrity | `sql/01_crud.sql` |
| 4 | Cover every join pattern with business purpose | `sql/02_joins.sql` |
| 5 | Build revenue, product and customer analytics | `sql/03`–`sql/08` |
| 6 | Apply advanced SQL to real problems | `sql/04_advanced_sql.sql` |
| 7 | Create a reusable reporting layer | `sql/09_views.sql` |
| 8 | Design and justify an index strategy | `database/05_indexes.sql` |
| 9 | Measure query optimisation with `EXPLAIN ANALYZE` | `sql/10_optimization.sql` |
| 10 | Answer 25 business questions and extract insights | `reports/` |
| 11 | Prepare BI-ready datasets and a dashboard plan | `dashboard/` |
| 12 | Prove correctness with automated tests | `database/06_validation.sql` |

---

## 4. Technologies used

| Technology | Version | Role |
|---|---|---|
| **PostgreSQL** | 17.2 | Primary database engine |
| **psql** | 17.2 | Script execution |
| **Python** | 3.12 | Deterministic data generation (standard library only) |
| **SQL** | ANSI + PostgreSQL extensions | All analytics |
| **Power BI / Tableau** | — | Dashboard layer (specified in `dashboard/`) |
| **Markdown / Mermaid** | — | Documentation and ER diagram |

### Why PostgreSQL

- **Window functions and CTEs** — including `RECURSIVE`, `FILTER`, `GROUPING SETS`
- **`GENERATED ALWAYS AS … STORED`** columns, so `line_total` can never drift
- **Partial and covering indexes** (`INCLUDE`, `WHERE`) — used for two rules
  that no `CHECK` constraint could express
- **`EXPLAIN (ANALYZE, BUFFERS)`** — real measured plans, not estimates
- **`NUMERIC`** exact decimal arithmetic — mandatory for financial data
- Free, open-source, and the industry standard for analytical SQL

---

## 5. Project structure

```
sales-order-management-analytics/
│
├── README.md                          ← you are here
│
├── database/                          Schema build layer (run in order)
│   ├── 01_create_database.sql         Database + encoding
│   ├── 02_create_tables.sql           5 tables, PK/FK/CHECK/UNIQUE
│   ├── 03_insert_data.sql             14,873 rows (generated)
│   ├── 04_constraints.sql             Partial unique index + 4 triggers
│   ├── 05_indexes.sql                 13 indexes + ANALYZE
│   └── 06_validation.sql              ~35 automated tests
│
├── sql/                               Analytical query library
│   ├── 01_crud.sql                    CRUD + 8 integrity proofs
│   ├── 02_joins.sql                   INNER / LEFT / FULL / SELF / CROSS
│   ├── 03_basic_analytics.sql         Aggregations, GROUP BY, HAVING
│   ├── 04_advanced_sql.sql            Subqueries, CTEs, CASE, sets, ROLLUP
│   ├── 05_customer_analysis.sql       LTV, RFM, cohorts, churn
│   ├── 06_product_analysis.sql        Ranking, Pareto/ABC, margin, stock
│   ├── 07_revenue_analysis.sql        Trend, MoM, YoY, leakage
│   ├── 08_window_functions.sql        RANK/LAG/LEAD/running totals/NTILE
│   ├── 09_views.sql                   14 reporting views
│   └── 10_optimization.sql            9 measured optimisation cases
│
├── reports/
│   ├── business_questions.sql         25 questions + SQL solutions
│   └── insights.md                    Findings, evidence and actions
│
├── webapp/                            LIVE LOCAL DASHBOARD (Flask + Chart.js)
│   ├── app.py                         20 JSON endpoints over the SQL views
│   ├── requirements.txt               flask, psycopg2-binary
│   ├── templates/index.html           6-tab dashboard shell
│   └── static/
│       ├── dashboard.js               Chart.js rendering (no business logic)
│       ├── style.css                  Dark analytics theme
│       └── chart.umd.min.js           Vendored — works fully offline
│
├── start_dashboard.bat                One-click launcher (Windows)
│
├── dashboard/                         STATIC DASHBOARD (no server required)
│   ├── index.html                     Self-contained build — just open it
│   ├── template.html                  Page shell, CSS tokens, chart engine
│   ├── pages.js                       The five page builders
│   ├── data/                          JSON payload exported from the views
│   └── dashboard_documentation.md     5-page Power BI / Tableau specification
│
├── documentation/
│   ├── database_design.md             Constraints, triggers, indexes, tuning
│   ├── er_diagram.md                  ER model, relationships, data dictionary
│   └── project_report.md              Full academic project report
│
├── scripts/
│   ├── generate_data.py               Deterministic data generator (seed 20250819)
│   ├── run_all.sql                    One-command full database build
│   └── run_all_analytics.sql          Executes every analytical script
│
└── data/                              CSV extracts for BI / Excel
    ├── customers.csv      products.csv       orders.csv
    └── order_items.csv    payments.csv
```

---

## 6. Database structure

| Table | Rows | Purpose |
|---|---:|---|
| `customers` | 500 | Registered buyers |
| `products` | 97 | Catalogue across 7 categories, 18 subcategories |
| `orders` | 3,200 | Order headers |
| `order_items` | 7,703 | Order lines — the junction of orders and products |
| `payments` | 3,373 | Payment attempts (successes, failures, refunds) |
| **Total** | **14,873** | |

Full column-level data dictionary: [`documentation/er_diagram.md`](documentation/er_diagram.md#7-data-dictionary).

---

## 7. ER / data model

```
customers ──1:M──> orders ──1:M──> order_items <──M:1── products
                     │
                     └──1:M──> payments
```

| Relationship | Cardinality | ON DELETE | Reasoning |
|---|---|---|---|
| customers → orders | 1:M | **RESTRICT** | Never destroy financial history |
| orders → order_items | 1:M (mandatory) | **CASCADE** | A line cannot exist without its order |
| products → order_items | 1:M | **RESTRICT** | Preserve revenue attribution |
| orders → payments | 1:M | **CASCADE** | Attempts belong to their order |

**`order_items` resolves the many-to-many between orders and products.** It is
an *associative entity*, not a bare link table — it carries `quantity`,
`unit_price` and `discount_pct` of its own.

**`orders → payments` is 1:M by deliberate design.** A 1:1 model would be
simpler but would discard failed attempts and retries — and those 369 failed
rows are exactly what makes the payment-reliability analysis possible. A
**partial unique index** guarantees at most one `SUCCESS` per order, so revenue
can never be double counted:

```sql
CREATE UNIQUE INDEX uq_payments_one_success_per_order
    ON payments (order_id) WHERE payment_status = 'SUCCESS';
```

Full model, normalisation analysis and rejected alternatives:
[`documentation/er_diagram.md`](documentation/er_diagram.md).

---

## 8. Dataset description

Generated by [`scripts/generate_data.py`](scripts/generate_data.py) with a
**fixed seed (20250819)** — so every figure in this documentation is
reproducible byte-for-byte.

**Coverage:** 1 Sep 2024 – 15 Aug 2026 (24 months) · 25 cities across 18 states ·
7 categories · 4 sales channels · 6 payment methods · 6 order statuses.

### The behaviours modelled (and why)

Hand-typed sample data produces flat, uniform numbers where every month looks
identical and every product sells equally — which makes analytics meaningless.
This generator instead models what makes retail data interesting:

| Behaviour | Implementation | Analytical consequence |
|---|---|---|
| Growth trend | ~2.2% per month | Trend and MoM analysis has signal |
| Seasonality | Oct/Nov festive peak, Feb trough | ~3:1 peak-to-trough ratio |
| Pareto demand | Power-law product weights | 29% of SKUs → 79.4% of revenue |
| Customer loyalty | Power-law purchase propensity | Genuine RFM segments |
| Right-skewed prices | Triangular distribution | Median AOV 3× below mean |
| Slow movers | 12% niche or newly-launched | 8 never-sold SKUs for dead-stock analysis |
| Lifecycle realism | Status → payment causally linked | Failures/refunds analysable |

### Integrity guarantees

The generator **asserts** all of the following before writing anything, and
`database/06_validation.sql` re-proves them in SQL afterwards:

- Every foreign key resolves; no orphaned rows anywhere
- No customer orders before signing up; no payment predates its order
- No product sells before its launch date
- `orders.subtotal` = `SUM(order_items.line_total)` — **0 mismatches / 3,200 orders**
- `total_amount` = `subtotal − discount + shipping`
- At most one `SUCCESS` payment per order
- Realised revenue = cash collected: **₹38,939,357.51 = ₹38,939,357.51**

> **A real bug found and fixed during development.** The generator originally
> computed `line_total` in binary floating point while PostgreSQL computes the
> `GENERATED` column in exact `NUMERIC`. The two rounded differently on ties,
> and **41 of 3,200 order headers disagreed with their own line items by one
> cent.** It was caught by the reconciliation test, not by inspection. The
> generator now mirrors the engine's exact decimal arithmetic. This is precisely
> the class of error that automated reconciliation exists to catch.

---

## 9. SQL concepts demonstrated

| Concept | Where |
|---|---|
| DDL: `CREATE`, constraints, `GENERATED` columns | `database/02` |
| CRUD: `INSERT` / `SELECT` / `UPDATE` / `DELETE` | `sql/01` |
| Transactions, `SAVEPOINT`, `ROLLBACK` | `sql/01` |
| `INNER JOIN`, `LEFT JOIN`, `FULL OUTER JOIN` | `sql/02` |
| `SELF JOIN`, `CROSS JOIN`, anti-joins | `sql/02` |
| Aggregates: `SUM`/`COUNT`/`AVG`/`MIN`/`MAX`/`STDDEV` | `sql/03` |
| `GROUP BY`, `HAVING`, `FILTER` | `sql/03` |
| Scalar, correlated and derived-table subqueries | `sql/04` |
| `EXISTS` / `NOT EXISTS` / `IN` | `sql/04` |
| CTEs, chained CTEs, `RECURSIVE` CTEs | `sql/04` |
| `CASE` expressions (select, aggregate, order, update) | `sql/04`, `sql/01` |
| Set operations: `UNION ALL`, `INTERSECT`, `EXCEPT` | `sql/04` |
| `GROUPING SETS` / `ROLLUP` / `GROUPING()` | `sql/04` |
| `ROW_NUMBER` / `RANK` / `DENSE_RANK` / `PERCENT_RANK` / `NTILE` | `sql/08` |
| `LAG` / `LEAD` / `FIRST_VALUE` / `LAST_VALUE` | `sql/08` |
| `SUM() OVER` — running totals, moving averages, frames | `sql/08` |
| `PARTITION BY`, named `WINDOW` clauses | `sql/08` |
| `PERCENTILE_CONT` (median, quartiles) | `sql/03`, `sql/09` |
| Views (14, layered) | `sql/09` |
| Indexes: B-tree, composite, **covering**, **partial** | `database/05` |
| Triggers and PL/pgSQL functions | `database/04` |
| `EXPLAIN (ANALYZE, BUFFERS)` | `sql/10` |

---

## 10. Key business questions

All 25 are answered in [`reports/business_questions.sql`](reports/business_questions.sql).

**The 15 core questions:** total revenue · highest-revenue month · top products
by revenue · top products by units · top 10 customers · repeat buyers ·
top category · top cities · average order value · underperforming products ·
lapsed customers · month-over-month change · repeat-customer percentage ·
products contributing most to revenue · most common payment status.

**10 additional questions:** payment-method failure rates · cancellation/return
leakage · best *margin* category (not revenue) · customer value concentration ·
revenue at risk from churn · channel performance · new vs returning growth ·
urgent reorder list · basket affinity (bought-together pairs) · typical
repurchase cycle.

---

## 11. Analytics performed

| Area | Delivered |
|---|---|
| **Revenue** | Monthly/quarterly trend, MoM, YoY, running totals, moving averages, best/worst months, leakage, cash-vs-invoiced reconciliation |
| **Product** | Units, revenue, margin, ranking (overall + within category), Pareto/ABC, revenue-vs-volume paradoxes, dead stock, reorder list, return rates |
| **Customer** | LTV, frequency, recency, AOV, RFM scoring, value/activity/lifecycle segmentation, cohort retention, churn, category preference, decile concentration |
| **Geography** | City and state revenue, conversion rates, revenue per customer |
| **Operations** | Order status funnel, payment reliability by method, settlement lag, discount effectiveness, channel performance |

---

## 12. Views created

**The five required views**, plus nine more for dashboard consumption:

| View | Grain | Purpose |
|---|---|---|
| `vw_valid_orders` | Order | **Foundation** — defines "revenue" once |
| `monthly_sales_view` | Month | Trend, MoM, running total, moving average |
| `customer_performance_view` | Customer | LTV, RFM segments, rankings |
| `product_performance_view` | Product | Units, revenue, margin, Pareto, stock |
| `category_sales_view` | Category | Category P&L |
| `payment_summary_view` | Method × status | Payment reliability |
| `vw_kpi_summary` | 1 row | Executive KPI header |
| `vw_order_status_summary` | Status | Order funnel |
| `vw_city_revenue` | City | Geographic performance |
| `vw_customer_segments` | Segment | Value × activity matrix |
| `vw_top_customers` | Customer | Ranked leaderboard |
| `vw_top_products` | Product | Ranked leaderboard + Pareto |
| `vw_monthly_growth` | Month | Chart-ready growth series |
| `vw_dashboard_order_fact` | Order line | **Wide BI fact table** |

**The single most important design decision in the project:** the revenue rule
`status IN ('COMPLETED','SHIPPED')` is written **once**, in `vw_valid_orders`.
Every other view inherits it. Without a shared definition, each report
re-encodes the rule, someone forgets to exclude cancelled orders, and two
dashboards disagree.

**Segment thresholds are data-driven**, computed with `PERCENTILE_CONT` over the
live spend distribution — not hardcoded constants that go stale as the business
grows.

---

## 13. Indexing

**13 custom indexes**, each justified by a named query pattern. PostgreSQL does
*not* automatically index foreign key columns, which is where most of them aim.

| Group | Indexes | Purpose |
|---|---|---|
| A — Foreign keys | 4 | The joins every report depends on |
| B — Dates | 3 | Range filters, monthly grouping, cohorts |
| C — Composite/covering | 2 | The dashboard hot path |
| D — Dimensions | 4 | Category, city, shipping city (one **partial**) |

**Deliberately NOT indexed** — and stated as such: `customer_name`, `phone`
(never filtered), `orders.channel` (4 values — the planner would ignore it),
`products.subcategory` (18 values on a 97-row table), `products.stock` (scanned
anyway). Indexing every column costs write performance and buys nothing.

Full rationale: [`documentation/database_design.md`](documentation/database_design.md#3-indexing-strategy).

---

## 14. Query optimisation

Nine cases in [`sql/10_optimization.sql`](sql/10_optimization.sql), each with
real `EXPLAIN (ANALYZE, BUFFERS)` output.

### The covering index

| Plan | Access method | Buffers | Time |
|---|---|---:|---:|
| With index | **Index Only Scan** (`Heap Fetches: 0`) | **4** | 0.543 ms |
| Index disabled | Seq Scan | 40 | 0.901 ms |

**At scale** (160,000-row benchmark table, built and dropped by the script):

| Plan | Buffers | Time |
|---|---:|---:|
| No index | 1,216 | 90.8 ms |
| Covering index | **128** | **3.7 ms** |

**9.5× fewer buffers · 24× faster.**

### Cases covered

1. Covering index — with an **honest caveat**: on a low-selectivity query
   PostgreSQL correctly *ignores* the index and scans sequentially. Reporting
   "the index made everything faster" without reading the plan would be false.
2. Correlated subquery → window function (N passes → 1)
3. **Non-sargable predicate** — `EXTRACT(YEAR FROM order_date) = 2026` disables
   the index. It also caused the planner to estimate **16 rows against an actual
   1,097** — a 68× misestimate, and the single most instructive result in the
   exercise.
4. Aggregate-then-join instead of join-then-aggregate
5. `NOT IN` → `NOT EXISTS` (**a correctness issue first**: one NULL makes
   `NOT IN` return zero rows silently)
6. `SELECT *` → named columns
7. **Counter-example** — when a sequential scan is the *right* answer
8. Scale benchmark (above)
9. Index usage audit

---

## 15. Dashboard preparation

The project ships **three** ways to view the analytics. All three read the same
14 SQL views, so they cannot disagree with each other:

| | Static dashboard | Live web dashboard | Power BI / Tableau |
|---|---|---|---|
| Location | `dashboard/index.html` | `webapp/` | This spec |
| Needs a server | **No** | Yes (Flask) | No |
| Needs dependencies | **None** | Flask + psycopg2 | Power BI / Tableau |
| Updates with the DB | On rebuild | **Instantly** | On refresh |
| Best for | Submitting, sharing, offline review | Working analysis | Enterprise BI |

---

### 15a. Static dashboard — open and go

The fastest way to see the analytics. **One file, no server, no install:**

```
dashboard/index.html
```

Double-click it, or open it in any browser. It works offline and can be emailed
or handed to a reviewer as-is — which makes it the right choice for submission.

The same build is published on GitHub Pages, so it can be viewed without
downloading anything: **https://jainesebastian.github.io/sales-order-management-analytics/dashboard/**

Five tabs — Executive, Sales, Product, Customer, Operations — with 24 charts,
hover tooltips, a table view behind every chart (so no value is reachable only
by hovering), and full light/dark theme support.

**Rebuild it after the data changes:**

```bash
python scripts/build_dashboard.py
```

That queries the live views and bakes the results back into `index.html`. It
re-derives nothing: every figure is view output, so the static build and the
database always tell the same story.

---

### 15b. Live local web dashboard (included and working)

The project ships with a **running web dashboard** — not just a specification.
It reads live from PostgreSQL and renders the analytics as interactive charts.

```bash
python webapp/app.py
```

Then open **http://127.0.0.1:5000**

Or on Windows, double-click **`start_dashboard.bat`** — it checks whether
PostgreSQL is running, starts it only if needed, then launches the dashboard.

**First-time setup:**

```bash
python -m pip install -r webapp/requirements.txt
```

#### What it contains

Six tabs, mirroring the Power BI specification in `dashboard/`:

| Tab | Contents |
|---|---|
| **Executive Overview** | 6 KPI tiles · revenue trend with 3-month moving average · category donut · revenue-vs-margin combo · top cities · channel split |
| **Sales** | Month-over-month waterfall (green/red) · cumulative revenue · orders vs active customers · full monthly table |
| **Products** | **Pareto curve** with Class-A highlighting · units-vs-revenue scatter · top 15 table · reorder list · never-sold SKUs classified by time on shelf |
| **Customers** | Value segments (% customers vs % revenue) · churn-risk revenue at stake · new-vs-returning stacked series · top 15 · **priority call list** |
| **Operations** | Order status funnel · payment status donut · failure rate by method · revenue leakage trend |
| **Data Quality** | The 7 integrity checks, run **live** against the database |

#### Architecture

```
Browser  ──fetch──>  Flask (webapp/app.py)  ──SELECT──>  PostgreSQL views
   │                        │
   └── Chart.js             └── 20 JSON endpoints, each a thin SELECT over a VIEW
       (vendored locally,       no business logic re-implemented in Python
        works fully offline)
```

**The same design principle as the Power BI spec applies here:** the database
does the analytics, the dashboard does the presentation. Every endpoint is a
thin `SELECT` over a view that already contains the answer. No revenue rule,
segmentation threshold or growth calculation is re-implemented in Python — so
there is no second definition to drift out of sync with the SQL.

That is why most route handlers in `app.py` are three lines long. It is deliberate.

#### The Data Quality tab

Most dashboards ask you to trust them. This one proves itself: the last tab runs
the same integrity assertions as the SQL validation suite, live, on every
refresh — header/line reconciliation, orphaned keys, duplicate payments, and
revenue-vs-cash agreement. All 7 report **PASS**.



A 5-page specification is in
[`dashboard/dashboard_documentation.md`](dashboard/dashboard_documentation.md):

| Page | Audience | Focus |
|---|---|---|
| 1 — Executive Overview | Leadership | 6 KPI cards, trend, category mix, geography |
| 2 — Sales Analysis | Sales / finance | Waterfall, cumulative, growth bands, channels |
| 3 — Product Analysis | Merchandising | Pareto, scatter, margin-vs-revenue, reorder |
| 4 — Customer Analysis | Marketing | Value × activity matrix, deciles, action list |
| 5 — Operational/Payment | Operations | Funnel, payment reliability, leakage |

It includes the star-schema model, the few DAX measures genuinely needed,
Tableau equivalents, formatting standards, a read-only BI role, **and an
explicit warning about the double-counting trap** when summing order-header
columns on a line-grain fact table.

---

## 16. Key business insights

Derived from the actual dataset — full evidence in
[`reports/insights.md`](reports/insights.md).

| # | Insight |
|---|---|
| 1 | **The mean order value is misleading.** Mean ₹16,777 vs **median ₹5,610** — 75% of orders are smaller than "average". Targets built on the mean are calibrated to an order that rarely happens. |
| 2 | **Electronics = 69% of revenue at the *lowest* margin (14.4%).** Beauty has the best margin (52.7%) on 1.7% of revenue. The business depends on its least profitable category. |
| 3 | **Books & Stationery is 53% of all units but 4.7% of revenue.** Over half the operational workload serves under 5% of revenue. |
| 4 | **29% of products drive 79.4% of revenue** (26 of 97 SKUs). Textbook Pareto. |
| 5 | **19.4% of customers generate 60.5% of revenue**; the top decile alone is 41.4%. |
| 6 | **₹14,687,026 (37.7% of all revenue) sits with 272 customers inactive 90+ days** — properly calibrated against a 52-day median repurchase cycle. |
| 7 | **October peaks in both years** — a repeating festive pattern, ~3:1 peak-to-trough. |
| 8 | **83.5% of buyers repeat, generating 96.7% of revenue.** Growth is retention-driven, which makes insight 6 urgent. |
| 9 | **10.9% of payment attempts fail.** COD worst (13.2%), UPI best (9.9%). |
| 10 | **17.15% of booked value (₹9.49M) never converts** to revenue. |

> **Analytical honesty:** two months are excluded from trend conclusions —
> Sep 2024 is the dataset's first month (artificially low base) and Aug 2026
> covers only 15 days. Likewise, the ₹36.9M of "never sold" inventory is *not*
> reported as dead stock: all 8 SKUs launched within 75 days, so the query
> classifies them by time on shelf instead. Reporting them as failures would
> tell the buying team to discount stock they had only just purchased.

---

## 17. Project workflow

```
Business requirements
   └─> ER / data model                documentation/er_diagram.md
        └─> Schema + constraints      database/02, 04
             └─> Data generation      scripts/generate_data.py
                  └─> Validation      database/06  (35 tests)
                       └─> CRUD       sql/01
                            └─> Joins & aggregation      sql/02, 03
                                 └─> Advanced SQL        sql/04, 08
                                      └─> Domain analytics    sql/05, 06, 07
                                           └─> Views          sql/09
                                                └─> Indexing + tuning   database/05, sql/10
                                                     └─> Business Q&A   reports/
                                                          └─> Dashboard      dashboard/
                                                               └─> Documentation
```

---

## 18. Installation & setup

### Prerequisites

- **PostgreSQL 13 or later** (developed on 17.2)
- **Python 3.8+** *(optional — only to regenerate data; `03_insert_data.sql` is committed)*

### Install PostgreSQL

| OS | Command |
|---|---|
| Windows | Download from [postgresql.org/download/windows](https://www.postgresql.org/download/windows/), or `winget install PostgreSQL.PostgreSQL.17` |
| macOS | `brew install postgresql@17 && brew services start postgresql@17` |
| Ubuntu/Debian | `sudo apt install postgresql postgresql-client` |

Verify:

```bash
psql --version
```

### No-admin option (portable install)

If you cannot install system-wide, use the official binaries ZIP — this is how
the project was developed and tested:

```bash
curl -o pg.zip https://get.enterprisedb.com/postgresql/postgresql-17.2-1-windows-x64-binaries.zip
```

Extract to a **short path** (e.g. `C:\pg17`) to avoid Windows' 260-character
path limit, then:

**One-time** — create the cluster:

```bash
C:/pg17/pgsql/bin/initdb -D C:/pg17/data -U postgres --auth=trust --encoding=UTF8
```

**Then, each time you reboot** — first CHECK whether the server is already
running, rather than starting it blindly:

```bash
C:/pg17/pgsql/bin/pg_ctl -D C:/pg17/data status
```

If it reports `server is running`, you are done — skip straight to §19. Only if
it reports `no server running` do you need:

```bash
C:/pg17/pgsql/bin/pg_ctl -D C:/pg17/data -o "-p 5433" -l C:/pg17/server.log start
```

> **If you run `start` while the server is already up**, you will see:
> ```
> pg_ctl: another server might be running; trying to start server anyway
> pg_ctl: could not open log file "C:/pg17/server.log": Permission denied
> ```
> This is harmless and needs no action. The *already-running* server holds
> `server.log` open, so the second attempt cannot write to it. Confirm with
> `pg_ctl ... status` and carry on — nothing is broken.

#### ⚠ A portable install does NOT add `psql` to your PATH

Running `psql` straight after this gives:

```
psql : The term 'psql' is not recognized as the name of a cmdlet, function,
script file, or operable program.
```

That is expected — nothing registered `psql` system-wide. Fix it **once per
terminal session** before running anything below:

**PowerShell**

```powershell
$env:Path += ";C:\pg17\pgsql\bin"
```

**Command Prompt**

```
set PATH=%PATH%;C:\pg17\pgsql\bin
```

**Git Bash**

```bash
export PATH="$PATH:/c/pg17/pgsql/bin"
```

To make it permanent on Windows, add `C:\pg17\pgsql\bin` to your user PATH via
*Settings → System → About → Advanced system settings → Environment Variables*.

Alternatively, skip the PATH entirely and call the executable by its full path:

```powershell
C:\pg17\pgsql\bin\psql.exe -U postgres -p 5433 -d sales_analytics -f scripts/run_all.sql
```

**Also add `-p 5433` to every `psql` command below** if you used this route — the
portable instance runs on 5433, not the default 5432.

---

## 19. Running the SQL scripts

### Quick start — full build in two commands

Run from the **project root**.

> **Using the portable install from §18?** Make sure `psql` is on your PATH for
> this session and append `-p 5433` to both commands:
> ```powershell
> $env:Path += ";C:\pg17\pgsql\bin"
> ```

```bash
psql -U postgres -f database/01_create_database.sql
```

```bash
psql -U postgres -d sales_analytics -f scripts/run_all.sql
```

That creates the tables, loads 14,873 rows, installs triggers and indexes,
builds all 14 views, and runs the validation suite. Expected final output:

```
*** ALL VALIDATION CHECKS PASSED - PROJECT IS RELEASABLE ***
```

### Step by step

```bash
psql -U postgres                     -f database/01_create_database.sql
psql -U postgres -d sales_analytics  -f database/02_create_tables.sql
psql -U postgres -d sales_analytics  -f database/03_insert_data.sql
psql -U postgres -d sales_analytics  -f database/04_constraints.sql
psql -U postgres -d sales_analytics  -f database/05_indexes.sql
psql -U postgres -d sales_analytics  -f sql/09_views.sql
psql -U postgres -d sales_analytics  -f database/06_validation.sql
```

### Run the analytics

```bash
psql -U postgres -d sales_analytics -f scripts/run_all_analytics.sql
```

Or individually — for example:

```bash
psql -U postgres -d sales_analytics -f reports/business_questions.sql
```

### Regenerate the dataset (optional)

```bash
python scripts/generate_data.py
```

Rewrites `database/03_insert_data.sql` and the CSVs in `data/`. The seed is
fixed, so output is identical unless the seed is changed.

> **Tip:** add `-v ON_ERROR_STOP=1` to any `psql` command to halt on the first
> error instead of continuing.

---

## 20. Connecting to Power BI / Tableau

### Power BI Desktop

1. **Get Data → PostgreSQL database**
2. Server `localhost:5432` *(or `localhost:5433` for the portable install)*
3. Database `sales_analytics`
4. **Import** mode (the dataset is small; Import is faster than DirectQuery)
5. Select `vw_dashboard_order_fact`, `customer_performance_view`,
   `product_performance_view`, `monthly_sales_view`, `vw_kpi_summary`
6. Create relationships on `customer_id` and `product_id` (many-to-one, single direction)

Requires the **Npgsql** provider — install from
[github.com/npgsql/npgsql/releases](https://github.com/npgsql/npgsql/releases)
if PostgreSQL is missing from the connector list.

### Tableau Desktop

**Connect → To a Server → PostgreSQL**, same credentials, then drag the views
onto the canvas and use an Extract.

### Read-only BI role (recommended)

```sql
CREATE ROLE bi_reader LOGIN PASSWORD 'set-a-strong-password';
GRANT CONNECT ON DATABASE sales_analytics TO bi_reader;
GRANT USAGE ON SCHEMA public TO bi_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO bi_reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO bi_reader;
```

### Without a database

`data/*.csv` contains all five tables exported flat for Excel or Python.

---

## 21. Testing & validation

```bash
psql -U postgres -d sales_analytics -f database/06_validation.sql
```

| Group | Tests | Covers |
|---|---:|---|
| 1 — Structure | 5 | Tables, PKs, FKs, CHECK constraints |
| 2 — Referential integrity | 5 | No orphans; every order has ≥1 line |
| 3 — **Financial reconciliation** | 7 | Header vs lines; cash vs revenue |
| 4 — Business rules | 8 | Chronology, valid enums, no negatives |
| 5 — Uniqueness | 4 | Emails, refs, duplicate lines, NULLs |
| 6 — Reporting layer | 6 | Views agree with base tables |
| 7 — Indexes & triggers | 3 | All present and enabled |

**Current result: 16 aggregate checks · 0 failures.**

`sql/01_crud.sql` additionally proves integrity by *attempting to violate it* —
8 operations that must fail (duplicate email, invalid FK, bad status, negative
quantity, deleting a customer with orders, double `SUCCESS` payment, order
before signup, oversell). All 8 are correctly rejected, then the whole script
`ROLLBACK`s so the dataset is unchanged.

---

## 22. Future enhancements

| # | Enhancement | Value |
|---|---|---|
| 1 | **`dim_date` table** | Fiscal periods, holiday flags, proper star schema |
| 2 | **SCD Type 2 on customers/products** | Preserve history when a customer relocates or a price changes |
| 3 | **Line-level returns** | Currently order-level; blocks partial-return analysis |
| 4 | **Historical `cost_price`** | Makes margin exact for past periods |
| 5 | **Table partitioning** | Range-partition `orders` by `order_date` beyond a few million rows |
| 6 | **Materialised views** | Pre-compute the heaviest aggregates with scheduled refresh |
| 7 | **Predictive analytics** | Churn probability and CLV forecasting (Python + scikit-learn) |
| 8 | **Marketing attribution** | Add campaign/acquisition-cost data for true profit-based CLV |
| 9 | **dbt + CI** | Version-controlled transformations with automated testing |
| 10 | **Multi-currency and tax** | Required for international expansion |

---

## Author's note

This project was built and executed end to end against a live PostgreSQL 17.2
instance. Every query was run; every number was measured. Where results were
inconvenient — a covering index the planner declines to use, inventory that
looks dead but is merely new, two months that cannot support trend conclusions —
that is documented rather than smoothed over.

**Analysis is only as good as its willingness to report what the data actually says.**
