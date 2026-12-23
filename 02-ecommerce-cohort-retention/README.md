# E-Commerce Customer Retention & Cohort Analysis

## Overview
This project analyzes customer retention, purchase frequency, and revenue durability using real-world transactional data from a UK-based non-store online retailer. Rather than focusing on surface-level revenue totals, the analysis isolates **monthly acquisition cohorts**, compares **repeat buyers vs. one-time buyers**, and quantifies early-stage churn and customer lifetime revenue concentration.

## Dataset Source
* **Dataset:** Online Retail Dataset (UCI Machine Learning Repository, ID 352)
* **Original Citation:** Chen, D. (2015). *Online Retail* [Dataset]. UCI Machine Learning Repository. https://doi.org/10.24432/C5BW33
* **Public Mirror Used:** [Databricks Spark Definitive Guide — `online-retail-dataset.csv`](https://raw.githubusercontent.com/databricks/Spark-The-Definitive-Guide/4ba5601eb9b9aed1d01ab79775e3af228216ff6f/data/retail-data/all/online-retail-dataset.csv)
* **Coverage:** December 1, 2010 – December 9, 2011 (541,909 raw line-item transactions across 4,372 identified customers).

## Initial Data Profile (Raw Ingestion)
During initial profiling of `online_retail.csv`, several real-world data quality issues were identified and will be addressed in the SQL transformation layer:
* **Total Raw Rows:** 541,909
* **Missing `CustomerID`:** 135,080 rows (24.9% of line items lack customer attribution and must be excluded from cohort tracking)
* **Cancellations (`InvoiceNo` starting with `C`):** 9,288 credit/return lines
* **Non-positive Quantities (`Quantity <= 0`):** 10,624 rows
* **Non-positive Unit Prices (`UnitPrice <= 0`):** 2,517 rows

## Planned Analytical Scope (Work in Progress)
1. **SQL Data Cleaning & Modeling:** Filter valid completed orders, normalize invoice timestamps to monthly cohort periods, and compute order-level and customer-level aggregates using CTEs and window functions.
2. **Monthly Cohort Retention Matrix:** Track Month-0 through Month-12 retention rates and active customer decay curves.
3. **Repeat vs. One-Time Buyer Economics:** Quantify revenue share, AOV, and order frequency across customer tenure segments.
4. **Executive Excel Workbook & Visuals:** Build a structured Excel model with dynamic formulas, native charts, and a high-resolution retention chart.
