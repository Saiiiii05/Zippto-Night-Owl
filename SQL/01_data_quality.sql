-- ZIPPTO NIGHT OWL
-- 01 - DATA QUALITY CHECKS

-- 1. Row counts across all raw tables
SELECT 'orders' AS table_name, COUNT(*) AS total_rows
FROM zippto_raw.orders
UNION ALL
SELECT 'customers', COUNT(*) FROM zippto_raw.customers
UNION ALL
SELECT 'stores', COUNT(*) FROM zippto_raw.stores
UNION ALL
SELECT 'riders', COUNT(*) FROM zippto_raw.riders
UNION ALL
SELECT 'experiment_assignment', COUNT(*) FROM zippto_raw.experiment_assignment
UNION ALL
SELECT 'cost_rider_by_hour', COUNT(*) FROM zippto_raw.cost_rider_by_hour;


-- 2. Check duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM zippto_raw.orders
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC;


-- 3. Check missing values in important order columns
SELECT
    COUNT(*) FILTER (WHERE order_id IS NULL) AS missing_order_id,
    COUNT(*) FILTER (WHERE customer_id IS NULL) AS missing_customer_id,
    COUNT(*) FILTER (WHERE store_id IS NULL) AS missing_store_id,
    COUNT(*) FILTER (WHERE rider_id IS NULL) AS missing_rider_id,
    COUNT(*) FILTER (WHERE city IS NULL OR TRIM(city) = '') AS missing_city,
    COUNT(*) FILTER (WHERE created_at IS NULL OR TRIM(created_at) = '') AS missing_created_at,
    COUNT(*) FILTER (WHERE status IS NULL OR TRIM(status) = '') AS missing_status,
    COUNT(*) FILTER (WHERE gmv IS NULL) AS missing_gmv,
    COUNT(*) FILTER (WHERE discount IS NULL) AS missing_discount,
    COUNT(*) FILTER (WHERE delivery_fee IS NULL) AS missing_delivery_fee,
    COUNT(*) FILTER (WHERE promised_minutes IS NULL) AS missing_promised_minutes,
    COUNT(*) FILTER (WHERE delivered_minutes IS NULL) AS missing_delivered_minutes
FROM zippto_raw.orders;


-- 4. Check order status distribution
SELECT
    UPPER(TRIM(status)) AS order_status,
    COUNT(*) AS total_orders
FROM zippto_raw.orders
GROUP BY UPPER(TRIM(status))
ORDER BY total_orders DESC;


-- 5. Check invalid or negative financial values
SELECT
    COUNT(*) FILTER (WHERE gmv < 0) AS negative_gmv_records,
    COUNT(*) FILTER (WHERE discount < 0) AS negative_discount_records,
    COUNT(*) FILTER (WHERE delivery_fee < 0) AS negative_delivery_fee_records
FROM zippto_raw.orders;


-- 6. Check invalid delivery-time values
SELECT
    COUNT(*) FILTER (WHERE promised_minutes <= 0) AS invalid_promised_minutes,
    COUNT(*) FILTER (WHERE delivered_minutes < 0) AS negative_delivered_minutes
FROM zippto_raw.orders;


-- 7. Check test orders
SELECT
    is_test,
    COUNT(*) AS total_orders
FROM zippto_raw.orders
GROUP BY is_test
ORDER BY is_test;


-- 8. Check customer ID references
SELECT
    COUNT(*) AS unmatched_customer_orders
FROM zippto_raw.orders AS o
LEFT JOIN zippto_raw.customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;


-- 9. Check store ID references
SELECT
    COUNT(*) AS unmatched_store_orders
FROM zippto_raw.orders AS o
LEFT JOIN zippto_raw.stores AS s
    ON o.store_id = s.store_id
WHERE s.store_id IS NULL;


-- 10. Check rider ID references
SELECT
    COUNT(*) AS unmatched_rider_orders
FROM zippto_raw.orders AS o
LEFT JOIN zippto_raw.riders AS r
    ON o.rider_id = r.rider_id
WHERE r.rider_id IS NULL;


-- 11. Check experiment assignment groups
SELECT
    experiment_group,
    COUNT(*) AS assigned_customers,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM zippto_raw.experiment_assignment
GROUP BY experiment_group
ORDER BY experiment_group;


-- 12. Check rider cost by hour
SELECT
    hour,
    rider_cost_per_order
FROM zippto_raw.cost_rider_by_hour
ORDER BY hour;