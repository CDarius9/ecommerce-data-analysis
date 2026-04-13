-- ============================================================
-- Business Question: What percentage of orders are delivered
--   late? What is the average delay by customer state?
-- Purpose: Identifies logistics bottlenecks by region to help
--   operations teams improve delivery SLAs and reduce churn
--   caused by late deliveries.
-- Expected Output: customer_state, total_orders, late_orders,
--   late_delivery_pct, avg_delay_days, avg_delivery_days
-- ============================================================

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(CASE
        WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN 1 ELSE 0
    END) AS late_orders,
    ROUND(
        SUM(CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(DISTINCT o.order_id),
    2) AS late_delivery_pct,
    ROUND(AVG(
        CASE
            WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
            THEN JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_estimated_delivery_date)
            ELSE NULL
        END
    ), 1) AS avg_delay_days,
    ROUND(AVG(
        JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp)
    ), 1) AS avg_delivery_days
FROM fact_orders o
JOIN dim_customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_delivery_pct DESC;
