-- ============================================================
-- Business Question: How do payment methods differ in average
--   order value and installment usage patterns?
-- Purpose: Informs the finance and product teams about payment
--   preferences, helping optimize checkout UX and partnership
--   decisions with payment providers.
-- Expected Output: payment_type, order_count, total_revenue,
--   avg_order_value, avg_installments, pct_of_total_revenue,
--   pct_single_payment
-- ============================================================

WITH totals AS (
    SELECT SUM(payment_value) AS grand_total
    FROM fact_payments
    WHERE order_id IN (SELECT order_id FROM fact_orders WHERE order_status = 'delivered')
)
SELECT
    p.payment_type,
    COUNT(DISTINCT p.order_id)        AS order_count,
    ROUND(SUM(p.payment_value), 2)    AS total_revenue,
    ROUND(AVG(p.payment_value), 2)    AS avg_payment_value,
    ROUND(AVG(p.payment_installments), 1) AS avg_installments,
    ROUND(
        SUM(p.payment_value) * 100.0 / t.grand_total,
    2) AS pct_of_total_revenue,
    ROUND(
        SUM(CASE WHEN p.payment_installments = 1 THEN 1 ELSE 0 END) * 100.0
        / COUNT(*),
    1) AS pct_single_payment
FROM fact_payments p
JOIN fact_orders o ON p.order_id = o.order_id
CROSS JOIN totals t
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY total_revenue DESC;
