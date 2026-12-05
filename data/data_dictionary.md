# Data dictionary

Source: Online Retail II, UCI Machine Learning Repository (CC BY 4.0)
https://archive.ics.uci.edu/dataset/502/online+retail+ii

| Column | Meaning |
| --- | --- |
| Invoice | Bill number. A number starting with C is a cancellation |
| StockCode | Product code |
| Description | Product name |
| Quantity | Units bought |
| InvoiceDate | Date and time of the bill |
| Price | Price of one unit, in pounds sterling |
| Customer ID | Customer number |
| Country | Customer's country |

## Columns created for analysis

| Column | Meaning |
| --- | --- |
| recency_days | Days between the customer's last purchase and the last date in the data |
| frequency | Number of bills |
| monetary | Total spend |
| segment | Group given by K-Means |
