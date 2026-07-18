-- ============================================================
-- 12 | Quarterly Revenue Pivot by Year
-- Question: How is revenue distributed across quarters in each
--           year of trading, and is there any seasonality?
-- Techniques: CASE pivot (rows = years, columns = quarters),
--             strftime date parts, GROUP BY, conditional SUM
-- ============================================================

SELECT
    strftime('%Y', InvoiceDate) AS year,
    ROUND(SUM(CASE WHEN CAST(strftime('%m', InvoiceDate) AS INTEGER) BETWEEN 1 AND 3
                   THEN Total ELSE 0 END), 2) AS q1_revenue,
    ROUND(SUM(CASE WHEN CAST(strftime('%m', InvoiceDate) AS INTEGER) BETWEEN 4 AND 6
                   THEN Total ELSE 0 END), 2) AS q2_revenue,
    ROUND(SUM(CASE WHEN CAST(strftime('%m', InvoiceDate) AS INTEGER) BETWEEN 7 AND 9
                   THEN Total ELSE 0 END), 2) AS q3_revenue,
    ROUND(SUM(CASE WHEN CAST(strftime('%m', InvoiceDate) AS INTEGER) BETWEEN 10 AND 12
                   THEN Total ELSE 0 END), 2) AS q4_revenue,
    ROUND(SUM(Total), 2)                      AS full_year_revenue,
    COUNT(*)                                  AS orders
FROM Invoice
GROUP BY year
ORDER BY year;
