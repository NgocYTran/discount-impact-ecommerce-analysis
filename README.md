# Do Discounts Pay Off? Impact of Discounts on Customer Behavior & Revenue

![Excel](https://img.shields.io/badge/Excel-EDA-217346?logo=microsoftexcel&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Analysis-4479A1?logo=mysql&logoColor=white)
![Tableau](https://img.shields.io/badge/Tableau-Dashboard-E97627?logo=tableau&logoColor=white)

An end-to-end analysis of **17,049 orders from 5,000 customers** on a Turkish e-commerce platform (Jan 2023 – Mar 2024). The question: do discounts get customers to buy more, or do they just lower the price of orders that would have happened anyway?

> **TL;DR:** Discounts mostly go to orders that are already large, and they don't change basket size, browsing behavior, or how new vs. returning customers buy. They work as a **price cut**, not a **growth lever**, costing **TRY 1.19M (5.18%)** in revenue.

![Dashboard](image/Impact%20of%20Discounts%20on%20Customer%20Behavior%20Revenue.png)

---

## Table of Contents
- [Business Problem](#business-problem)
- [Dataset](#dataset)
- [Tools & Workflow](#tools--workflow)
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
- **Size:** 17,049 orders · 5,000 customers · 20 columns
- **Period:** January 1, 2023 – March 25, 2024
- **Currency:** Turkish Lira (TRY)

Version 2 records multiple orders per customer over time, so it supports analysis of **repeat purchasing** and **discount usage across transactions**.

| Category | Columns |
|---|---|
| Order | `Order_ID`, `Date`, `Product_Category`, `Unit_Price`, `Quantity` |
| Pricing | `Discount_Amount`, `Is_Discount`, `Total_Amount_Before_Discount`, `Total_Amount_After_Discount` |
| Customer | `Customer_ID`, `Age`, `Gender`, `City`, `Is_Returning_Customer` |
| Engagement | `Session_Duration_Minutes`, `Pages_Viewed`, `Device_Type` |
| Fulfillment | `Payment_Method`, `Delivery_Time_Days`, `Customer_Rating` |

## Tools & Workflow

```
Raw CSV ──► Excel (EDA) ──► SQL (business metrics) ──► Tableau (dashboard) ──► Insights
```

| Step | Tool | What was done |
|---|---|---|
| 1. Exploratory analysis | **Excel** | Descriptive statistics, distributions, outlier checks, and pivot tables comparing discounted vs. non-discounted orders |
| 2. Metric calculation | **SQL** | 10 queries covering revenue, AOV, discount share, basket size, customer segments, and category revenue |
| 3. Visualization | **Tableau** | KPI dashboard comparing order value, revenue share, and discount rate by segment |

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

Discounted orders start out slightly larger, then end up **about TRY 160 below** non-discounted orders after the discount.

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
│   └── discounted_dataset.csv          # Cleaned order-level dataset (17,049 rows)
├── eda/
│   └── eda_analysis.xlsx               # Excel EDA: descriptive stats & pivot tables
├── sql/
│   └── customer_behavior_analysis.sql  # 10 business-question SQL queries
├── tableau/
│   └── Impact of Discounts on Customer Behavior and Revenue.twbx
├── image/
│   └── Impact of Discounts on Customer Behavior Revenue.png   # Dashboard preview
└── README.md
```

## Limitations & Next Steps
- **Observational data:** discounts weren't randomly assigned, so the results show correlation, not causation.
- **No cost or margin data:** the analysis measures revenue only, not profitability.
- **Next steps:** analyze repeat-purchase rates after a discounted order, run statistical significance tests (e.g., t-tests on AOV and basket size), and break down discount effectiveness by product category and device type.
