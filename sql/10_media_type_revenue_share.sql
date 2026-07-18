-- ============================================================
-- 10 | Revenue Share by Media Type
-- Question: Which media formats does the store actually monetize,
--           and what share of revenue does each format hold?
-- Techniques: 3-table JOIN, GROUP BY, aggregate window function
--             for share of total, catalog-vs-sales comparison
-- ============================================================

SELECT
    mt.Name                                            AS media_type,
    COUNT(DISTINCT t.TrackId)                          AS distinct_tracks_sold,
    SUM(il.Quantity)                                   AS units_sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2)          AS revenue,
    ROUND(100.0 * SUM(il.UnitPrice * il.Quantity)
        / SUM(SUM(il.UnitPrice * il.Quantity)) OVER (), 2) AS revenue_share_pct
FROM InvoiceLine AS il
INNER JOIN Track AS t
    ON t.TrackId = il.TrackId
INNER JOIN MediaType AS mt
    ON mt.MediaTypeId = t.MediaTypeId
GROUP BY mt.MediaTypeId, mt.Name
ORDER BY revenue DESC;
