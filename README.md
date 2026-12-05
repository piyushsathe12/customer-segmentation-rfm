# Customer Segmentation using RFM and K-Means

**Live dashboard:** 
https://public.tableau.com/app/profile/piyush.sathe/viz/BAAssign/Overview?publish=yes
https://public.tableau.com/app/profile/piyush.sathe/viz/BAAssign/CustomerGroups?publish=yes
https://public.tableau.com/app/profile/piyush.sathe/viz/BAAssign/ActionList?publish=yes
https://public.tableau.com/app/profile/piyush.sathe/viz/BAAssign/Overview?publish=yes
## 1. Project Title & Executive Summary

**Problem:** A retailer cannot treat every customer the same way. Which customers should it reward, grow or win back?

**Why it matters:** Marketing money works harder when each offer matches how a customer actually buys.

**Scope:** 1,067,371 sales lines from a UK online retailer, December 2009 to December 2011. After cleaning, 5,878 customers were analysed.

**Headline finding:** 21% of customers bring in 74% of revenue.

Data: [Online Retail II, UCI Machine Learning Repository](https://archive.ics.uci.edu/dataset/502/online+retail+ii), licence CC BY 4.0. See `data/data_dictionary.md`.

## 2. Tech Stack

- **SQL:** SQLite (DB Browser for SQLite)
- **R:** tidyverse (dplyr, ggplot2, readr), cluster
- **Dashboard:** Tableau Public

## 3. Data Pipeline & Architecture

CSV file → SQLite → linked tables (customers, invoices, invoice_items) → cleaned sales → RFM table → R (EDA and K-Means) → segmented file → Tableau dashboard

- **Recency:** days since the last purchase, counted from the last date in the data
- **Frequency:** number of invoices
- **Monetary:** total spend

Cleaning removed cancellations, rows with zero or negative quantity or price, and sales with no customer ID.

## 4. Key SQL Code Highlights

### ROW_NUMBER: one country per customer
Some customers may appear with more than one country. This keeps the most recent one, so joins do not duplicate customers.

```sql
SELECT customer_id, country
FROM (SELECT customer_id, country,
             ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY invoice_date DESC) AS rn
      FROM invoices
      WHERE customer_id IS NOT NULL)
WHERE rn = 1;
```

### CTE and moving average: monthly revenue trend
The 3-month average smooths monthly ups and downs. December 2011 is only partly recorded.

```sql
WITH m AS (
  SELECT month, SUM(revenue) AS revenue
  FROM monthly_sales
  GROUP BY month
)
SELECT month, ROUND(revenue, 0) AS revenue,
       ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS moving_avg_3m
FROM m;
```

![Query A output](assets/sql_output_screenshots/query_a.png)

### RANK: top customers in each country
This finds the three highest spenders per country for targeted outreach.

```sql
WITH r AS (
  SELECT country, customer_id, monetary,
         RANK() OVER (PARTITION BY country ORDER BY monetary DESC) AS rnk
  FROM abt_customers
)
SELECT * FROM r WHERE rnk <= 3;
```

![Query B output](assets/sql_output_screenshots/query_b.png)

## 5. R Modeling Insights & Validation

### Exploratory analysis
![Distributions](assets/r_model_plots/rfm_distributions.png)
![Outliers](assets/r_model_plots/rfm_outliers.png)

The three measures were log-transformed and scaled so that very large spenders did not dominate the clustering.

### Choosing the number of groups

| Groups | Within-group spread | Silhouette |
| --- | --- | --- |
| 2 | 8514 | 0.434 |
| 3 | 6326 | 0.344 |
| 4 | 4918 | 0.364 |
| 5 | 4148 | 0.335 |
| 6 | 3574 | 0.337 |
| 7 | 3218 | 0.306 |
| 8 | 2913 | 0.314 |

![Elbow chart](assets/r_model_plots/elbow.png)

Two groups gave the highest silhouette score (0.434), but that is too broad for marketing action. Four groups were chosen (0.364), the best score among 3 to 8 groups, because they give distinct, actionable segments. The separation is moderate.

### Segment profiles (typical = median)

| Segment | Customers | Days since last purchase | Orders | Typical spend | Total revenue | Share of revenue |
| --- | --- | --- | --- | --- | --- | --- |
| Best customers | 1,222 (21%) | 16 | 13 | £5,056 | £13,187,972 | 74% |
| Slipping away | 1,539 (26%) | 187 | 4 | £1,411 | £2,938,113 | 17% |
| Recent, still growing | 1,170 (20%) | 23 | 3 | £749 | £995,534 | 6% |
| Mostly lost | 1,947 (33%) | 401 | 1 | £267 | £621,810 | 4% |

![Segments](assets/r_model_plots/segments.png)

### Limitations
- Sales with no customer ID are excluded, so revenue here is lower than total company sales.
- Non-product entries such as postage were not separately removed.
- The segments describe past behaviour. They do not prove what a customer will do next.

## 6. Dashboard Preview

Calculated fields used: Customers, Average Order Value, Country Spend (FIXED level of detail) and Inactive Customers (no purchase for over 90 days).

### Page 1: Overview
![Overview](assets/dashboard_previews/page1.png)

### Page 2: Customer Groups
![Customer Groups](assets/dashboard_previews/page2.png)

### Page 3: Action List
![Action List](assets/dashboard_previews/page3.png)

### Filtered view: Best customers
![Filtered](assets/dashboard_previews/filtered.png)

## 7. Business Insights & Strategic Recommendations

1. **Protect the best customers.** They are 21% of customers but 74% of revenue. Offer loyalty rewards and early access.
2. **Win back those slipping away.** They hold 17% of revenue and last bought about 187 days ago. Send personalised offers.
3. **Grow recent customers.** They bought about 23 days ago but have only about 3 orders. Encourage the next order with bundles or a limited-time discount.
4. **Spend little on mostly lost customers.** They are 33% of customers but only 4% of revenue. Use low-cost email.
