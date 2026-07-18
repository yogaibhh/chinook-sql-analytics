-- ============================================================
-- 06 | Sales Rep Performance
-- Question: How much revenue does each support rep manage, how
--           many customers do they serve, and how productive is
--           each rep per customer?
-- Techniques: 3-table JOIN across the employee-customer-invoice
--             relationship, GROUP BY, per-rep derived KPIs
-- ============================================================

SELECT
    e.EmployeeId                                              AS employee_id,
    e.FirstName || ' ' || e.LastName                          AS sales_rep,
    e.Title                                                   AS title,
    DATE(e.HireDate)                                          AS hire_date,
    COUNT(DISTINCT c.CustomerId)                              AS customers_managed,
    COUNT(i.InvoiceId)                                        AS orders,
    ROUND(SUM(i.Total), 2)                                    AS total_revenue,
    ROUND(SUM(i.Total) / COUNT(DISTINCT c.CustomerId), 2)     AS revenue_per_customer,
    ROUND(AVG(i.Total), 2)                                    AS avg_order_value
FROM Employee AS e
INNER JOIN Customer AS c
    ON c.SupportRepId = e.EmployeeId
INNER JOIN Invoice AS i
    ON i.CustomerId = c.CustomerId
GROUP BY e.EmployeeId, sales_rep, e.Title, e.HireDate
ORDER BY total_revenue DESC;
