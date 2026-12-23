-- ============================================================================
-- Project 02: E-Commerce Customer Retention & Cohort Analysis
-- Dataset: UCI Online Retail (541,909 raw line items, Dec 2010 - Dec 2011)
-- Engine: SQLite / Standard Analytical SQL (CTEs, Aggregations, Window Functions)
-- ============================================================================

-- 1. Clean line-item transactions and standardize invoice dates
DROP VIEW IF EXISTS v_clean_transactions;
CREATE VIEW v_clean_transactions AS
WITH parsed_raw AS (
    SELECT
        TRIM(InvoiceNo) AS invoice_no,
        TRIM(StockCode) AS stock_code,
        TRIM(Description) AS description,
        CAST(Quantity AS INTEGER) AS quantity,
        CAST(UnitPrice AS REAL) AS unit_price,
        TRIM(CustomerID) AS customer_id,
        TRIM(Country) AS country,
        TRIM(InvoiceDate) AS raw_date,
        -- Parse M/D/YYYY H:MM into YYYY-MM
        SUBSTR(
            TRIM(InvoiceDate),
            INSTR(TRIM(InvoiceDate), '/') + INSTR(SUBSTR(TRIM(InvoiceDate), INSTR(TRIM(InvoiceDate), '/') + 1), '/') + 1,
            4
        ) AS inv_year,
        PRINTF('%02d', CAST(SUBSTR(TRIM(InvoiceDate), 1, INSTR(TRIM(InvoiceDate), '/') - 1) AS INTEGER)) AS inv_month
    FROM raw_online_retail
    WHERE CustomerID IS NOT NULL
      AND TRIM(CustomerID) != ''
      AND TRIM(InvoiceNo) NOT LIKE 'C%'
      AND CAST(Quantity AS INTEGER) > 0
      AND CAST(UnitPrice AS REAL) > 0
)
SELECT
    invoice_no,
    stock_code,
    description,
    quantity,
    unit_price,
    ROUND(quantity * unit_price, 2) AS line_revenue,
    customer_id,
    country,
    raw_date,
    inv_year || '-' || inv_month AS order_month,
    (CAST(inv_year AS INTEGER) * 12 + CAST(inv_month AS INTEGER)) AS month_seq
FROM parsed_raw;

-- 2. Order-level summary with customer first-purchase cohort via window function
DROP VIEW IF EXISTS v_customer_orders;
CREATE VIEW v_customer_orders AS
WITH order_agg AS (
    SELECT
        invoice_no,
        customer_id,
        MIN(country) AS country,
        order_month,
        month_seq,
        ROUND(SUM(line_revenue), 2) AS order_revenue,
        SUM(quantity) AS total_units,
        COUNT(DISTINCT stock_code) AS distinct_skus
    FROM v_clean_transactions
    GROUP BY invoice_no, customer_id, order_month, month_seq
)
SELECT
    invoice_no,
    customer_id,
    country,
    order_month,
    month_seq,
    MIN(order_month) OVER (PARTITION BY customer_id) AS cohort_month,
    MIN(month_seq) OVER (PARTITION BY customer_id) AS cohort_seq,
    month_seq - MIN(month_seq) OVER (PARTITION BY customer_id) AS cohort_index,
    order_revenue,
    total_units,
    distinct_skus
FROM order_agg;

-- 3. Monthly Cohort Retention Matrix (Month 0 to Month 12)
DROP VIEW IF EXISTS v_cohort_retention;
CREATE VIEW v_cohort_retention AS
WITH cohort_activity AS (
    SELECT
        cohort_month,
        cohort_index,
        COUNT(DISTINCT customer_id) AS active_customers,
        ROUND(SUM(order_revenue), 2) AS cohort_revenue,
        COUNT(DISTINCT invoice_no) AS total_orders
    FROM v_customer_orders
    WHERE cohort_month <= '2011-11' -- Exclude partial Dec 2011 acquisition month (ends Dec 9)
    GROUP BY cohort_month, cohort_index
),
cohort_sizes AS (
    SELECT
        cohort_month,
        active_customers AS cohort_size
    FROM cohort_activity
    WHERE cohort_index = 0
)
SELECT
    ca.cohort_month,
    cs.cohort_size,
    ca.cohort_index,
    ca.active_customers,
    ROUND(100.0 * ca.active_customers / cs.cohort_size, 1) AS retention_pct,
    ca.total_orders,
    ca.cohort_revenue
FROM cohort_activity ca
JOIN cohort_sizes cs ON ca.cohort_month = cs.cohort_month
ORDER BY ca.cohort_month, ca.cohort_index;

-- 4. Repeat vs. One-Time Buyer Economics
DROP VIEW IF EXISTS v_buyer_segments;
CREATE VIEW v_buyer_segments AS
WITH customer_metrics AS (
    SELECT
        customer_id,
        MIN(cohort_month) AS cohort_month,
        COUNT(DISTINCT invoice_no) AS order_count,
        ROUND(SUM(order_revenue), 2) AS lifetime_revenue,
        ROUND(AVG(order_revenue), 2) AS avg_order_value,
        SUM(total_units) AS total_units
    FROM v_customer_orders
    GROUP BY customer_id
),
segmented AS (
    SELECT
        *,
        CASE
            WHEN order_count = 1 THEN '1. One-Time Buyer (1 order)'
            WHEN order_count BETWEEN 2 AND 3 THEN '2. Repeat Buyer (2-3 orders)'
            WHEN order_count BETWEEN 4 AND 9 THEN '3. Loyal Buyer (4-9 orders)'
            ELSE '4. VIP / Wholesale (10+ orders)'
        END AS buyer_segment
    FROM customer_metrics
)
SELECT
    buyer_segment,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_customers,
    SUM(order_count) AS total_orders,
    ROUND(SUM(lifetime_revenue), 2) AS total_revenue,
    ROUND(100.0 * SUM(lifetime_revenue) / SUM(SUM(lifetime_revenue)) OVER (), 1) AS pct_revenue,
    ROUND(AVG(lifetime_revenue), 2) AS avg_ltv_revenue,
    ROUND(SUM(lifetime_revenue) / SUM(order_count), 2) AS avg_order_value
FROM segmented
GROUP BY buyer_segment
ORDER BY buyer_segment;

-- 5. Top Markets: Repeat Rate & Revenue per Customer
DROP VIEW IF EXISTS v_market_retention;
CREATE VIEW v_market_retention AS
WITH cust_country AS (
    SELECT
        customer_id,
        MIN(country) AS country,
        COUNT(DISTINCT invoice_no) AS order_count,
        ROUND(SUM(order_revenue), 2) AS lifetime_revenue
    FROM v_customer_orders
    GROUP BY customer_id
)
SELECT
    country,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS repeat_rate_pct,
    SUM(order_count) AS total_orders,
    ROUND(SUM(lifetime_revenue), 2) AS total_revenue,
    ROUND(AVG(lifetime_revenue), 2) AS avg_revenue_per_customer
FROM cust_country
GROUP BY country
HAVING COUNT(*) >= 15
ORDER BY total_revenue DESC;
