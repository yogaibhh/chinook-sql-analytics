-- ============================================================
-- 11 | Top Artist per Genre
-- Question: Who is the single highest-earning artist within each
--           genre, and how much revenue do they bring in?
-- Techniques: 5-table JOIN, CTE, window function ROW_NUMBER
--             partitioned by genre to pick a per-group winner
-- ============================================================

WITH artist_genre_sales AS (
    SELECT
        COALESCE(g.Name, 'Unknown')                AS genre,
        ar.Name                                    AS artist,
        SUM(il.Quantity)                           AS units_sold,
        ROUND(SUM(il.UnitPrice * il.Quantity), 2)  AS revenue
    FROM InvoiceLine AS il
    INNER JOIN Track AS t
        ON t.TrackId = il.TrackId
    INNER JOIN Album AS al
        ON al.AlbumId = t.AlbumId
    INNER JOIN Artist AS ar
        ON ar.ArtistId = al.ArtistId
    LEFT JOIN Genre AS g
        ON g.GenreId = t.GenreId
    GROUP BY genre, ar.ArtistId, ar.Name
),
ranked AS (
    SELECT
        genre,
        artist,
        units_sold,
        revenue,
        ROW_NUMBER() OVER (
            PARTITION BY genre
            ORDER BY revenue DESC, units_sold DESC
        ) AS revenue_rank
    FROM artist_genre_sales
)
SELECT
    genre,
    artist   AS top_artist,
    units_sold,
    revenue
FROM ranked
WHERE revenue_rank = 1
ORDER BY revenue DESC;
