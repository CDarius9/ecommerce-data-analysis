-- ============================================================
-- Business Question: How can we segment customers using RFM
--   (Recency, Frequency, Monetary) analysis to identify
--   high-value, at-risk, and lost customers?
-- Purpose: Classic customer segmentation for targeted marketing.
--   Champions get VIP treatment, At-Risk get re-engagement
--   campaigns, and Lost customers get win-back offers.
-- Expected Output: customer_unique_id, recency_days, frequency,
--   monetary, r_score, f_score, m_score, rfm_segment
-- ============================================================

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        -- Recency: days since last purchase (from dataset max date)
        CAST(
            JULIANDAY('2018-09-01') - JULIANDAY(MAX(o.order_purchase_timestamp))
        AS INTEGER) AS recency_days,
        -- Frequency: number of orders
        COUNT(DISTINCT o.order_id) AS frequency,
        -- Monetary: total spend
        ROUND(SUM(p.payment_value), 2) AS monetary
    FROM dim_customers c
    JOIN fact_orders o ON c.customer_id = o.customer_id
    JOIN fact_payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
rfm_scores AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        -- Score 1-5 using NTILE (5 = best for Recency means LOWEST days)
        NTILE(5) OVER (ORDER BY recency_days DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC)       AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)        AS m_score
    FROM customer_rfm
    WHERE monetary > 0
)
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
        WHEN r_score >= 3 AND f_score >= 1 AND m_score >= 2 THEN 'Potential Loyalists'
        WHEN r_score <= 2 AND f_score >= 3 AND m_score >= 3 THEN 'At Risk'
        WHEN r_score <= 2 AND f_score >= 4 THEN 'Cant Lose Them'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'Lost'
        ELSE 'Need Attention'
    END AS rfm_segment
FROM rfm_scores
ORDER BY monetary DESC;
