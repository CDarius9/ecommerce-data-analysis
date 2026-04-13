-- ============================================================
-- Business Question: Who are the top 10 sellers by revenue,
--   and what is their customer satisfaction rating?
-- Purpose: Identifies top-performing sellers and cross-references
--   revenue with satisfaction to detect sellers who earn high
--   revenue but have poor reviews (potential quality risk).
-- Expected Output: seller_id, seller_state, total_revenue,
--   order_count, unique_customers, avg_review_score,
--   pct_5_star_reviews
-- ============================================================

SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id)    AS order_count,
    COUNT(DISTINCT o.customer_id)  AS unique_customers,
    ROUND(AVG(r.review_score), 2)  AS avg_review_score,
    ROUND(
        SUM(CASE WHEN r.review_score = 5 THEN 1 ELSE 0 END) * 100.0
        / NULLIF(COUNT(r.review_score), 0),
    1) AS pct_5_star_reviews
FROM fact_order_items oi
JOIN dim_sellers s ON oi.seller_id = s.seller_id
JOIN fact_orders o ON oi.order_id = o.order_id
LEFT JOIN fact_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_city, s.seller_state
ORDER BY total_revenue DESC
LIMIT 10;
