
CREATE VIEW abt_customers AS
WITH last_day AS (
  SELECT MAX(invoice_date) AS d FROM clean_sales
)
SELECT s.customer_id,
       s.country,
       CAST(julianday(l.d) - julianday(MAX(s.invoice_date)) AS INTEGER) AS recency_days,
       COUNT(DISTINCT s.invoice_no) AS frequency,
       ROUND(SUM(s.revenue), 2) AS monetary
FROM clean_sales s
CROSS JOIN last_day l
GROUP BY s.customer_id, s.country, l.d;

-- Monthly sales per customer, for trend charts
CREATE VIEW monthly_sales AS
SELECT customer_id,
       strftime('%Y-%m-01', invoice_date) AS month,
       COUNT(DISTINCT invoice_no) AS orders,
       ROUND(SUM(revenue), 2) AS revenue
FROM clean_sales
GROUP BY customer_id, strftime('%Y-%m-01', invoice_date);

-- Query A: monthly revenue with a 3-month moving average
WITH m AS (
  SELECT month, SUM(revenue) AS revenue
  FROM monthly_sales
  GROUP BY month
)
SELECT month, ROUND(revenue, 0) AS revenue,
       ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS moving_avg_3m
FROM m;

-- Query B: top 3 customers by spend in each country
WITH r AS (
  SELECT country, customer_id, monetary,
         RANK() OVER (PARTITION BY country ORDER BY monetary DESC) AS rnk
  FROM abt_customers
)
SELECT * FROM r WHERE rnk <= 3;
