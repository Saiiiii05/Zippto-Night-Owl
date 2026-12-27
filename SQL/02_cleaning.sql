-- ZIPPTO NIGHT OWL
-- 02 - DATA CLEANING AND STANDARDIZATION

CREATE SCHEMA IF NOT EXISTS zippto_clean;


-- 1. Standardize city names, timestamps and remove duplicate records

DROP TABLE IF EXISTS zippto_clean.orders CASCADE;

CREATE TABLE zippto_clean.orders AS
SELECT
    order_id,
    customer_id,
    store_id,
    rider_id,

    CASE
        WHEN LOWER(TRIM(city)) IN ('bangalore', 'bengaluru', 'blr')
            THEN 'Bengaluru'
        WHEN LOWER(TRIM(city)) IN ('mumbai', 'bombay')
            THEN 'Mumbai'
        WHEN LOWER(TRIM(city)) IN ('gurgaon', 'gurugram')
            THEN 'Gurugram'
        WHEN LOWER(TRIM(city)) IN ('hyd', 'hyderabad')
            THEN 'Hyderabad'
        ELSE INITCAP(TRIM(city))
    END AS city,

    CASE
        WHEN created_at LIKE '%Z'
            THEN created_at::TIMESTAMPTZ AT TIME ZONE 'Asia/Kolkata'
        ELSE created_at::TIMESTAMP
    END AS created_at_ist,

    source_system,
    UPPER(TRIM(status)) AS status,
    gmv,
    discount,
    delivery_fee,
    promo_code,
    promised_minutes,
    delivered_minutes,
    COALESCE(is_test, FALSE) AS is_test,

    COUNT(*) AS source_row_count,
    ARRAY_AGG(DISTINCT source_system) AS source_systems,
    ARRAY_AGG(DISTINCT created_at) AS original_timestamps

FROM zippto_raw.orders

GROUP BY
    order_id,
    customer_id,
    store_id,
    rider_id,
    CASE
        WHEN LOWER(TRIM(city)) IN ('bangalore', 'bengaluru', 'blr')
            THEN 'Bengaluru'
        WHEN LOWER(TRIM(city)) IN ('mumbai', 'bombay')
            THEN 'Mumbai'
        WHEN LOWER(TRIM(city)) IN ('gurgaon', 'gurugram')
            THEN 'Gurugram'
        WHEN LOWER(TRIM(city)) IN ('hyd', 'hyderabad')
            THEN 'Hyderabad'
        ELSE INITCAP(TRIM(city))
    END,
    CASE
        WHEN created_at LIKE '%Z'
            THEN created_at::TIMESTAMPTZ AT TIME ZONE 'Asia/Kolkata'
        ELSE created_at::TIMESTAMP
    END,
    source_system,
    UPPER(TRIM(status)),
    gmv,
    discount,
    delivery_fee,
    promo_code,
    promised_minutes,
    delivered_minutes,
    COALESCE(is_test, FALSE);


-- 2. Create final analytical table excluding test orders

DROP TABLE IF EXISTS zippto_clean.orders_final;

CREATE TABLE zippto_clean.orders_final AS
SELECT *
FROM zippto_clean.orders
WHERE is_test = FALSE;


-- 3. Create indexes for analytical queries

CREATE INDEX IF NOT EXISTS idx_orders_final_customer
    ON zippto_clean.orders_final (customer_id);

CREATE INDEX IF NOT EXISTS idx_orders_final_city
    ON zippto_clean.orders_final (city);

CREATE INDEX IF NOT EXISTS idx_orders_final_status
    ON zippto_clean.orders_final (status);

CREATE INDEX IF NOT EXISTS idx_orders_final_created_at
    ON zippto_clean.orders_final (created_at_ist);

CREATE INDEX IF NOT EXISTS idx_orders_final_store
    ON zippto_clean.orders_final (store_id);

CREATE INDEX IF NOT EXISTS idx_orders_final_rider
    ON zippto_clean.orders_final (rider_id);


-- 4. Validate cleaned and final table row counts

SELECT
    (SELECT COUNT(*) FROM zippto_raw.orders) AS raw_order_rows,
    (SELECT COUNT(*) FROM zippto_clean.orders) AS cleaned_order_rows,
    (SELECT COUNT(*) FROM zippto_clean.orders_final) AS final_order_rows;


-- 5. Validate final order status distribution

SELECT
    status,
    COUNT(*) AS total_orders
FROM zippto_clean.orders_final
GROUP BY status
ORDER BY total_orders DESC;


-- 6. Validate standardized city names

SELECT
    city,
    COUNT(*) AS total_orders
FROM zippto_clean.orders_final
GROUP BY city
ORDER BY total_orders DESC;


-- 7. Validate missing values in the final table

SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE store_id IS NULL) AS missing_store_id,
    COUNT(*) FILTER (WHERE rider_id IS NULL) AS missing_rider_id,
    COUNT(*) FILTER (WHERE created_at_ist IS NULL) AS missing_created_at,
    COUNT(*) FILTER (WHERE city IS NULL OR TRIM(city) = '') AS missing_city,
    COUNT(*) FILTER (WHERE delivered_minutes IS NULL) AS missing_delivered_minutes
FROM zippto_clean.orders_final;