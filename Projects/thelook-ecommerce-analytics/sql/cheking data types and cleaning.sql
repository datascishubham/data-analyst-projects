-- CLEANING FOR EVENTS TABLE
-- =========================

-- Check datatypes
SELECT
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'events'
ORDER BY ordinal_position;


-- Check NULL values
SELECT 
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(user_id IS NULL) AS user_id_null,
  COUNTIF(sequence_number IS NULL) AS sequence_null,
  COUNTIF(session_id IS NULL) AS session_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(ip_address IS NULL) AS ip_address_null,
  COUNTIF(city IS NULL) AS city_null,
  COUNTIF(state IS NULL) AS state_null,
  COUNTIF(postal_code IS NULL) AS postal_code_null,
  COUNTIF(browser IS NULL) AS browser_null,
  COUNTIF(traffic_source IS NULL) AS traffic_source_null,
  COUNTIF(uri IS NULL) AS uri_null,
  COUNTIF(event_type IS NULL) AS event_type_null
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- NULL percentage of user_id
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(user_id IS NULL) AS null_user_id,
  ROUND(
    COUNTIF(user_id IS NULL) / COUNT(*) * 100,
    2
  ) AS null_percentage
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- Check duplicate IDs
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- Check full-row duplicates
WITH duplicate AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY
             user_id,
             sequence_number,
             session_id,
             created_at,
             ip_address,
             city,
             state,
             postal_code,
             browser,
             traffic_source,
             uri,
             event_type
           ORDER BY id
         ) AS ranks
  FROM `bigquery-public-data.thelook_ecommerce.events`
)

SELECT COUNT(*) AS duplicates
FROM duplicate
WHERE ranks > 1;


-- Check invalid values
SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(sequence_number <= 0) AS invalid_sequence,
  COUNTIF(created_at IS NULL) AS null_created_at
FROM `bigquery-public-data.thelook_ecommerce.events`;


-- Check date range
SELECT
  MIN(created_at) AS first_event,
  MAX(created_at) AS last_event
FROM `bigquery-public-data.thelook_ecommerce.events`;

-- CLEANING FOR DISTRIBUTION_CENTERS TABLE
-- =======================================

-- Check datatypes
SELECT
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'distribution_centers'
ORDER BY ordinal_position;


-- Check NULL values
SELECT
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(name IS NULL) AS name_null,
  COUNTIF(latitude IS NULL) AS latitude_null,
  COUNTIF(longitude IS NULL) AS longitude_null,
  COUNTIF(distribution_center_geom IS NULL)
    AS distribution_center_geom_null
FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;


-- Check duplicate IDs
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;


-- Check full-row duplicates
WITH duplicate AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY
             name
           ORDER BY id
         ) AS ranks
  FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`
)

SELECT COUNT(*) AS duplicates
FROM duplicate
WHERE ranks > 1;


-- Check invalid values
SELECT
  COUNTIF(id <= 0) AS invalid_id,

FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;

-- CLEANING FOR INVENTORY_ITEMS TABLE
-- ==================================

-- Check datatypes
SELECT
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'inventory_items'
ORDER BY ordinal_position;


-- Check NULL values
SELECT
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(product_id IS NULL) AS product_id_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(sold_at IS NULL) AS sold_at_null,
  COUNTIF(cost IS NULL) AS cost_null,
  COUNTIF(product_category IS NULL) AS product_category_null,
  COUNTIF(product_name IS NULL) AS product_name_null,
  COUNTIF(product_brand IS NULL) AS product_brand_null,
  COUNTIF(product_retail_price IS NULL)
    AS product_retail_price_null,
  COUNTIF(product_department IS NULL)
    AS product_department_null,
  COUNTIF(product_sku IS NULL) AS product_sku_null,
  COUNTIF(product_distribution_center_id IS NULL)
    AS product_distribution_center_id_null
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- Check duplicate IDs
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- Check full-row duplicates
WITH duplicate AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY
             product_id,
             created_at,
             sold_at,
             product_name,
             product_brand,
             product_department,
             product_sku,
             product_distribution_center_id
           ORDER BY id
         ) AS ranks
  FROM `bigquery-public-data.thelook_ecommerce.inventory_items`
)

SELECT COUNT(*) AS duplicates
FROM duplicate
WHERE ranks > 1;


-- Check invalid values
SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(product_id <= 0) AS invalid_product_id,
  COUNTIF(cost < 0) AS negative_cost,
  COUNTIF(product_retail_price < 0)
    AS negative_retail_price
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- Check date range
SELECT
  MIN(created_at) AS first_created_at,
  MAX(created_at) AS last_created_at,
  MIN(sold_at) AS first_sold_at,
  MAX(sold_at) AS last_sold_at
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;

-- CLEANING FOR PRODUCTS TABLE
-- ===========================

-- Check datatypes
SELECT
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'products'
ORDER BY ordinal_position;


-- Check NULL values
SELECT
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(cost IS NULL) AS cost_null,
  COUNTIF(category IS NULL) AS category_null,
  COUNTIF(name IS NULL) AS name_null,
  COUNTIF(brand IS NULL) AS brand_null,
  COUNTIF(retail_price IS NULL) AS retail_price_null,
  COUNTIF(department IS NULL) AS department_null,
  COUNTIF(sku IS NULL) AS sku_null,
  COUNTIF(distribution_center_id IS NULL)
    AS distribution_center_id_null
FROM `bigquery-public-data.thelook_ecommerce.products`;


-- Check duplicate IDs
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM `bigquery-public-data.thelook_ecommerce.products`;


-- Check duplicate SKU
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT sku) AS unique_skus,
  COUNT(*) - COUNT(DISTINCT sku) AS duplicate_skus
FROM `bigquery-public-data.thelook_ecommerce.products`;


-- Check full-row duplicates
WITH duplicate AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY
             category,
             name,
             brand,
             department,
             sku,
             distribution_center_id
           ORDER BY id
         ) AS ranks
  FROM `bigquery-public-data.thelook_ecommerce.products`
)

SELECT COUNT(*) AS duplicates
FROM duplicate
WHERE ranks > 1;


-- Check invalid values
SELECT
  COUNTIF(id <= 0) AS invalid_id,
FROM `bigquery-public-data.thelook_ecommerce.products`;

-- CLEANING FOR USERS TABLE
-- ========================

-- Check datatypes
SELECT
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'users'
ORDER BY ordinal_position;


-- Check NULL values
SELECT
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(first_name IS NULL) AS first_name_null,
  COUNTIF(last_name IS NULL) AS last_name_null,
  COUNTIF(email IS NULL) AS email_null,
  COUNTIF(age IS NULL) AS age_null,
  COUNTIF(gender IS NULL) AS gender_null,
  COUNTIF(state IS NULL) AS state_null,
  COUNTIF(street_address IS NULL) AS street_address_null,
  COUNTIF(postal_code IS NULL) AS postal_code_null,
  COUNTIF(city IS NULL) AS city_null,
  COUNTIF(country IS NULL) AS country_null,
  COUNTIF(latitude IS NULL) AS latitude_null,
  COUNTIF(longitude IS NULL) AS longitude_null,
  COUNTIF(traffic_source IS NULL) AS traffic_source_null,
  COUNTIF(created_at IS NULL) AS created_at_null
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- Check duplicate IDs
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- Check duplicate emails
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT email) AS unique_emails,
  COUNT(*) - COUNT(DISTINCT email) AS duplicate_emails
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- Check invalid values
SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(age < 0 OR age > 120) AS invalid_age,
  COUNTIF(latitude < -90 OR latitude > 90)
    AS invalid_latitude,
  COUNTIF(longitude < -180 OR longitude > 180)
    AS invalid_longitude
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- Check date range
SELECT
  MIN(created_at) AS first_user_created,
  MAX(created_at) AS last_user_created
FROM `bigquery-public-data.thelook_ecommerce.users`;


-- CLEANING FOR ORDER_ITEMS TABLE
-- ==============================

-- Check datatypes
SELECT
  column_name,
  data_type,
  is_nullable
FROM `bigquery-public-data.thelook_ecommerce.INFORMATION_SCHEMA.COLUMNS`
WHERE table_name = 'order_items'
ORDER BY ordinal_position;


-- Check NULL values
SELECT
  COUNTIF(id IS NULL) AS id_null,
  COUNTIF(order_id IS NULL) AS order_id_null,
  COUNTIF(user_id IS NULL) AS user_id_null,
  COUNTIF(product_id IS NULL) AS product_id_null,
  COUNTIF(inventory_item_id IS NULL)
    AS inventory_item_id_null,
  COUNTIF(status IS NULL) AS status_null,
  COUNTIF(created_at IS NULL) AS created_at_null,
  COUNTIF(shipped_at IS NULL) AS shipped_at_null,
  COUNTIF(delivered_at IS NULL) AS delivered_at_null,
  COUNTIF(returned_at IS NULL) AS returned_at_null,
  COUNTIF(sale_price IS NULL) AS sale_price_null
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- Check duplicate IDs
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT id) AS unique_ids,
  COUNT(*) - COUNT(DISTINCT id) AS duplicate_ids
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- Check full-row duplicates
WITH duplicate AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY
             order_id,
             user_id,
             product_id,
             inventory_item_id,
             status,
             created_at,
             shipped_at,
             delivered_at,
             returned_at
           ORDER BY id
         ) AS ranks
  FROM `bigquery-public-data.thelook_ecommerce.order_items`
)

SELECT COUNT(*) AS duplicates
FROM duplicate
WHERE ranks > 1;


-- Check invalid values
SELECT
  COUNTIF(id <= 0) AS invalid_id,
  COUNTIF(order_id <= 0) AS invalid_order_id,
  COUNTIF(user_id <= 0) AS invalid_user_id,
  COUNTIF(product_id <= 0) AS invalid_product_id,
  COUNTIF(sale_price < 0) AS negative_sale_price
FROM `bigquery-public-data.thelook_ecommerce.order_items`;


-- Check date range
SELECT
  MIN(created_at) AS first_order_item,
  MAX(created_at) AS last_order_item
FROM `bigquery-public-data.thelook_ecommerce.order_items`;

