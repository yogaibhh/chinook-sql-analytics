-- ============================================================
-- 09 | Customer Repeat-Purchase Behavior
-- Question: How often do customers come back? For each customer,
--           what is the average number of days between consecutive
--           orders, and how long is their active lifespan?
-- Techniques: window function LAG partitioned per customer, CTE,
--             julianday date arithmetic, JOIN, GROUP BY
-- ============================================================

WITH order_gaps AS (
    SELECT
        i.CustomerId,
        i.InvoiceDate,
        i.Total,
        julianday(i.InvoiceDate) - julianday(
            LAG(i.InvoiceDate) OVER (
                PARTITION BY i.CustomerId
                ORDER BY i.InvoiceDate
            )
        ) AS days_since_prev_order
    FROM Invoice AS i
)
SELECT
    c.CustomerId                                        AS customer_id,
    c.FirstName || ' ' || c.LastName                    AS customer_name,
    c.Country                                           AS country,
    COUNT(og.InvoiceDate)                               AS orders,
    ROUND(SUM(og.Total), 2)                             AS lifetime_value,
    ROUND(AVG(og.days_since_prev_order), 0)             AS avg_days_between_orders,
    ROUND(julianday(MAX(og.InvoiceDate))
        - julianday(MIN(og.InvoiceDate)), 0)            AS active_lifespan_days
FROM order_gaps AS og
INNER JOIN Customer AS c
    ON c.CustomerId = og.CustomerId
GROUP BY c.CustomerId, customer_name, c.Country
ORDER BY avg_days_between_orders ASC;
