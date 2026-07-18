-- ============================================================
-- 07 | Average Order Value by Country
-- Question: Which billing countries have the highest average
--           order value and largest baskets per order?
-- Techniques: CTE building an order-level fact set, aggregation
--             of an aggregate, HAVING filter on sample size
-- ============================================================

WITH order_size AS (
    SELECT
        i.InvoiceId,
        i.BillingCountry            AS country,
        i.Total                     AS order_total,
        SUM(il.Quantity)            AS tracks_in_order
    FROM Invoice AS i
    INNER JOIN InvoiceLine AS il
        ON il.InvoiceId = i.InvoiceId
    GROUP BY i.InvoiceId, i.BillingCountry, i.Total
)
SELECT
    country,
    COUNT(*)                        AS orders,
    ROUND(AVG(order_total), 2)      AS avg_order_value,
    ROUND(AVG(tracks_in_order), 1)  AS avg_tracks_per_order,
    ROUND(SUM(order_total), 2)      AS total_revenue
FROM order_size
GROUP BY country
HAVING COUNT(*) >= 5
ORDER BY avg_order_value DESC;
