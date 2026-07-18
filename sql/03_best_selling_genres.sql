-- ============================================================
-- 03 | Best-Selling Genres
-- Question: Which genres drive the most revenue and units sold,
--           and what share of total revenue does each hold?
-- Techniques: multi-table JOIN (3 tables), LEFT JOIN with
--             COALESCE, GROUP BY, aggregate window function
-- ============================================================

SELECT
    COALESCE(g.Name, 'Unknown')                       AS genre,
    SUM(il.Quantity)                                  AS tracks_sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2)         AS revenue,
    ROUND(100.0 * SUM(il.UnitPrice * il.Quantity)
        / SUM(SUM(il.UnitPrice * il.Quantity)) OVER (), 2) AS revenue_share_pct
FROM InvoiceLine AS il
INNER JOIN Track AS t
    ON t.TrackId = il.TrackId
LEFT JOIN Genre AS g
    ON g.GenreId = t.GenreId
GROUP BY genre
ORDER BY revenue DESC;
