-- ============================================================
-- 02 | Top Customers by Lifetime Value
-- Question: Who are the top 10 customers by lifetime value, and
--           what does their purchase history look like?
-- Techniques: INNER JOIN, GROUP BY, string concatenation, date
--             functions, ORDER BY + LIMIT
-- ============================================================

SELECT
    c.CustomerId                          AS customer_id,
    c.FirstName || ' ' || c.LastName      AS customer_name,
    c.Country                             AS country,
    COUNT(i.InvoiceId)                    AS orders,
    ROUND(SUM(i.Total), 2)                AS lifetime_value,
    ROUND(AVG(i.Total), 2)                AS avg_order_value,
    DATE(MIN(i.InvoiceDate))              AS first_purchase,
    DATE(MAX(i.InvoiceDate))              AS last_purchase
FROM Customer AS c
INNER JOIN Invoice AS i
    ON i.CustomerId = c.CustomerId
GROUP BY c.CustomerId, customer_name, c.Country
ORDER BY lifetime_value DESC
LIMIT 10;
