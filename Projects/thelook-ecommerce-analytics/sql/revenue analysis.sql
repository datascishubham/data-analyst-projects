-- ============================================================
--                    REVENUE ANALYSIS
-- ============================================================


-- ============================================================
-- 1. BUSINESS QUESTIONS
-- ============================================================

/*
1. What are the key revenue KPIs, and how is revenue performing
   month-over-month (MoM)?

2. What is the revenue contribution from new vs. repeat customers?

3. Is revenue growth accelerating or decelerating over time?

4. Which products/categories generate the most revenue?

5. Which countries or customer segments contribute the most revenue?

6. What are the monthly/seasonal revenue trends?

7. Are there any periods with unusually high or low revenue?
*/


-- ============================================================
-- 2. REVENUE KPI ANALYSIS
-- ============================================================

SELECT 
    ROUND(SUM(oi.sale_price), 2) AS total_revenue,
    ROUND((SUM(oi.sale_price) - SUM(p.cost)), 2) AS total_profit,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.user_id) AS total_users,
    ROUND(
        SUM(oi.sale_price) / COUNT(DISTINCT o.order_id), 
        2
    ) AS AOV,
    ROUND(
        COUNT(CASE WHEN o.status = 'Cancelled' THEN o.order_id END)
        / COUNT(DISTINCT o.order_id) * 100,
        2
    ) AS cancellation_rate

FROM `bigquery-public-data.thelook_ecommerce.orders` AS o

JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    ON o.order_id = oi.order_id

JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
    ON oi.product_id = p.id;


-- ============================================================
-- 3. MONTHLY REVENUE & MoM GROWTH ANALYSIS
-- ============================================================

WITH monthly_revenue AS (

    SELECT
        FORMAT_DATE('%Y-%m', DATE(o.created_at)) AS year_month,
        SUM(oi.sale_price) AS revenue

    FROM `bigquery-public-data.thelook_ecommerce.orders` AS o

    JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
        ON o.order_id = oi.order_id

    GROUP BY year_month
)

SELECT
    year_month,
    ROUND(revenue, 2) AS revenue,

    LAG(revenue) OVER (
        ORDER BY year_month
    ) AS previous_month_revenue,

    ROUND(
        (
            revenue 
            - LAG(revenue) OVER (ORDER BY year_month)
        )
        / LAG(revenue) OVER (ORDER BY year_month) * 100,
        2
    ) AS mom_growth_percentage

FROM monthly_revenue

ORDER BY year_month;


-- ============================================================
-- 4. MONTHLY REVENUE TREND BY CALENDAR MONTH
-- ============================================================

WITH monthly_revenue AS (

    SELECT
        EXTRACT(MONTH FROM o.created_at) AS month,
        SUM(oi.sale_price) AS revenue

    FROM `bigquery-public-data.thelook_ecommerce.orders` AS o

    JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
        ON o.order_id = oi.order_id

    GROUP BY month
)

SELECT
    month,
    ROUND(revenue, 2) AS revenue,

    LAG(revenue) OVER (
        ORDER BY month
    ) AS previous_month_revenue,

    ROUND(
        (
            revenue 
            - LAG(revenue) OVER (ORDER BY month)
        )
        / LAG(revenue) OVER (ORDER BY month) * 100,
        2
    ) AS mom_growth_percentage

FROM monthly_revenue

ORDER BY month;


-- ============================================================
-- 5. TOP 10 PRODUCTS BY REVENUE WITHIN EACH CATEGORY
-- ============================================================

WITH product_revenue AS (

    SELECT
        p.category,
        p.name,
        SUM(oi.sale_price) AS revenue,

        RANK() OVER (
            PARTITION BY p.category
            ORDER BY SUM(oi.sale_price) DESC
        ) AS rank

    FROM `bigquery-public-data.thelook_ecommerce.order_items` AS oi

    JOIN `bigquery-public-data.thelook_ecommerce.products` AS p
        ON oi.product_id = p.id

    GROUP BY
        p.category,
        p.name
)

SELECT
    category,
    name,
    ROUND(revenue, 2) AS revenue,
    rank

FROM product_revenue

WHERE rank <= 10

ORDER BY
    category,
    rank;


-- ============================================================
-- 6. TOP 10 COUNTRIES BY REVENUE
-- ============================================================

SELECT
    u.country,
    ROUND(SUM(oi.sale_price), 2) AS revenue

FROM `bigquery-public-data.thelook_ecommerce.users` AS u

JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
    ON u.id = o.user_id

JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    ON o.order_id = oi.order_id

GROUP BY
    u.country

ORDER BY
    revenue DESC

LIMIT 10;


-- ============================================================
-- 7. NEW VS. REPEAT CUSTOMER ANALYSIS
-- ============================================================

WITH customer_type AS (

    SELECT
        user_id,

        CASE
            WHEN COUNT(DISTINCT order_id) = 1
                THEN 'New Customer'
            ELSE 'Repeat Customer'
        END AS customer_type

    FROM `bigquery-public-data.thelook_ecommerce.orders`

    GROUP BY user_id
)

SELECT
    customer_type,
    COUNT(*) AS customers,

    ROUND(
        COUNT(*) 
        / (
            SELECT COUNT(DISTINCT user_id)
            FROM `bigquery-public-data.thelook_ecommerce.orders`
        ) * 100,
        2
    ) AS percentage_of_customers

FROM customer_type

GROUP BY customer_type;


-- ============================================================
-- 8. TOP 20 CUSTOMERS BY REVENUE
-- ============================================================

SELECT
    u.id,
    u.first_name,

    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(SUM(oi.sale_price), 2) AS revenue

FROM `bigquery-public-data.thelook_ecommerce.users` AS u

JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
    ON u.id = o.user_id

JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    ON o.order_id = oi.order_id

GROUP BY
    u.id,
    u.first_name

ORDER BY
    revenue DESC

LIMIT 20;