-- STEP 2: join the tables and remove bad rows. Run the whole file.
DROP TABLE IF EXISTS clean_sales;

CREATE TABLE clean_sales AS
SELECT i.invoice_no,
       i.customer_id,
       COALESCE(c.country, 'Unknown') AS country,
       date(i.invoice_date) AS invoice_date,
       t.stock_code,
       t.quantity,
       t.price,
       ROUND(t.quantity * t.price, 2) AS revenue
FROM invoice_items t
INNER JOIN invoices i ON t.invoice_no = i.invoice_no
LEFT JOIN customers c ON i.customer_id = c.customer_id
WHERE i.customer_id IS NOT NULL
  AND i.invoice_no NOT LIKE 'C%'     -- remove cancellations
  AND t.quantity > 0
  AND t.price > 0;
