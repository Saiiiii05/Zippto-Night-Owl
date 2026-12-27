
-- ============================================================
-- ZIPPTO NIGHT OWL
-- 04_BUSINESS_QUESTIONS.SQL
-- 12 BUSINESS QUESTIONS
-- ============================================================

-- Q1. Which city generates the highest GMV?
SELECT
    city,
    ROUND(SUM(gmv)::numeric, 2) AS total_gmv
FROM zippto_clean.orders_final
WHERE status = 'DELIVERED'
GROUP BY city
ORDER BY total_gmv DESC;


-- Q2. Which city has the highest order volume?
SELECT
    city,
    COUNT(*) AS total_orders
FROM zippto_clean.orders_final
GROUP BY city
ORDER BY total_orders DESC;


-- Q3. What is the overall cancellation rate?
SELECT
    COUNT(*) FILTER (
        WHERE status = 'CANCELLED'
    ) AS cancelled_orders,
    COUNT(*) AS total_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE status = 'CANCELLED'
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS cancellation_rate_pct
FROM zippto_clean.orders_final;


-- Q4. What is the average order value by city?
SELECT
    city,
    ROUND(
        SUM(gmv)::numeric /
        NULLIF(COUNT(*), 0),
        2
    ) AS average_order_value
FROM zippto_clean.orders_final
WHERE status = 'DELIVERED'
GROUP BY city
ORDER BY average_order_value DESC;


-- Q5. Which city has the lowest average delivery time?
SELECT
    city,
    ROUND(AVG(delivered_minutes)::numeric, 2)
        AS avg_delivery_minutes
FROM zippto_clean.orders_final
WHERE status = 'DELIVERED'
GROUP BY city
ORDER BY avg_delivery_minutes ASC;


-- Q6. What is the on-time delivery rate by city?
SELECT
    city,
    COUNT(*) AS delivered_orders,
    COUNT(*) FILTER (
        WHERE delivered_minutes <= promised_minutes
    ) AS on_time_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE delivered_minutes <= promised_minutes
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS on_time_delivery_rate_pct
FROM zippto_clean.orders_final
WHERE status = 'DELIVERED'
GROUP BY city
ORDER BY on_time_delivery_rate_pct DESC;


-- Q7. Which hours have the highest order volume?
SELECT
    EXTRACT(HOUR FROM created_at_ist) AS order_hour,
    COUNT(*) AS total_orders
FROM zippto_clean.orders_final
GROUP BY EXTRACT(HOUR FROM created_at_ist)
ORDER BY total_orders DESC;


-- Q8. How do day and night orders compare?
SELECT
    CASE
        WHEN EXTRACT(HOUR FROM created_at_ist) >= 6
         AND EXTRACT(HOUR FROM created_at_ist) < 18
        THEN 'Day'
        ELSE 'Night'
    END AS day_night,
    COUNT(*) AS total_orders,
    COUNT(*) FILTER (
        WHERE status = 'DELIVERED'
    ) AS delivered_orders
FROM zippto_clean.orders_final
GROUP BY day_night
ORDER BY total_orders DESC;


-- Q9. Which city has the highest refund rate?
SELECT
    city,
    COUNT(*) FILTER (
        WHERE status = 'REFUNDED'
    ) AS refunded_orders,
    COUNT(*) AS total_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE status = 'REFUNDED'
        ) / NULLIF(
            COUNT(*) FILTER (
                WHERE status IN ('DELIVERED', 'REFUNDED')
            ), 0
        ),
        2
    ) AS refund_rate_pct
FROM zippto_clean.orders_final
GROUP BY city
ORDER BY refund_rate_pct DESC;


-- Q10. What is the contribution before other costs by city?
SELECT
    o.city,
    ROUND(
        SUM(
            o.gmv - o.discount + o.delivery_fee
            - c.rider_cost_per_order
        )::numeric,
        2
    ) AS contribution_before_other_costs
FROM zippto_clean.orders_final o
JOIN zippto_raw.cost_rider_by_hour c
    ON EXTRACT(HOUR FROM o.created_at_ist)::integer = c.hour
WHERE o.status = 'DELIVERED'
GROUP BY o.city
ORDER BY contribution_before_other_costs DESC;


-- Q11. How do control and free-delivery groups compare?
SELECT
    e.experiment_group,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(o.gmv)::numeric, 2) AS average_order_value,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE o.status = 'CANCELLED'
        ) / NULLIF(
            COUNT(*) FILTER (
                WHERE o.status IN ('DELIVERED', 'CANCELLED')
            ), 0
        ),
        2
    ) AS cancellation_rate_pct
FROM zippto_raw.experiment_assignment e
JOIN zippto_clean.orders_final o
    ON e.customer_id = o.customer_id
WHERE o.status = 'DELIVERED'
GROUP BY e.experiment_group
ORDER BY e.experiment_group;


-- Q12. How many customers are assigned to each experiment group?
SELECT
    experiment_group,
    COUNT(DISTINCT customer_id) AS assigned_customers
FROM zippto_raw.experiment_assignment
GROUP BY experiment_group
ORDER BY experiment_group;
