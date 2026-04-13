-- ============================================================
-- Business Question: What is the monthly revenue trend?
--   Are there seasonal patterns or growth/decline periods?
-- Purpose: Supports financial planning and helps identify
--   peak seasons for inventory and marketing budget allocation.
-- Expected Output: year_month, monthly_revenue, order_count,
--   avg_order_value, cumulative_revenue, mom_growth_pct
-- ============================================================

WITH monthly AS (
    SELECT
        STRFTIME('%Y-%m', o.order_purchase_timestamp) AS year_month,
        ROUND(SUM(p.payment_value), 2) AS monthly_revenue,
        COUNT(DISTINCT o.order_id)     AS order_count,
        ROUND(AVG(p.payment_value), 2) AS avg_payment_value
    FROM fact_orders o
    JOIN fact_payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY STRFTIME('%Y-%m', o.order_purchase_timestamp)
    HAVING year_month >= '2017-01'  -- Exclude incomplete early months
)
SELECT
    year_month,
    monthly_revenue,
    order_count,
    avg_payment_value,
    SUM(monthly_revenue) OVER (ORDER BY year_month) AS cumulative_revenue,
    ROUND(
        (monthly_revenue - LAG(monthly_revenue) OVER (ORDER BY year_month))
        / LAG(monthly_revenue) OVER (ORDER BY year_month) * 100,
    2) AS mom_growth_pct
FROM monthly
ORDER BY year_month;
