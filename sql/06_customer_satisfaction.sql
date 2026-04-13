-- ============================================================
-- Business Question: What factors correlate with 1-star reviews?
--   Is it the product category, delivery delay, or price?
-- Purpose: Helps the customer success team identify root causes
--   of dissatisfaction and prioritize interventions (e.g., faster
--   shipping for fragile categories, better expectation setting).
-- Expected Output: category, total_1_star, avg_delivery_days,
--   avg_delay_days, avg_price, pct_late_delivery,
--   pct_of_all_1_star
-- ============================================================

WITH one_star AS (
    SELECT
        r.order_id,
        r.review_score,
        o.order_delivered_customer_date,
        o.order_purchase_timestamp,
        o.order_estimated_delivery_date
    FROM fact_reviews r
    JOIN fact_orders o ON r.order_id = o.order_id
    WHERE r.review_score = 1
      AND o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
),
total_1_star AS (
    SELECT COUNT(*) AS total FROM one_star
)
SELECT
    p.product_category_name_english AS category,
    COUNT(DISTINCT os.order_id) AS total_1_star_reviews,
    ROUND(AVG(
        JULIANDAY(os.order_delivered_customer_date) - JULIANDAY(os.order_purchase_timestamp)
    ), 1) AS avg_delivery_days,
    ROUND(AVG(
        CASE
            WHEN os.order_delivered_customer_date > os.order_estimated_delivery_date
            THEN JULIANDAY(os.order_delivered_customer_date) - JULIANDAY(os.order_estimated_delivery_date)
            ELSE 0
        END
    ), 1) AS avg_delay_days,
    ROUND(AVG(oi.price), 2) AS avg_price,
    ROUND(
        SUM(CASE WHEN os.order_delivered_customer_date > os.order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
    1) AS pct_late_delivery,
    ROUND(COUNT(DISTINCT os.order_id) * 100.0 / t.total, 2) AS pct_of_all_1_star
FROM one_star os
JOIN fact_order_items oi ON os.order_id = oi.order_id
JOIN dim_products p ON oi.product_id = p.product_id
CROSS JOIN total_1_star t
WHERE p.product_category_name_english IS NOT NULL
GROUP BY p.product_category_name_english
ORDER BY total_1_star_reviews DESC
LIMIT 15;
