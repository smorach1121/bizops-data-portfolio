# E-Commerce Customer Retention & Cohort Analysis

## Executive Summary
An end-to-end Business Operations and Customer Analytics case study examining **customer retention, repeat-purchase economics, and revenue concentration** across **541,909 raw transactions** from a UK-based non-store online retailer (December 2010 – December 2011).

After SQL data cleaning and customer-level normalization (**397,884 valid line items**, **18,532 completed orders**, **4,338 identified customers**, **£8,911,407.90 net revenue**), two structural dynamics stand out:
1. **Severe Month-1 Churn:** Across all 12 full monthly acquisition cohorts (`2010-12` to `2011-11`), average retention drops to **20.6%** in Month 1 (**79.4%** first-month drop-off) before stabilizing between **22.1%** and **27.8%** in Months 2–10.
2. **Extreme Pareto Revenue Concentration:** Just **391 VIP / Wholesale customers (9.0% of the base)** placed 10+ orders and generated **£4,567,982.88 (51.3% of total revenue)**, whereas **1,493 one-time buyers (34.4% of the base)** contributed only **£616,311.73 (6.9% of revenue)**.

![Customer Retention and Revenue Concentration Overview](./charts/cohort_retention_overview.png)

## Dataset Source & Cleaning Methodology
* **Source:** Online Retail Dataset — UCI Machine Learning Repository (ID 352), Chen, D. (2015), `https://doi.org/10.24432/C5BW33`
* **Public Mirror:** [Databricks Spark Definitive Guide (`online-retail-dataset.csv`)](https://raw.githubusercontent.com/databricks/Spark-The-Definitive-Guide/4ba5601eb9b9aed1d01ab79775e3af228216ff6f/data/retail-data/all/online-retail-dataset.csv)
* **SQL Transformation Pipeline ([`cohort_retention_model.sql`](./cohort_retention_model.sql)):**
  * Excluded **135,080** anonymous line items missing `CustomerID` (24.9% of raw rows).
  * Removed **9,288** credit/cancellation invoices (`InvoiceNo` starting with `C`), **10,624** non-positive quantity rows, and **2,517** non-positive unit price rows.
  * Standardized `InvoiceDate` strings into monthly periods (`YYYY-MM`) and assigned each customer's acquisition cohort (`MIN(order_month) OVER (PARTITION BY customer_id)`).
  * Excluded partial December 2011 acquisitions (`2011-12`, which ends Dec 9) from cohort retention averages to avoid artificial truncation bias.

## Key Analytical Findings

### 1. Repeat vs. One-Time Buyer Economics
| Buyer Segment | Customers | % of Customers | Total Orders | Total Revenue (£) | % of Revenue | Avg LTV (£) | Avg Order Value (£) |
|---|---:|---:|---:|---:|---:|---:|---:|
| **1. One-Time Buyer (1 order)** | 1,493 | 34.4% | 1,493 | £616,311.73 | 6.9% | £412.80 | £412.80 |
| **2. Repeat Buyer (2–3 orders)** | 1,343 | 31.0% | 3,194 | £1,392,251.23 | 15.6% | £1,036.67 | £435.90 |
| **3. Loyal Buyer (4–9 orders)** | 1,111 | 25.6% | 6,191 | £2,334,862.06 | 26.2% | £2,101.59 | £377.14 |
| **4. VIP / Wholesale (10+ orders)** | 391 | 9.0% | 7,654 | £4,567,982.88 | 51.3% | £11,682.82 | £596.81 |
| **Total / Overall** | **4,338** | **100.0%** | **18,532** | **£8,911,407.90** | **100.0%** | **£2,054.27** | **£480.87** |

### 2. Cohort Retention & Seasonality Signals
* **Holiday Cohort Superiority (`2010-12`, n = 885):** Retained **36.6%** of customers in Month 1, **39.8%** in Month 5, and surged to **50.3%** in Month 11 (November 2011 holiday restocking).
* **Spring Acquisition Fragility (`2011-03`, n = 452):** Dropped to **15.0%** retention in Month 1—less than half the Month-1 stickiness of the December 2010 cohort.
* **Retention Plateau:** Customers who survive past Month 2 exhibit durable repeat behavior, maintaining **22.1%–27.8%** active monthly retention through Month 10.

### 3. Geographic Market Retention (Markets with 15+ Customers)
* **United Kingdom** anchors volume (**3,920 customers**, **£7,308,391.55**), with a **65.6%** overall repeat-buyer rate (£1,864.39 avg revenue/customer).
* **Continental European B2B/Wholesale hubs** outperform on repeat rate and per-customer spend: **Belgium (75.0% repeat rate)**, **Switzerland (73.7%, £2,845.06/customer)**, **Germany (72.3%, £2,434.76/customer)**, and **France (67.8%, £2,402.58/customer)**.

## Recommended Risk Mitigation Actions

1. **Close the 24.9% Attribution Gap in Checkout & POS:**
   * *Risk:* 135,080 raw line items (nearly one-quarter of all records) lack a `CustomerID`, blinding retention models and lifecycle marketing.
   * *Action:* Enforce lightweight email/account capture at guest checkout and link wholesale/phone orders to CRM account IDs prior to invoice generation.
2. **Deploy a 30-Day Second-Order Activation Workflow:**
   * *Risk:* 79.4% of newly acquired customers do not purchase in Month 1, and 34.4% never place a second order.
   * *Action:* Trigger automated post-purchase replenishment reminders at Day 14 and Day 25 (with bundle incentives for spring cohorts where M1 retention falls to 15.0%–19.0%).
3. **Establish Proactive VIP Churn Guardrails (Top 9% Revenue Protection):**
   * *Risk:* Losing even 20 of the 391 VIP/Wholesale accounts (~£11,683 avg LTV each) erases over £230K in annual revenue.
   * *Action:* Track days-since-last-order per VIP account in SQL/CRM and trigger an account-manager outreach alert whenever a VIP exceeds 1.5x their historical reorder interval.
4. **Replicate European Wholesale Onboarding in the UK:**
   * *Risk:* UK repeat rate (65.6%) trails Germany (72.3%), Switzerland (73.7%), and Belgium (75.0%).
   * *Action:* Segment UK one-time buyers by initial basket size and offer tiered wholesale/volume pricing on their second order to convert high-AOV one-time buyers into recurring accounts.

## Repository Artifacts
* [`cohort_retention_model.sql`](./cohort_retention_model.sql) — Analytical SQL pipeline (CTEs, window functions, cohort matrix, buyer segments, and market retention views).
* [`cohort_retention_analysis.xlsx`](./cohort_retention_analysis.xlsx) — Executive Excel workbook with formal `Table` objects, dynamic formulas, and native charts.
* [`charts/cohort_retention_overview.png`](./charts/cohort_retention_overview.png) — High-resolution 2-panel visualization of segment revenue concentration and cohort retention curves.
