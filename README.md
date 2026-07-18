# Chinook Music Store: SQL Business Analytics

End-to-end SQL analytics project on the Chinook digital music store database.
Twelve standalone SQL queries answer real business questions about revenue,
customers, catalog, and sales team performance, and a small Python runner
executes them, exports every result to CSV, and renders summary charts.

**Author:** Muhamad Yoga Ibrahim

## Project Overview

The Chinook database models a digital music store (think early iTunes): a
catalog of artists, albums, and tracks sold worldwide through invoices handled
by support reps. This project treats it the way an analyst would treat a real
commerce dataset and asks the questions a store manager would ask:

- Where does revenue come from, by market and over time?
- Who are the most valuable customers, and how often do they come back?
- What sells (genres, artists, formats), and how much of the catalog never sells?
- How is the sales team performing?

All analysis lives in plain `.sql` files so every query can be read, reviewed,
and reused independently. The Python layer only orchestrates: it runs each
query with pandas, prints a preview, saves the full result, and draws charts.

## Why SQLite and Chinook

- **SQLite** keeps the whole project self-contained: the database is a single
  ~1 MB file committed to the repo, so anyone can clone and reproduce every
  number with zero database setup. SQLite also supports modern SQL (CTEs,
  window functions), so nothing is dumbed down.
- **Chinook** is a realistic relational schema: 11 tables with proper foreign
  keys across sales (Invoice, InvoiceLine), customers and staff (Customer,
  Employee), and catalog (Artist, Album, Track, Genre, MediaType, Playlist,
  PlaylistTrack). It is complex enough to require multi-table joins and window
  functions, while staying small enough to verify results by hand.

## Dataset at a Glance

Five years of trading, January 2021 through December 2025.

| Table | Rows | Role |
|---|---|---|
| Invoice | 412 | Order headers: date, billing country, total |
| InvoiceLine | 2,240 | Order lines: track, unit price, quantity |
| Customer | 59 | Buyers in 24 countries, each assigned a support rep |
| Employee | 8 | Staff; 3 are customer-facing sales support agents |
| Track | 3,503 | Sellable catalog items |
| Album / Artist | 347 / 275 | Catalog hierarchy above tracks |
| Genre / MediaType | 25 / 5 | Track classifications |
| Playlist / PlaylistTrack | 18 / 8,715 | Curated track collections |

Total recorded revenue: **$2,328.60** across 412 invoices.

## Key Insights

- **The USA is the largest market by far:** $523.06 in revenue (22.5% of the
  $2,328.60 total) from 13 customers. Together with Canada ($303.96), North
  America accounts for 35.5% of all revenue.
- **Rock carries the store.** Rock alone brings in $826.65 (35.5% of revenue,
  835 tracks sold), and the top four genres (Rock, Latin, Metal,
  Alternative & Punk) combine for 73.5% of total revenue.
- **Iron Maiden is the top-earning artist** at $138.60 from 140 units across
  21 different albums, roughly 31% ahead of U2 ($105.93) and 54% ahead of
  Metallica ($90.09).
- **43.4% of the catalog is dead stock:** 1,519 of 3,503 tracks have never
  sold a single unit. Even in the best-selling genre (Rock), 42.6% of tracks
  have never been purchased, which suggests heavy over-assortment.
- **Revenue is stable but not growing.** Full-year revenue stays in a narrow
  $449.46 to $481.45 band across all five years, averaging $38.81 per month,
  with a peak of $52.62 in January 2022 (+39.9% MoM) and a trough of $23.76 in
  November 2023 (-36.8% MoM).
- **Small markets punch above their weight on customer value.** The Czech
  Republic yields $45.12 per customer versus $40.24 in the USA, and the
  highest-LTV customer overall is Czech: Helena Holy at $49.62 across 7
  orders. Chile has the highest average order value at $6.66 versus a $5.65
  global average.
- **Every customer is a repeat customer.** All 59 customers placed 6 or 7
  orders over the five years, buying again every 208 to 298 days on average,
  which is a strikingly regular cadence worth flagging as a property of this
  (synthetic) dataset.
- **Sales performance is well balanced.** Jane Peacock leads on total revenue
  managed ($833.04 from 21 customers), while Steve Johnson extracts the most
  per customer ($40.01) from the smallest book (18 customers).

## Charts

![Top 10 countries by total revenue](reports/figures/revenue_by_country.png)

![Monthly revenue trend](reports/figures/monthly_revenue_trend.png)

![Revenue share by genre](reports/figures/genre_revenue_share.png)

## The 12 Business Questions

| # | File | Business question | Key techniques |
|---|---|---|---|
| 01 | [`01_revenue_by_country.sql`](sql/01_revenue_by_country.sql) | Which countries generate the most revenue, and how concentrated is the customer base? | JOIN, GROUP BY, window function for share of total |
| 02 | [`02_top_customers_lifetime_value.sql`](sql/02_top_customers_lifetime_value.sql) | Who are the top 10 customers by lifetime value? | JOIN, GROUP BY, date functions, LIMIT |
| 03 | [`03_best_selling_genres.sql`](sql/03_best_selling_genres.sql) | Which genres drive the most revenue and units, and what share does each hold? | 3-table JOIN, LEFT JOIN + COALESCE, window function |
| 04 | [`04_top_artists_by_revenue.sql`](sql/04_top_artists_by_revenue.sql) | Which 10 artists generate the most revenue, and how broad is their sold catalog? | 4-table JOIN chain, COUNT DISTINCT |
| 05 | [`05_monthly_revenue_trend.sql`](sql/05_monthly_revenue_trend.sql) | How does revenue trend monthly, with MoM growth and a running total? | CTE, LAG, running total with SUM OVER |
| 06 | [`06_sales_rep_performance.sql`](sql/06_sales_rep_performance.sql) | How much revenue does each support rep manage, and how productive is each per customer? | 3-table JOIN (Employee-Customer-Invoice), derived KPIs |
| 07 | [`07_avg_order_value_by_country.sql`](sql/07_avg_order_value_by_country.sql) | Which countries have the highest average order value and basket size? | CTE, aggregate of aggregate, HAVING |
| 08 | [`08_tracks_never_purchased.sql`](sql/08_tracks_never_purchased.sql) | How much of the catalog has never sold, and which genres carry the most dead stock? | correlated EXISTS subquery, CASE aggregation |
| 09 | [`09_customer_repeat_purchase.sql`](sql/09_customer_repeat_purchase.sql) | How often do customers come back (days between consecutive orders, active lifespan)? | LAG partitioned by customer, julianday arithmetic |
| 10 | [`10_media_type_revenue_share.sql`](sql/10_media_type_revenue_share.sql) | Which media formats does the store monetize, and what share does each hold? | 3-table JOIN, window function for share of total |
| 11 | [`11_top_artist_per_genre.sql`](sql/11_top_artist_per_genre.sql) | Who is the single highest-earning artist within each genre? | 5-table JOIN, ROW_NUMBER partitioned per group |
| 12 | [`12_quarterly_revenue_pivot.sql`](sql/12_quarterly_revenue_pivot.sql) | How is revenue distributed across quarters each year; is there seasonality? | CASE pivot (years x quarters), conditional SUM |

## How to Run

Requires Python 3.10+ with pandas and matplotlib.

```bash
pip install -r requirements.txt
python src/run_analysis.py
```

The runner:

1. Executes every `sql/*.sql` file in numeric order against `data/chinook.sqlite`.
2. Prints each business question with the first rows of its result set.
3. Writes every full result to `reports/results/<query_name>.csv`.
4. Renders the three summary charts to `reports/figures/`.

Any single query can also be run directly, for example:

```bash
sqlite3 data/chinook.sqlite < sql/05_monthly_revenue_trend.sql
```

## Project Structure

```
chinook-sql-analytics/
├── data/
│   └── chinook.sqlite            # Chinook sample database (SQLite)
├── sql/
│   ├── 01_revenue_by_country.sql
│   ├── ...                       # one business question per file
│   └── 12_quarterly_revenue_pivot.sql
├── src/
│   └── run_analysis.py           # executes queries, exports CSVs, draws charts
├── reports/
│   ├── results/                  # one CSV per query (generated)
│   └── figures/                  # summary charts (generated)
├── requirements.txt
└── README.md
```

## Data Source

Chinook sample database by Luis Rocha:
[lerocha/chinook-database](https://github.com/lerocha/chinook-database),
distributed under the MIT license. The SQLite file is committed to this repo
(`data/chinook.sqlite`) so the analysis is fully reproducible offline.
