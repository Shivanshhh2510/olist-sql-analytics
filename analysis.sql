-- OLIST E-COMMERCE SQL ANALYTICS PROJECT

-- (DATA SANITY CHECKS)

SELECT COUNT(*) FROM dim_customers;
SELECT COUNT(*) FROM dim_products;
SELECT COUNT(*) FROM fact_orders;
SELECT COUNT(*) FROM fact_order_items;

-- SECTION A: REVENUE & CORE KPIs
-- A1. Total Revenue
SELECT
    ROUND(SUM(price), 2) AS total_revenue
FROM fact_order_items;

-- A2. Revenue by Product Category
SELECT
    dp.product_category,
    ROUND(SUM(foi.price), 2) AS category_revenue
FROM fact_order_items foi
JOIN dim_products dp
    ON foi.product_id = dp.product_id
GROUP BY dp.product_category
ORDER BY category_revenue DESC;

-- A3. Average Order Value (AOV)
SELECT
    ROUND(SUM(foi.price) / COUNT(DISTINCT fo.order_id), 2) AS average_order_value
FROM fact_order_items foi
JOIN fact_orders fo
    ON foi.order_id = fo.order_id;

-- SECTION B: CUSTOMER RANKING
-- B1. Top Customers by Total Revenue (Global Ranking)
SELECT
    customer_id,
    total_revenue,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM (
    SELECT
        fo.customer_id,
        SUM(foi.price) AS total_revenue
    FROM fact_order_items foi
    JOIN fact_orders fo
        ON foi.order_id = fo.order_id
    GROUP BY fo.customer_id
) AS customer_revenue;

-- B2. Top Customers by Revenue per State
SELECT
    customer_state,
    customer_id,
    total_revenue,
    RANK() OVER (
        PARTITION BY customer_state
        ORDER BY total_revenue DESC
    ) AS state_rank
FROM (
    SELECT
        dc.customer_state,
        fo.customer_id,
        SUM(foi.price) AS total_revenue
    FROM fact_order_items foi
    JOIN fact_orders fo
        ON foi.order_id = fo.order_id
    JOIN dim_customers dc
        ON fo.customer_id = dc.customer_id
    GROUP BY dc.customer_state, fo.customer_id
) AS state_customer_revenue
ORDER BY customer_state, state_rank;

-- B3. Top 3 Customers per State by Revenue
WITH ranked_customers AS (
    SELECT
        dc.customer_state,
        fo.customer_id,
        SUM(foi.price) AS total_revenue,
        RANK() OVER (
            PARTITION BY dc.customer_state
            ORDER BY SUM(foi.price) DESC
        ) AS state_rank
    FROM fact_order_items foi
    JOIN fact_orders fo
        ON foi.order_id = fo.order_id
    JOIN dim_customers dc
        ON fo.customer_id = dc.customer_id
    GROUP BY dc.customer_state, fo.customer_id
)
SELECT
    customer_state,
    customer_id,
    total_revenue,
    state_rank
FROM ranked_customers
WHERE state_rank <= 3
ORDER BY customer_state, state_rank;

-- SECTION C: CUSTOMER SPEND TRENDS
-- C1. Customer Order-Level Revenue Over Time
SELECT
    fo.customer_id,
    DATE(fo.order_purchase_timestamp) AS order_date,
    SUM(foi.price) AS order_revenue
FROM fact_order_items foi
JOIN fact_orders fo
    ON foi.order_id = fo.order_id
GROUP BY
    fo.customer_id,
    DATE(fo.order_purchase_timestamp)
ORDER BY
    fo.customer_id,
    order_date;

-- C2. Revenue Change Compared to Previous Purchase
SELECT
    customer_id,
    order_date,
    order_revenue,
    LAG(order_revenue) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
    ) AS previous_order_revenue,
    order_revenue
      - LAG(order_revenue) OVER (
            PARTITION BY customer_id
            ORDER BY order_date
        ) AS revenue_change
FROM (
    SELECT
        fo.customer_id,
        DATE(fo.order_purchase_timestamp) AS order_date,
        SUM(foi.price) AS order_revenue
    FROM fact_order_items foi
    JOIN fact_orders fo
        ON foi.order_id = fo.order_id
    GROUP BY
        fo.customer_id,
        DATE(fo.order_purchase_timestamp)
) AS customer_orders
ORDER BY
    customer_id,
    order_date;

-- C3. Customer Lifetime Value (Running Total)
SELECT
    customer_id,
    order_date,
    order_revenue,
    SUM(order_revenue) OVER (
        PARTITION BY customer_id
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS lifetime_value
FROM (
    SELECT
        fo.customer_id,
        DATE(fo.order_purchase_timestamp) AS order_date,
        SUM(foi.price) AS order_revenue
    FROM fact_order_items foi
    JOIN fact_orders fo
        ON foi.order_id = fo.order_id
    GROUP BY
        fo.customer_id,
        DATE(fo.order_purchase_timestamp)
) AS customer_orders
ORDER BY
    customer_id,
    order_date;

-- SECTION D: RETENTION & REPEAT BUYERS
-- D1. Repeat Buyers
SELECT
    fo.customer_id,
    COUNT(DISTINCT fo.order_id) AS total_orders
FROM fact_orders fo
GROUP BY fo.customer_id
HAVING COUNT(DISTINCT fo.order_id) > 1
ORDER BY total_orders DESC;

-- D1. Repeat Buyers (Using customer_unique_id)
SELECT
    dc.customer_unique_id,
    COUNT(DISTINCT fo.order_id) AS total_orders
FROM fact_orders fo
JOIN dim_customers dc
    ON fo.customer_id = dc.customer_id
GROUP BY dc.customer_unique_id
HAVING COUNT(DISTINCT fo.order_id) > 1
ORDER BY total_orders DESC;

-- D2. Time Between Purchases (Days)
SELECT
    customer_unique_id,
    order_date,
    previous_order_date,
    DATEDIFF(order_date, previous_order_date) AS days_between_orders
FROM (
    SELECT
        dc.customer_unique_id,
        DATE(fo.order_purchase_timestamp) AS order_date,
        LAG(DATE(fo.order_purchase_timestamp)) OVER (
            PARTITION BY dc.customer_unique_id
            ORDER BY DATE(fo.order_purchase_timestamp)
        ) AS previous_order_date
    FROM fact_orders fo
    JOIN dim_customers dc
        ON fo.customer_id = dc.customer_id
) AS ordered_purchases
WHERE previous_order_date IS NOT NULL
ORDER BY customer_unique_id, order_date;

-- D3. Average Time Between Purchases (per customer)
SELECT
    customer_unique_id,
    ROUND(AVG(days_between_orders), 2) AS avg_days_between_orders
FROM (
    SELECT
        dc.customer_unique_id,
        DATEDIFF(
            DATE(fo.order_purchase_timestamp),
            LAG(DATE(fo.order_purchase_timestamp)) OVER (
                PARTITION BY dc.customer_unique_id
                ORDER BY DATE(fo.order_purchase_timestamp)
            )
        ) AS days_between_orders
    FROM fact_orders fo
    JOIN dim_customers dc
        ON fo.customer_id = dc.customer_id
) AS purchase_gaps
WHERE days_between_orders IS NOT NULL
GROUP BY customer_unique_id
ORDER BY avg_days_between_orders;

-- SECTION E: COHORT ANALYSIS (RETENTION)
-- E1. Identify First Purchase Month (Customer Cohorts)
SELECT
    dc.customer_unique_id,
    DATE_FORMAT(MIN(fo.order_purchase_timestamp), '%Y-%m-01') AS cohort_month
FROM fact_orders fo
JOIN dim_customers dc
    ON fo.customer_id = dc.customer_id
GROUP BY dc.customer_unique_id;

-- E2. Customer Activity by Cohort and Months Since First Purchase
SELECT
    cohorts.cohort_month,
    TIMESTAMPDIFF(
        MONTH,
        cohorts.cohort_month,
        DATE_FORMAT(fo.order_purchase_timestamp, '%Y-%m-01')
    ) AS months_since_first_purchase,
    COUNT(DISTINCT cohorts.customer_unique_id) AS active_customers
FROM fact_orders fo
JOIN dim_customers dc
    ON fo.customer_id = dc.customer_id
JOIN (
    SELECT
        dc.customer_unique_id,
        DATE_FORMAT(MIN(fo.order_purchase_timestamp), '%Y-%m-01') AS cohort_month
    FROM fact_orders fo
    JOIN dim_customers dc
        ON fo.customer_id = dc.customer_id
    GROUP BY dc.customer_unique_id
) AS cohorts
    ON dc.customer_unique_id = cohorts.customer_unique_id
GROUP BY
    cohorts.cohort_month,
    months_since_first_purchase
ORDER BY
    cohorts.cohort_month,
    months_since_first_purchase;
    

