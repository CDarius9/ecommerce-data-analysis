-- ============================================================
-- Business Question: What percentage of customers made more
--   than one purchase? How does their spending compare to
--   one-time buyers?
-- Purpose: Measures customer retention and lifetime value.
--   A low repeat rate signals the need for loyalty programs
--   or post-purchase engagement strategies.
-- Expected Output: customer_segment, customer_count,
--   pct_of_total, avg_total_spend, avg_orders, avg_review_score
-- ============================================================

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(p.payment_value), 2) AS total_spend,
        ROUND(AVG(r.review_score), 2) AS avg_review_score
    FROM dim_customers c
    JOIN fact_orders o ON c.customer_id = o.customer_id
    JOIN fact_payments p ON o.order_id = p.order_id
    LEFT JOIN fact_reviews r ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
total_customers AS (
    SELECT COUNT(*) AS total FROM customer_orders
)
SELECT
    CASE
        WHEN co.total_orders = 1 THEN 'One-Time Buyer'
        WHEN co.total_orders = 2 THEN 'Repeat Buyer (2x)'
        WHEN co.total_orders >= 3 THEN 'Loyal Customer (3x+)'
    END AS customer_segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / t.total, 2) AS pct_of_total,
    ROUND(AVG(co.total_spend), 2) AS avg_total_spend,
    ROUND(AVG(co.total_orders), 1) AS avg_orders,
    ROUND(AVG(co.avg_review_score), 2) AS avg_review_score
FROM customer_orders co
CROSS JOIN total_customers t
GROUP BY customer_segment
ORDER BY customer_count DESC;
