-- STEP 1: split the raw data into three linked tables. Run the whole file once.
DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS invoice_items;
DROP TABLE IF EXISTS customers;

CREATE TABLE invoices AS
SELECT CAST(Invoice AS TEXT) AS invoice_no,
       MIN(InvoiceDate) AS invoice_date,
       MAX(CAST(NULLIF("Customer ID",'') AS INTEGER)) AS customer_id,
       MAX(Country) AS country
FROM raw
GROUP BY Invoice;

CREATE TABLE invoice_items AS
SELECT CAST(Invoice AS TEXT) AS invoice_no,
       StockCode AS stock_code,
       CAST(Quantity AS INTEGER) AS quantity,
       CAST(Price AS REAL) AS price
FROM raw;

CREATE TABLE customers AS
SELECT customer_id, country
FROM (SELECT customer_id, country,
             ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY invoice_date DESC) AS rn
      FROM invoices
      WHERE customer_id IS NOT NULL)
WHERE rn = 1;

CREATE INDEX idx_invoices ON invoices(invoice_no);
CREATE INDEX idx_customers ON customers(customer_id);
