# Do Discounts Pay Off? Impact of Discounts on Customer Behavior & Revenue
*A discount analysis built in two phases: a business analysis (Excel, SQL, Tableau), then a tested dbt modeling layer on SQL Server.*

![dbt](https://img.shields.io/badge/dbt-Modeling-FF694B?logo=dbt&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927)
![Tableau](https://img.shields.io/badge/Tableau-Dashboard-E97627?logo=tableau&logoColor=white)
![Excel](https://img.shields.io/badge/Excel-EDA-217346?logo=microsoftexcel&logoColor=white)

An end-to-end analysis of **17,049 orders from 5,000 customers** on a Turkish e-commerce platform (Jan 2023 – Mar 2024). The question: do discounts get customers to buy more, or do they just lower the price of orders that would have happened anyway?

> **TL;DR:** Discounts mostly go to orders that are already large, and they don't change basket size, browsing behavior, or how new vs. returning customers buy. They work as a **price cut**, not a **growth lever**, costing **TRY 1.19M (5.18%)** in revenue.

![Dashboard](image/Impact%20of%20Discounts%20on%20Customer%20Behavior%20Revenue.png)

---

## Project Evolution

| Phase | When | What |
|---|---|---|
| **v1: Analysis** | Mar 2026 | Excel EDA, 10 SQL queries and a Tableau dashboard answering the business question |
| **v2: Analytics engineering** | Dec 2026 | Loaded the raw Kaggle file into SQL Server and rebuilt the transformations as a layered dbt project (staging → intermediate → mart), with tests on keys, grain and amounts |

v2 turns one-off queries into models that can be rebuilt, tested and documented.

---

## Table of Contents
- [Business Problem](#business-problem)
- [Dataset](#dataset)
- [Tools & Workflow](#tools--workflow)
- [Data Modeling (dbt)](#data-modeling-dbt)
- [Data Quality & Modeling Decisions](#data-quality--modeling-decisions)
- [Key Metrics](#key-metrics)
- [Key Findings](#key-findings)
- [Recommendations](#recommendations)
- [Repository Structure](#repository-structure)
- [How to Reproduce](#how-to-reproduce)
- [Limitations & Next Steps](#limitations--next-steps)
- [Author](#author)

---

## Business Problem
Businesses use discounts to drive sales, but a discount only pays off if it changes what customers do: they buy more items, spend more per order, or come back more often. If it doesn't, it just gives away margin.

This project asks:
1. Do discounted orders have **larger baskets** or **higher order values**?
2. Do discounts change **engagement** (session length, pages viewed)?
3. Do **new and returning customers** respond to discounts differently?
4. How much revenue do discounts **cost**, and how much do discounted orders **contribute**?

## Dataset
- **Source:** [E-Commerce Customer Behavior & Sales Analysis (Kaggle)](https://www.kaggle.com/datasets/umuttuygurr/e-commerce-customer-behavior-and-sales-analysis-tr), **Version 2**
- **Size:** 17,049 orders · 5,000 customers
- **Period:** January 1, 2023 – March 25, 2024
- **Currency:** Turkish Lira (TRY)

Version 2 records multiple orders per customer over time, so it supports analysis of **repeat purchasing** and **discount usage across transactions**.

**Two versions of the data are used:**
- **v2 (dbt)** reads the **raw Kaggle file**, loaded into SQL Server as `EcommerceDB.raw_data.ecommerce_sales` with text columns. Its amount column is `Total_Amount` (amount after discount). All cleaning and casting happens in dbt.
- **v1 (Excel/Tableau)** uses `data/discounted_dataset.csv`, a cleaned export that splits the amount into `Total_Amount_Before_Discount` and `Total_Amount_After_Discount` and adds `Is_Discount`.

| Category | Columns |
|---|---|
| Order | `Order_ID`, `Date`, `Product_Category`, `Unit_Price`, `Quantity` |
| Pricing | `Discount_Amount`, `Total_Amount` (v1 CSV: `Is_Discount`, `Total_Amount_Before_Discount`, `Total_Amount_After_Discount`) |
| Customer | `Customer_ID`, `Age`, `Gender`, `City`, `Is_Returning_Customer` |
| Engagement | `Session_Duration_Minutes`, `Pages_Viewed`, `Device_Type` |
| Fulfillment | `Payment_Method`, `Delivery_Time_Days`, `Customer_Rating` |

## Tools & Workflow

```
Raw Kaggle CSV ──► SQL Server (raw_data) ──► dbt: staging ──► intermediate ──► mart ──► Tableau ──► Insights
        └──► Excel EDA (v1 exploration)
```

| Step | Tool | What was done |
|---|---|---|
| 1. Exploratory analysis | **Excel** | Descriptive statistics, distributions, outlier checks, and pivot tables comparing discounted vs. non-discounted orders |
| 2. Metric calculation | **SQL** | 10 queries covering revenue, AOV, discount share, basket size, customer segments, and category revenue |
| 3. Data modeling | **dbt + SQL Server** | Layered models that clean and type the raw data, build a customer-level table and a category × discount mart, with tests on keys, grain and amount reconciliation |
| 4. Visualization | **Tableau** | KPI dashboard comparing order value, revenue share, and discount rate by segment |

## Data Modeling (dbt)

```mermaid
flowchart LR
    src[(raw_data.ecommerce_sales)] --> stg[stg_ecommerce_sales]
    stg --> int[int_customer_sales]
    stg --> mart[mart_category_discount_sales]
```

| Layer | Model | Grain | Materialized | Purpose |
|---|---|---|---|---|
| Source | `raw_data.ecommerce_sales` | order | (table) | Raw load, all text columns |
| Staging | `stg_ecommerce_sales` | order | view | snake_case names, `TRIM` on text, blanks → `NULL`, safe casting with `TRY_CONVERT` |
| Intermediate | `int_customer_sales` | customer | view | Orders and revenue per customer |
| Mart | `mart_category_discount_sales` | category × discount status | table | Order count, units per order, AOV before/after discount. Supports Finding #2 |

**Why layered:** staging is the only place that touches raw column names and types, so a change in the source file means a fix in one model. Intermediate and mart models build on clean, typed columns, and each has one stated grain that a test enforces.

**Tests** (`dbt test`):

| Test | Type | What it protects |
|---|---|---|
| `Order_ID` unique + not null (source) | generic | No duplicate or missing orders in the raw load |
| `order_id` unique + not null (staging) | generic | Cleaning didn't create duplicates |
| `customer_id` unique (intermediate) | generic | One row per customer |
| `discount_status` accepted values | generic | Only `discounted`, `full_price`, `unknown` |
| `assert_mart_category_discount_grain` | singular | One row per category × discount status |
| `assert_total_amount_reconciles` | singular (warn) | `Total_Amount = Unit_Price × Quantity − Discount_Amount` within 0.01 TRY |

**Analyses** (`dbt/analyses/`, compiled with `dbt compile`): checks I ran while building the models, kept so the reasoning can be repeated:
- `check_amount_precision.sql`: how many decimals `Total_Amount` really needs
- `compare_category_discount.sql`: discounted vs. full-price orders by category

## Data Quality & Modeling Decisions

| Topic | Decision |
|---|---|
| **Amount precision** | Compared `Total_Amount` cast to `decimal(12,2)` vs. `decimal(12,9)`. <!-- TODO: fill in result, e.g. "N values have more than 2 decimals" --> Staging keeps `decimal(12,6)` so rounding happens only at presentation, not before aggregation. |
| **Amount reconciliation** | Recomputed the paid amount from price, quantity and discount. <!-- TODO: fill in result, e.g. "0 of 17,049 orders differ by more than 0.01 TRY" or "N orders differ; kept as recorded and flagged by the warn test" --> |
| **Blanks and bad values** | Raw columns are text. `NULLIF(…, '')` + `TRY_CONVERT` turns blanks and unparseable values into `NULL` instead of failing the build. |
| **Missing discounts** | Orders with a `NULL` discount are labelled `unknown`, not counted as full price, so they can't inflate the full-price group. |
| **Grain** | Each model has one stated grain (order / customer / category × discount status), enforced by a test. Spot-checked `int_customer_sales` against raw orders for individual customers. |

## Key Metrics

| Metric | Definition | Value |
|---|---|---|
| **Total Revenue** | Sum of order value after discounts | **TRY 21.78M** |
| **Revenue Lost to Discounts** | Sum of all discount amounts | **TRY 1.19M** |
| **Discount Rate** | Discounts ÷ revenue before discounts | **5.18%** |
| **Average Order Value (AOV)** | Revenue after discounts ÷ number of orders | **TRY 1,277** |
| **Revenue Share (Discounted)** | Discounted orders' revenue ÷ total revenue | **35.04%** |

## Key Findings

### 1. Most orders aren't discounted, but discounts are large when they happen
- **62%** of orders (10,572) have no discount; the median and mode discount are both **TRY 0**.
- When a discount is applied, it averages **TRY 183.70**, about **13.5%** off the order.
- Discounted orders (6,477) still make up **35.04% of total revenue**.

### 2. Discounts go to orders that are already large
| | No Discount | Discounted |
|---|---|---|
| Avg. order value **before** discount | TRY 1,338.28 | **TRY 1,361.83** |
| Avg. order value **after** discount | TRY 1,338.28 | **TRY 1,178.13** |

Discounted orders start out slightly larger, then end up **about TRY 160 below** non-discounted orders after the discount. `mart_category_discount_sales` breaks this down by product category.

### 3. Discounts don't change how customers buy
| | No Discount | Discounted |
|---|---|---|
| Avg. items per order | ~3 | ~3 |
| Avg. session duration | 14.5 min | 14.5 min |
| Avg. pages viewed | 9.0 | 9.0 |

Basket size and browsing behavior are **the same** with or without a discount.

### 4. New and returning customers behave the same
- Discount rate: **5.18%** for both new and returning customers.
- Share of orders discounted: **38.2%** (new) vs. **38.0%** (returning).

Discounts aren't aimed at any particular segment, and neither segment responds to them differently.

### Conclusion
Discounts here act as a **price reduction on high-value orders** rather than a tool that increases engagement, basket size, or purchase volume. The business gives up about **5% of revenue** with no measurable change in behavior.

## Recommendations
1. **Retarget discounts toward lower-value orders**, for example with "spend TRY X, get Y% off" thresholds, so discounts push basket size up instead of reducing revenue from orders that were already large.
2. **Use segment-specific offers.** Discounts currently reach new and returning customers equally. Aim them at goals such as converting first-time buyers or winning back lapsed customers.
3. **Test before scaling.** Run A/B tests comparing discount and control groups to measure true incremental revenue before committing more budget.
4. **Track discount ROI by category.** Electronics alone brings in ~48% of revenue (TRY 10.48M); check whether discounts in high-value categories are needed at all.

## Repository Structure
```
discount-impact-ecommerce-analysis/
├── data/
│   └── discounted_dataset.csv            # v1 cleaned order-level dataset (17,049 rows)
├── eda/
│   └── eda_analysis.xlsx                 # v1 Excel EDA: descriptive stats & pivot tables
├── sql/
│   └── customer_behavior_analysis.sql    # v1: 10 business-question SQL queries
├── dbt/                                  # v2 modeling layer
│   ├── dbt_project.yml
│   ├── profiles.example.yml              # connection template (copy to ~/.dbt/profiles.yml)
│   ├── models/
│   │   ├── staging/
│   │   │   ├── _sources.yml
│   │   │   ├── _stg_models.yml
│   │   │   └── stg_ecommerce_sales.sql
│   │   ├── intermediate/
│   │   │   ├── _int_models.yml
│   │   │   └── int_customer_sales.sql
│   │   └── marts/
│   │       ├── _mart_models.yml
│   │       └── mart_category_discount_sales.sql
│   ├── tests/
│   │   ├── assert_mart_category_discount_grain.sql
│   │   └── assert_total_amount_reconciles.sql
│   └── analyses/
│       ├── check_amount_precision.sql
│       └── compare_category_discount.sql
├── tableau/
│   └── Impact of Discounts on Customer Behavior and Revenue.twbx
├── image/
│   └── Impact of Discounts on Customer Behavior Revenue.png   # Dashboard preview
└── README.md
```

## How to Reproduce

**v2: dbt models**
1. Download the dataset (Version 2) from [Kaggle](https://www.kaggle.com/datasets/umuttuygurr/e-commerce-customer-behavior-and-sales-analysis-tr).
2. In SQL Server, create the database `EcommerceDB` and schema `raw_data`, then import the CSV as `raw_data.ecommerce_sales` with text columns (e.g. SSMS → *Import Flat File*).
3. Install dbt for SQL Server (also needs Microsoft ODBC Driver 18):
   ```bash
   pip install dbt-sqlserver
   ```
4. Copy `dbt/profiles.example.yml` to `~/.dbt/profiles.yml` and set your server and login.
5. Build and test:
   ```bash
   cd dbt
   dbt debug        # check the connection
   dbt build        # run models + tests
   dbt docs generate && dbt docs serve   # browse docs and lineage
   ```
   Models are created in the `analytics` schema.

**v1: analysis**
- Open `eda/eda_analysis.xlsx` in Excel.
- Run `sql/customer_behavior_analysis.sql` against the cleaned dataset.
- Open the `.twbx` file in Tableau Desktop or Tableau Public.

## Limitations & Next Steps
- **Observational data:** discounts weren't randomly assigned, so the results show correlation, not causation.
- **No cost or margin data:** the analysis measures revenue only, not profitability.
- **Next steps (analysis):** analyze repeat-purchase rates after a discounted order, run statistical significance tests (e.g., t-tests on AOV and basket size), and break down discount effectiveness by device type.
- **Next steps (dbt):** carry `Date` into staging and add a monthly / cohort mart, build `fct_orders` and `dim_customers`, add source freshness checks, and point the Tableau dashboard at the marts instead of the CSV.