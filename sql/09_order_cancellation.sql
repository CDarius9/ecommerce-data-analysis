-- ============================================================
-- Business Question: What is the order cancellation rate?
--   Which product categories have the highest cancellation?
-- Purpose: Helps the operations team understand where orders
--   fail — whether it's supply-side (seller doesn't ship) or
--   demand-side (customer cancels). High cancellation categories
--   may need better seller vetting or stock management.
-- Expected Output: category, total_orders, cancelled_orders,
--   unavailable_orders, cancellation_rate, unavailable_rate,
--   failure_rate
-- ============================================================

WITH order_status AS (
    SELECT
        p.product_category_name_english AS category,
        o.order_id,
        o.order_status
    FROM fact_orders o
    JOIN fact_order_items oi ON o.order_id = oi.order_id
    JOIN dim_products p ON oi.product_id = p.product_id
    WHERE p.product_category_name_english IS NOT NULL
)
SELECT
    category,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'canceled' THEN order_id END) AS cancelled_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'unavailable' THEN order_id END) AS unavailable_orders,
    ROUND(
        COUNT(DISTINCT CASE WHEN order_status = 'canceled' THEN order_id END) * 100.0
        / COUNT(DISTINCT order_id),
    2) AS cancellation_rate,
    ROUND(
        COUNT(DISTINCT CASE WHEN order_status = 'unavailable' THEN order_id END) * 100.0
        / COUNT(DISTINCT order_id),
    2) AS unavailable_rate,
    ROUND(
        COUNT(DISTINCT CASE WHEN order_status IN ('canceled', 'unavailable') THEN order_id END) * 100.0
        / COUNT(DISTINCT order_id),
    2) AS failure_rate
FROM order_status
GROUP BY category
HAVING total_orders >= 20  -- Only categories with meaningful volume
ORDER BY failure_rate DESC
LIMIT 15;
