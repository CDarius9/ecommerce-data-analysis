-- ============================================================
-- Business Question: Which Brazilian states have the highest
--   revenue, order volume, and average delivery time?
-- Purpose: Supports regional strategy decisions — identifying
--   high-potential markets for expansion and underserved regions
--   that need logistics improvements.
-- Expected Output: customer_state, total_revenue, order_count,
--   unique_customers, avg_order_value, avg_delivery_days,
--   avg_review_score, revenue_rank
-- ============================================================

WITH state_metrics AS (
    SELECT
        c.customer_state,
        ROUND(SUM(p.payment_value), 2) AS total_revenue,
        COUNT(DISTINCT o.order_id)     AS order_count,
        COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
        ROUND(AVG(
            JULIANDAY(o.order_delivered_customer_date) - JULIANDAY(o.order_purchase_timestamp)
        ), 1) AS avg_delivery_days,
        ROUND(AVG(r.review_score), 2)  AS avg_review_score
    FROM fact_orders o
    JOIN dim_customers c ON o.customer_id = c.customer_id
    JOIN fact_payments p ON o.order_id = p.order_id
    LEFT JOIN fact_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
    GROUP BY c.customer_state
)
SELECT
    customer_state,
    total_revenue,
    order_count,
    unique_customers,
    ROUND(total_revenue / order_count, 2) AS avg_order_value,
    avg_delivery_days,
    avg_review_score,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM state_metrics
ORDER BY total_revenue DESC;
