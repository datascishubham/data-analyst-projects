-- ============================================================
--                  CUSTOMER ANALYSIS
-- ============================================================


-- ============================================================
-- 1. CUSTOMER PROFILE & RFM SEGMENTATION
-- ============================================================

CREATE OR REPLACE VIEW 
`project-ad67d453-82e2-4e49-95e.ecommerce.customers` AS

WITH customer_profile AS (

  SELECT
    u.id,
    u.first_name,
    u.last_name,

    MIN(o.created_at) AS first_purchase,
    MAX(o.created_at) AS last_purchase,

    SUM(oi.sale_price) AS monetary,

    COUNT(DISTINCT o.order_id) AS frequency

  FROM `bigquery-public-data.thelook_ecommerce.users` AS u

  JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
    ON u.id = o.user_id

  JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    ON o.order_id = oi.order_id

  WHERE oi.status NOT IN ('Cancelled', 'Returned')

  GROUP BY
    u.id,
    u.first_name,
    u.last_name
),

customer_recency AS (

  SELECT
    *,
    
    DATE_DIFF(
      DATE_ADD(
        (
          SELECT MAX(DATE(created_at))
          FROM `bigquery-public-data.thelook_ecommerce.orders`
        ),
        INTERVAL 1 DAY
      ),
      DATE(last_purchase),
      DAY
    ) AS recency

  FROM customer_profile
),

rfm_scores AS (

  SELECT
    *,

    NTILE(5) OVER (
      ORDER BY recency DESC
    ) AS r_score,

    LEAST(frequency, 5) AS f_score,

    NTILE(5) OVER (
      ORDER BY monetary ASC
    ) AS m_score

  FROM customer_recency
)

SELECT
  *,
  
  CONCAT(
    CAST(r_score AS STRING),
    CAST(f_score AS STRING),
    CAST(m_score AS STRING)
  ) AS rfm,

  CASE

    WHEN r_score >= 4 AND f_score >= 4
      THEN 'Champion'

    WHEN r_score = 3 AND f_score >= 4
      THEN 'Loyal'

    WHEN r_score >= 4 AND f_score IN (2, 3)
      THEN 'Potential Loyalist'

    WHEN r_score >= 4 AND f_score = 1
      THEN 'New Customer'

    WHEN r_score = 3 AND f_score <= 3
      THEN 'Need Attention'

    WHEN r_score <= 2 
         AND f_score >= 4 
         AND m_score >= 4
      THEN 'Cant Lose Them'

    WHEN r_score <= 2 AND f_score >= 3
      THEN 'At Risk'

    ELSE 'Lost'

  END AS segment

FROM rfm_scores;


-- ============================================================
-- 2. CUSTOMER SEGMENT PROFILING
-- ============================================================

SELECT
  segment,

  COUNT(*) AS customers,

  ROUND(
    COUNT(*) /
    (SELECT COUNT(*)
     FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`)
    * 100,
    2
  ) AS pct_customers,

  ROUND(SUM(monetary), 2) AS revenue,

  ROUND(
    SUM(monetary) /
    (SELECT SUM(monetary)
     FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`)
    * 100,
    2
  ) AS pct_revenue,

  ROUND(
    SUM(monetary) / SUM(frequency),
    2
  ) AS aov,

  ROUND(AVG(recency), 2) AS avg_recency,

  ROUND(AVG(frequency), 2) AS avg_frequency,

  ROUND(AVG(monetary), 2) AS avg_monetary

FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`

GROUP BY segment

ORDER BY revenue DESC;


-- ============================================================
-- 3. TRAFFIC SOURCE & CUSTOMER SEGMENT ANALYSIS
-- ============================================================

SELECT
  e.traffic_source,
  c.segment,

  COUNT(*) AS customers,

  ROUND(
    COUNT(*) /
    SUM(COUNT(*)) OVER () * 100,
    2
  ) AS pct_customers,

  ROUND(
    SUM(c.monetary),
    2
  ) AS revenue,

  ROUND(
    SUM(c.monetary) /
    SUM(SUM(c.monetary)) OVER () * 100,
    2
  ) AS pct_revenue

FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers` AS c

JOIN `bigquery-public-data.thelook_ecommerce.events` AS e
  ON c.id = e.user_id

GROUP BY
  e.traffic_source,
  c.segment

ORDER BY
  e.traffic_source,
  c.segment;


-- ============================================================
-- 4. AGE GROUP ANALYSIS
-- ============================================================

WITH age_groups AS (

  SELECT
    u.id AS user_id,
    o.order_id,
    oi.sale_price,

    CASE

      WHEN u.age < 13
        THEN 'Under 13'

      WHEN u.age BETWEEN 13 AND 18
        THEN '13-18'

      WHEN u.age BETWEEN 19 AND 24
        THEN '19-24'

      WHEN u.age BETWEEN 25 AND 35
        THEN '25-35'

      WHEN u.age BETWEEN 36 AND 44
        THEN '36-44'

      ELSE '45+'

    END AS age_group

  FROM `bigquery-public-data.thelook_ecommerce.users` AS u

  JOIN `bigquery-public-data.thelook_ecommerce.orders` AS o
    ON u.id = o.user_id

  JOIN `bigquery-public-data.thelook_ecommerce.order_items` AS oi
    ON o.order_id = oi.order_id

  WHERE oi.status NOT IN ('Cancelled', 'Returned')
)

SELECT
  age_group,

  COUNT(DISTINCT user_id) AS customers,

  ROUND(
    SUM(sale_price),
    2
  ) AS revenue,

  COUNT(DISTINCT order_id) AS orders,

  ROUND(
    SUM(sale_price) /
    COUNT(DISTINCT order_id),
    2
  ) AS aov

FROM age_groups

GROUP BY age_group

ORDER BY revenue DESC;


-- ============================================================
-- 5. TOP 20 CUSTOMERS BY REVENUE
-- ============================================================

SELECT
  c.id,
  c.first_name,
  c.last_name,

  ROUND(c.monetary, 2) AS monetary,

  c.frequency,
  c.recency,
  c.segment,

  u.gender,
  u.state,
  u.country

FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers` AS c

JOIN `bigquery-public-data.thelook_ecommerce.users` AS u
  ON c.id = u.id

ORDER BY
  c.monetary DESC

LIMIT 20;


-- ============================================================
-- 6. PARETO ANALYSIS — 80/20 REVENUE RULE
-- ============================================================

WITH customer_segments AS (

  SELECT
    segment,

    COUNT(*) AS customers,

    ROUND(
      COUNT(*) /
      (
        SELECT COUNT(*)
        FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`
      ) * 100,
      2
    ) AS pct_customers,

    SUM(monetary) AS revenue,

    ROUND(
      SUM(monetary) /
      (
        SELECT SUM(monetary)
        FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`
      ) * 100,
      2
    ) AS pct_revenue,

    SUM(SUM(monetary)) OVER (
      ORDER BY SUM(monetary) DESC
    ) AS cumulative_revenue,

    ROUND(
      SUM(SUM(monetary)) OVER (
        ORDER BY SUM(monetary) DESC
      )
      /
      (
        SELECT SUM(monetary)
        FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`
      ) * 100,
      2
    ) AS pct_cumulative_revenue

  FROM `project-ad67d453-82e2-4e49-95e.ecommerce.customers`

  GROUP BY segment
)

SELECT
  SUM(pct_customers) AS pct_customers_in_80_pct

FROM customer_segments

WHERE pct_cumulative_revenue <= 80;