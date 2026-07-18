-- ============================================================
-- 05 | Monthly Revenue Trend with MoM Growth
-- Question: How does revenue trend month over month, what is the
--           month-over-month growth rate, and what is the running
--           total over the store's lifetime?
-- Techniques: CTE, strftime date bucketing, window functions
--             (LAG for MoM growth, SUM OVER for running total)
-- ============================================================

WITH monthly AS (
    SELECT
        strftime('%Y-%m', InvoiceDate) AS month,
        SUM(Total)                     AS revenue,
        COUNT(*)                       AS orders
    FROM Invoice
    GROUP BY month
)
SELECT
    month,
    orders,
    ROUND(revenue, 2)                                          AS revenue,
    ROUND(LAG(revenue) OVER (ORDER BY month), 2)               AS prev_month_revenue,
    ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
        / LAG(revenue) OVER (ORDER BY month), 1)               AS mom_growth_pct,
    ROUND(SUM(revenue) OVER (ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 2)  AS running_total
FROM monthly
ORDER BY month;
