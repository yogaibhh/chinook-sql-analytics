-- ============================================================
-- 08 | Catalog Dead Stock: Tracks Never Purchased
-- Question: How much of the track catalog has never sold a single
--           unit, and which genres carry the most dead stock?
-- Techniques: CTE, correlated subquery with NOT EXISTS expressed
--             as EXISTS flag, CASE aggregation, LEFT JOIN
-- ============================================================

WITH track_sales AS (
    SELECT
        t.TrackId,
        COALESCE(g.Name, 'Unknown') AS genre,
        EXISTS (
            SELECT 1
            FROM InvoiceLine AS il
            WHERE il.TrackId = t.TrackId
        )                           AS was_sold
    FROM Track AS t
    LEFT JOIN Genre AS g
        ON g.GenreId = t.GenreId
)
SELECT
    genre,
    COUNT(*)                                            AS tracks_in_catalog,
    SUM(CASE WHEN was_sold = 0 THEN 1 ELSE 0 END)       AS tracks_never_sold,
    ROUND(100.0 * SUM(CASE WHEN was_sold = 0 THEN 1 ELSE 0 END)
        / COUNT(*), 1)                                  AS pct_never_sold
FROM track_sales
GROUP BY genre
ORDER BY tracks_never_sold DESC;
