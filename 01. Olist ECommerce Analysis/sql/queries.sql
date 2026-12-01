-- Olist E-Commerce Project: SQL Queries
-- 22 queries used in the SQL stage of the project, in the order they were run.
-- Tool: DB Browser for SQLite


-- 1. Preview the orders table
-- Confirms the orders file imported correctly.
SELECT * FROM olist_orders_dataset LIMIT 10;


-- 2. Count the orders
-- Checks that all 99,441 orders were imported.
SELECT COUNT(*) FROM olist_orders_dataset;


-- 3. Check that customers link to orders
-- Confirms customer_id works as the join key between the two tables.
SELECT c.customer_state, o.order_id, o.order_status, o.order_purchase_timestamp
FROM olist_customers_dataset c
JOIN olist_orders_dataset o ON c.customer_id = o.customer_id
LIMIT 10;


-- 4. List the state codes
-- Shows which state codes exist before grouping states into regions.
SELECT DISTINCT customer_state FROM olist_customers_dataset;


-- 5. Label items by price tier
-- Introduces CASE WHEN by sorting each item into a High, Medium or Low price tier.
SELECT order_id,
       price,
       CASE
           WHEN CAST(price AS REAL) >= 200 THEN 'High'
           WHEN CAST(price AS REAL) >= 50 THEN 'Medium'
           ELSE 'Low'
       END AS price_tier
FROM olist_order_items_dataset
LIMIT 20;


-- 6. Items and revenue per price tier
-- Combines CASE WHEN with GROUP BY to summarise each tier.
SELECT CASE
           WHEN CAST(price AS REAL) >= 200 THEN 'High'
           WHEN CAST(price AS REAL) >= 50 THEN 'Medium'
           ELSE 'Low'
       END AS price_tier,
       COUNT(*) AS items,
       ROUND(SUM(CAST(price AS REAL)), 2) AS revenue
FROM olist_order_items_dataset
GROUP BY price_tier;


-- 7. Count delivered and canceled orders
-- Counts several order outcomes in a single pass using CASE WHEN inside SUM.
SELECT COUNT(*) AS total_orders,
       SUM(CASE WHEN order_status = 'delivered' THEN 1 ELSE 0 END) AS delivered,
       SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS canceled
FROM olist_orders_dataset;


-- 8. Customers per region
-- Groups Brazilian states into regions using CASE WHEN on text values.
SELECT CASE
           WHEN customer_state IN ('SP','RJ','MG','ES') THEN 'Southeast'
           WHEN customer_state IN ('PR','SC','RS') THEN 'South'
           ELSE 'Other'
       END AS region,
       COUNT(*) AS customers
FROM olist_customers_dataset
GROUP BY region
ORDER BY customers DESC;


-- 9. Payment installment levels
-- Classifies each payment by its number of installments.
SELECT order_id,
       payment_type,
       payment_installments,
       payment_sequential,
       CASE
           WHEN CAST(payment_installments AS INTEGER) >= 2 THEN 'high'
           WHEN CAST(payment_installments AS INTEGER) >= 1 THEN 'normal'
           ELSE 'unknown'
       END AS installment_level
FROM olist_order_payments_dataset
LIMIT 20;


-- 10. Payments with fewer than one installment
-- Checks how many payments fall into the unknown level.
SELECT COUNT(*) FROM olist_order_payments_dataset
WHERE CAST(payment_installments AS INTEGER) < 1;


-- 11. Extract year and month from a date
-- Shows how strftime splits the text timestamp into usable parts.
SELECT order_id,
       order_purchase_timestamp,
       strftime('%Y', order_purchase_timestamp) AS year,
       strftime('%m', order_purchase_timestamp) AS month,
       strftime('%Y-%m', order_purchase_timestamp) AS year_month
FROM olist_orders_dataset
LIMIT 10;


-- 12. Orders and revenue by month
-- Produces the monthly trend that feeds the revenue chart.
SELECT strftime('%Y-%m', o.order_purchase_timestamp) AS year_month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(CAST(i.price AS REAL)), 2) AS revenue
FROM olist_orders_dataset o
JOIN olist_order_items_dataset i ON o.order_id = i.order_id
GROUP BY year_month
ORDER BY year_month;


-- 13. Days to deliver
-- Calculates delivery time with julianday, skipping orders that were never delivered.
SELECT order_id,
       ROUND(julianday(order_delivered_customer_date)
             - julianday(order_purchase_timestamp), 1) AS days_to_deliver
FROM olist_orders_dataset
WHERE NULLIF(order_delivered_customer_date, '') IS NOT NULL
LIMIT 20;


-- 14. Build dash_orders
-- Builds one row per order, combining customer, items, payments, reviews and
-- delivery status. Revenue is item price only, and late means delivered after
-- the estimated date.
DROP TABLE IF EXISTS dash_orders;
CREATE TABLE dash_orders AS
WITH items AS (
    SELECT order_id,
           COUNT(*) AS items_count,
           ROUND(SUM(CAST(price AS REAL)), 2) AS revenue,
           ROUND(SUM(CAST(freight_value AS REAL)), 2) AS freight
    FROM olist_order_items_dataset
    GROUP BY order_id
),
pay AS (
    SELECT order_id,
           ROUND(SUM(CAST(payment_value AS REAL)), 2) AS payment_total,
           MAX(payment_type) AS main_payment_type
    FROM olist_order_payments_dataset
    GROUP BY order_id
),
rev AS (
    SELECT order_id,
           ROUND(AVG(CAST(review_score AS REAL)), 2) AS review_score
    FROM olist_order_reviews_dataset
    GROUP BY order_id
)
SELECT o.order_id,
       c.customer_unique_id,
       c.customer_state,
       c.customer_city,
       o.order_status,
       DATE(o.order_purchase_timestamp) AS order_date,
       strftime('%Y-%m', o.order_purchase_timestamp) AS order_month,
       i.items_count,
       i.revenue,
       i.freight,
       p.payment_total,
       p.main_payment_type,
       r.review_score,
       ROUND(julianday(NULLIF(o.order_delivered_customer_date, ''))
             - julianday(o.order_purchase_timestamp), 1) AS delivery_days,
       CASE
           WHEN NULLIF(o.order_delivered_customer_date, '') IS NULL THEN 'Not delivered'
           WHEN julianday(o.order_delivered_customer_date)
                > julianday(o.order_estimated_delivery_date) THEN 'Late'
           ELSE 'On time'
       END AS delivery_status
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
LEFT JOIN items i ON o.order_id = i.order_id
LEFT JOIN pay p ON o.order_id = p.order_id
LEFT JOIN rev r ON o.order_id = r.order_id;


-- 15. Build dash_kpi_monthly
-- Monthly orders, customers, revenue and growth for the KPI cards and trend
-- chart. Excludes canceled and unavailable orders and covers 2017-01 to 2018-08.
DROP TABLE IF EXISTS dash_kpi_monthly;
CREATE TABLE dash_kpi_monthly AS
WITH monthly AS (
    SELECT order_month,
           COUNT(*) AS orders,
           COUNT(DISTINCT customer_unique_id) AS customers,
           ROUND(SUM(revenue), 2) AS revenue,
           ROUND(SUM(revenue) / COUNT(*), 2) AS avg_order_value,
           SUM(items_count) AS items_sold
    FROM dash_orders
    WHERE order_status NOT IN ('canceled', 'unavailable')
      AND order_month BETWEEN '2017-01' AND '2018-08'
    GROUP BY order_month
)
SELECT order_month,
       orders,
       customers,
       revenue,
       avg_order_value,
       items_sold,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
             / LAG(revenue) OVER (ORDER BY order_month), 1) AS revenue_growth_pct,
       ROUND(100.0 * (orders - LAG(orders) OVER (ORDER BY order_month))
             / LAG(orders) OVER (ORDER BY order_month), 1) AS orders_growth_pct
FROM monthly
ORDER BY order_month;


-- 16. Build dash_category_sales
-- Revenue, average price and review score per product category, with English
-- category names.
DROP TABLE IF EXISTS dash_category_sales;
CREATE TABLE dash_category_sales AS
-- Columns are renamed by position because the CSV header carries a hidden character.
WITH tr(cat_pt, cat_en) AS (
    SELECT * FROM product_category_name_translation
)
SELECT COALESCE(tr.cat_en,
                p.product_category_name,
                'unknown') AS category,
       COUNT(*) AS items_sold,
       COUNT(DISTINCT i.order_id) AS orders,
       ROUND(SUM(CAST(i.price AS REAL)), 2) AS revenue,
       ROUND(AVG(CAST(i.price AS REAL)), 2) AS avg_price,
       ROUND(AVG(d.review_score), 2) AS avg_review_score,
       ROUND(100.0 * SUM(CAST(i.price AS REAL))
             / SUM(SUM(CAST(i.price AS REAL))) OVER (), 2) AS revenue_share_pct
FROM olist_order_items_dataset i
JOIN dash_orders d ON i.order_id = d.order_id
JOIN olist_products_dataset p ON i.product_id = p.product_id
LEFT JOIN tr
       ON p.product_category_name = tr.cat_pt
WHERE d.order_status NOT IN ('canceled', 'unavailable')
GROUP BY category
ORDER BY revenue DESC;


-- 17. Build dash_state_sales
-- Orders, revenue, delivery time and review score per customer state.
DROP TABLE IF EXISTS dash_state_sales;
CREATE TABLE dash_state_sales AS
SELECT customer_state,
       COUNT(*) AS orders,
       COUNT(DISTINCT customer_unique_id) AS customers,
       ROUND(SUM(revenue), 2) AS revenue,
       ROUND(SUM(revenue) / COUNT(*), 2) AS avg_order_value,
       ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
       ROUND(AVG(review_score), 2) AS avg_review_score
FROM dash_orders
WHERE order_status NOT IN ('canceled', 'unavailable')
GROUP BY customer_state
ORDER BY revenue DESC;


-- 18. Build dash_delivery_monthly
-- On-time and late delivered orders per month.
DROP TABLE IF EXISTS dash_delivery_monthly;
CREATE TABLE dash_delivery_monthly AS
SELECT order_month,
       COUNT(*) AS delivered_orders,
       SUM(CASE WHEN delivery_status = 'On time' THEN 1 ELSE 0 END) AS on_time_orders,
       SUM(CASE WHEN delivery_status = 'Late' THEN 1 ELSE 0 END) AS late_orders,
       ROUND(100.0 * SUM(CASE WHEN delivery_status = 'On time' THEN 1 ELSE 0 END)
             / COUNT(*), 1) AS on_time_pct,
       ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
       ROUND(AVG(review_score), 2) AS avg_review_score
FROM dash_orders
WHERE order_status = 'delivered'
  AND delivery_status IN ('On time', 'Late')
  AND order_month BETWEEN '2017-01' AND '2018-08'
GROUP BY order_month
ORDER BY order_month;


-- 19. Build dash_payment_mix
-- Payment value and installment profile per payment type.
DROP TABLE IF EXISTS dash_payment_mix;
CREATE TABLE dash_payment_mix AS
SELECT payment_type,
       COUNT(*) AS payments,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(CAST(payment_value AS REAL)), 2) AS total_value,
       ROUND(AVG(CAST(payment_installments AS REAL)), 1) AS avg_installments,
       ROUND(100.0 * SUM(CAST(payment_value AS REAL))
             / SUM(SUM(CAST(payment_value AS REAL))) OVER (), 1) AS value_share_pct,
       CASE
           WHEN AVG(CAST(payment_installments AS REAL)) >= 3 THEN 'High installments'
           WHEN AVG(CAST(payment_installments AS REAL)) >= 1.5 THEN 'Some installments'
           ELSE 'Mostly upfront'
       END AS installment_profile
FROM olist_order_payments_dataset
WHERE payment_type <> 'not_defined'
GROUP BY payment_type
ORDER BY total_value DESC;


-- 20. Build dash_sellers
-- Orders, revenue, review score and late-delivery rate per seller.
DROP TABLE IF EXISTS dash_sellers;
CREATE TABLE dash_sellers AS
SELECT s.seller_id,
       s.seller_state,
       s.seller_city,
       COUNT(DISTINCT i.order_id) AS orders,
       COUNT(*) AS items_sold,
       ROUND(SUM(CAST(i.price AS REAL)), 2) AS revenue,
       ROUND(AVG(d.review_score), 2) AS avg_review_score,
       ROUND(100.0 * SUM(CASE WHEN d.delivery_status = 'Late' THEN 1 ELSE 0 END)
             / SUM(CASE WHEN d.delivery_status IN ('Late','On time') THEN 1 ELSE 0 END), 1)
             AS late_pct
FROM olist_order_items_dataset i
JOIN olist_sellers_dataset s ON i.seller_id = s.seller_id
JOIN dash_orders d ON i.order_id = d.order_id
WHERE d.order_status NOT IN ('canceled', 'unavailable')
GROUP BY s.seller_id, s.seller_state, s.seller_city
ORDER BY revenue DESC;


-- 21. Check the delivery status values
-- Confirms that On time, Late and Not delivered all exist in dash_orders.
SELECT delivery_status, COUNT(*) AS orders
FROM dash_orders
GROUP BY delivery_status;


-- 22. Count on-time orders in the raw data
-- Cross-checks the on-time count against the original orders table.
SELECT COUNT(*) AS should_be_on_time
FROM olist_orders_dataset
WHERE julianday(order_delivered_customer_date) <= julianday(order_estimated_delivery_date);
