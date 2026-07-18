-- ============================================================
-- 04 | Top Artists by Revenue
-- Question: Which 10 artists generate the most revenue, and how
--           broad is their sold catalog?
-- Techniques: 4-table JOIN chain (InvoiceLine > Track > Album >
--             Artist), GROUP BY, COUNT DISTINCT, ORDER BY + LIMIT
-- ============================================================

SELECT
    ar.Name                                    AS artist,
    COUNT(DISTINCT al.AlbumId)                 AS albums_sold_from,
    COUNT(DISTINCT t.TrackId)                  AS distinct_tracks_sold,
    SUM(il.Quantity)                           AS units_sold,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2)  AS revenue
FROM InvoiceLine AS il
INNER JOIN Track AS t
    ON t.TrackId = il.TrackId
INNER JOIN Album AS al
    ON al.AlbumId = t.AlbumId
INNER JOIN Artist AS ar
    ON ar.ArtistId = al.ArtistId
GROUP BY ar.ArtistId, ar.Name
ORDER BY revenue DESC
LIMIT 10;
