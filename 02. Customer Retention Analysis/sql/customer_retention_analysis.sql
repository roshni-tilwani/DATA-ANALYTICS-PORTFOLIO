/* =====================================================================
   Customer Retention Analysis: SQL
   ---------------------------------------------------------------------
   Dataset : Online Retail II (UCI / Kaggle), a UK online gift shop,
             1 Dec 2009 to 9 Dec 2011, 1,067,371 rows, 8 columns:
             Invoice, StockCode, Description, Quantity, InvoiceDate,
             Price, "Customer ID", Country
   Tool    : DB Browser for SQLite (SQLite dialect)
   Goal    : Clean the raw sales data and build four summary tables
             (customers, monthly, countries, cohorts) that feed the
             Python segmentation step, the Excel summary and the
             Tableau dashboards.

   HOW TO RUN
   1. Import online_retail_II.csv into a table named  raw
      (File > Import > Table from CSV file, tick "Column names in
      first line"). raw is never changed after this.
   2. Run the sections below in order (Execute SQL tab), then
      Write Changes (Cmd/Ctrl + S).
   3. Export the four summary tables as CSV
      (File > Export > Table(s) as CSV file): customers, monthly,
      countries, cohorts.

   Every section ends with a check query and the result it should give.
   ===================================================================== */


/* ---------------------------------------------------------------------
   0. Sanity check on the raw import
   Expected: 1067371
   --------------------------------------------------------------------- */
SELECT COUNT(*) AS raw_rows FROM raw;


/* ---------------------------------------------------------------------
   1. CLEAN: one row per product line that counts as a real sale
   Removes:
     - cancelled orders (invoice number starts with 'C')
     - rows with no customer ID
     - rows with zero or negative quantity or price
   Adds:
     - Revenue = Quantity x Price
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS clean;

CREATE TABLE clean AS
SELECT
  Invoice,
  StockCode,
  Description,
  CAST(Quantity AS INTEGER)                  AS Quantity,
  InvoiceDate,
  CAST(Price AS REAL)                        AS Price,
  CAST(CAST("Customer ID" AS REAL) AS INTEGER) AS CustomerID,
  Country,
  CAST(Quantity AS INTEGER) * CAST(Price AS REAL) AS Revenue
FROM raw
WHERE Invoice NOT LIKE 'C%'
  AND "Customer ID" IS NOT NULL
  AND TRIM("Customer ID") <> ''
  AND CAST(Quantity AS INTEGER) > 0
  AND CAST(Price AS REAL) > 0;

-- Check. Expected: 805549 rows | 5878 customers | 17743429.18 revenue
SELECT
  COUNT(*)                    AS rows_,
  COUNT(DISTINCT CustomerID)  AS customers,
  ROUND(SUM(Revenue), 2)      AS total_revenue
FROM clean;


/* ---------------------------------------------------------------------
   2. CUSTOMERS: one row per customer
   orders, total spend, first and last purchase, and days since the
   last purchase. The data ends on 9 Dec 2011, so "today" is 10 Dec 2011.
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS customers;

CREATE TABLE customers AS
SELECT
  CustomerID,
  COUNT(DISTINCT Invoice)                         AS orders,
  ROUND(SUM(Revenue), 2)                          AS total_spend,
  MIN(date(InvoiceDate))                          AS first_purchase,
  MAX(date(InvoiceDate))                          AS last_purchase,
  CAST(julianday('2011-12-10')
       - julianday(MAX(date(InvoiceDate))) AS INTEGER) AS days_since_last
FROM clean
GROUP BY CustomerID;

-- Check. Expected: 5878 rows. Top spender: 18102 | 145 orders | 608821.65
SELECT COUNT(*) AS customer_rows FROM customers;
SELECT * FROM customers ORDER BY total_spend DESC LIMIT 5;


/* ---------------------------------------------------------------------
   3. MONTHLY: one row per month
   active customers, new customers (first purchase that month),
   returning customers (bought before, bought again) and revenue.
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS monthly;

CREATE TABLE monthly AS
WITH m AS (
  SELECT CustomerID,
         strftime('%Y-%m', InvoiceDate) AS month,
         SUM(Revenue)                   AS rev
  FROM clean
  GROUP BY CustomerID, month
)
SELECT
  m.month,
  COUNT(*) AS active_customers,
  SUM(CASE WHEN m.month = strftime('%Y-%m', c.first_purchase) THEN 1 ELSE 0 END) AS new_customers,
  SUM(CASE WHEN m.month >  strftime('%Y-%m', c.first_purchase) THEN 1 ELSE 0 END) AS returning_customers,
  ROUND(SUM(m.rev), 2) AS revenue
FROM m
JOIN customers c ON m.CustomerID = c.CustomerID
GROUP BY m.month
ORDER BY m.month;

-- Check. Expected: 25 months | 5878 new customers | revenue about 17743429
-- (the total is 1 paisa off because each month is rounded before adding)
SELECT COUNT(*) AS months,
       SUM(new_customers)      AS total_new,
       ROUND(SUM(revenue), 2)  AS total_revenue
FROM monthly;


/* ---------------------------------------------------------------------
   4. COUNTRIES: customers, orders and revenue per country
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS countries;

CREATE TABLE countries AS
SELECT
  Country,
  COUNT(DISTINCT CustomerID) AS customers,
  COUNT(DISTINCT Invoice)    AS orders,
  ROUND(SUM(Revenue), 2)     AS revenue
FROM clean
GROUP BY Country
ORDER BY revenue DESC;

-- Check. Expected top row: United Kingdom | 5350 | 33541 | 14723147.52
SELECT * FROM countries LIMIT 5;


/* ---------------------------------------------------------------------
   5. COHORTS: retention table
   A cohort = customers who first bought in the same month.
   months_since = how many months after that first month (0 = first month).
   active_customers = how many of the cohort bought again in that month.
   --------------------------------------------------------------------- */
DROP TABLE IF EXISTS cohorts;

CREATE TABLE cohorts AS
WITH a AS (
  SELECT DISTINCT CustomerID, strftime('%Y-%m', InvoiceDate) AS month
  FROM clean
)
SELECT
  strftime('%Y-%m', c.first_purchase) AS cohort_month,
  (CAST(substr(a.month, 1, 4) AS INTEGER) - CAST(substr(c.first_purchase, 1, 4) AS INTEGER)) * 12
    + CAST(substr(a.month, 6, 2) AS INTEGER) - CAST(substr(c.first_purchase, 6, 2) AS INTEGER)
    AS months_since,
  COUNT(DISTINCT a.CustomerID) AS active_customers
FROM a
JOIN customers c ON a.CustomerID = c.CustomerID
GROUP BY cohort_month, months_since
ORDER BY cohort_month, months_since;

-- Check. Expected: 5878 customers in month 0.
SELECT SUM(active_customers) AS total_at_month_0 FROM cohorts WHERE months_since = 0;

-- First cohort (Dec 2009). Expected: month 0 = 955, month 1 = 337, month 2 = 319 ...
SELECT * FROM cohorts WHERE cohort_month = '2009-12';


/* =====================================================================
   END. Next steps outside SQL:
   - Python (Colab): RFM scoring, segments (Champions / Loyal / At Risk /
     Lost), retention percentages and smoothed lines
   - Excel: segment summary and revenue-at-stake estimate
   - Tableau: two dashboards
   ===================================================================== */
