-- Zippto Night Owl: Experiment Analysis
-- Compare treatment and control groups using assigned customers
-- and their delivered orders.

WITH customer_experiment AS (
    SELECT
        customer_id,
        experiment_group,
        assigned_at
    FROM zippto_raw.experiment_assignment
),

customer_performance AS (
    SELECT
        e.customer_id,
        e.experiment_group,
        e.assigned_at,
        COUNT(o.order_id) FILTER (
            WHERE o.status = 'DELIVERED'
        ) AS delivered_orders,
        COALESCE(
            SUM(o.gmv) FILTER (WHERE o.status = 'DELIVERED'),
            0
        ) AS delivered_gmv,
        COALESCE(
            SUM(o.discount) FILTER (WHERE o.status = 'DELIVERED'),
            0
        ) AS total_discount,
        COALESCE(
            SUM(o.delivery_fee) FILTER (WHERE o.status = 'DELIVERED'),
            0
        ) AS total_delivery_fees
    FROM customer_experiment AS e
    LEFT JOIN zippto_clean.orders_final AS o
        ON e.customer_id = o.customer_id
       AND o.created_at_ist::DATE >= e.assigned_at
    GROUP BY
        e.customer_id,
        e.experiment_group,
        e.assigned_at
)

SELECT
    experiment_group,
    COUNT(*) AS assigned_customers,
    COUNT(*) FILTER (
        WHERE delivered_orders > 0
    ) AS customers_with_delivered_orders,
    ROUND(
        COUNT(*) FILTER (
            WHERE delivered_orders > 0
        )::NUMERIC * 100 / NULLIF(COUNT(*), 0),
        2
    ) AS customer_conversion_rate_pct,
    SUM(delivered_orders) AS total_delivered_orders,
    ROUND(AVG(delivered_orders), 2) AS avg_orders_per_customer,
    ROUND(SUM(delivered_gmv), 2) AS total_delivered_gmv,
    ROUND(AVG(delivered_gmv), 2) AS avg_gmv_per_customer,
    ROUND(SUM(total_discount), 2) AS total_discounts,
    ROUND(SUM(total_delivery_fees), 2) AS total_delivery_fees
FROM customer_performance
GROUP BY experiment_group
ORDER BY experiment_group;