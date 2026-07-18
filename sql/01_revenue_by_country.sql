-- ============================================================
-- 01 | Revenue by Country
-- Question: Which countries generate the most revenue, and how
--           concentrated is the customer base geographically?
-- Techniques: INNER JOIN, GROUP BY, aggregate window function
--             (share of total), per-customer derived metrics
-- ============================================================

SELECT
    c.Country                                                   AS country,
    COUNT(DISTINCT c.CustomerId)                                AS customers,
    COUNT(i.InvoiceId)                                          AS orders,
    ROUND(SUM(i.Total), 2)                                      AS total_revenue,
    ROUND(SUM(i.Total) / COUNT(DISTINCT c.CustomerId), 2)       AS revenue_per_customer,
    ROUND(100.0 * SUM(i.Total) / SUM(SUM(i.Total)) OVER (), 2)  AS revenue_share_pct
FROM Invoice AS i
INNER JOIN Customer AS c
    ON c.CustomerId = i.CustomerId
GROUP BY c.Country
ORDER BY total_revenue DESC;
