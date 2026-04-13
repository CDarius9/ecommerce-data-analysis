-- ============================================================
-- Business Question: Which product categories generate the most
--   revenue, and what is their average order value?
-- Purpose: Helps the marketing and product teams prioritize
--   high-revenue categories for promotions & inventory planning.
-- Expected Output: category, total_revenue, order_count,
--   avg_order_value, avg_item_price, total_items_sold
-- ============================================================

SELECT
    p.product_category_name_english  AS category,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue,
    COUNT(DISTINCT oi.order_id)      AS order_count,
    ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT oi.order_id), 2) AS avg_order_value,
    ROUND(AVG(oi.price), 2)          AS avg_item_price,
    COUNT(*)                         AS total_items_sold
FROM fact_order_items oi
JOIN dim_products p ON oi.product_id = p.product_id
JOIN fact_orders o ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND p.product_category_name_english IS NOT NULL
GROUP BY p.product_category_name_english
ORDER BY total_revenue DESC
LIMIT 20;
