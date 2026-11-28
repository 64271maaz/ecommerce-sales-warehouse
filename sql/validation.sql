-- Validation checks for ecommerce_dw
-- Run after loading the warehouse. Expected results are in the comments.

USE ecommerce_dw;

-- 1. Total revenue (dashboard: 13.59M)
SELECT SUM(price) AS total_revenue FROM fact_sales;

-- 2. Distinct orders (dashboard: 99K)
SELECT COUNT(DISTINCT order_key) AS distinct_orders FROM fact_sales;

-- 3. Null checks (price and freight should be 0)
SELECT
  SUM(CASE WHEN price IS NULL THEN 1 ELSE 0 END)         AS null_price,
  SUM(CASE WHEN freight_value IS NULL THEN 1 ELSE 0 END) AS null_freight,
  SUM(CASE WHEN delivery_days IS NULL THEN 1 ELSE 0 END) AS null_delivery,
  SUM(CASE WHEN review_score IS NULL THEN 1 ELSE 0 END)  AS null_review
FROM fact_sales;

-- 4. Negative delivery days (expected 0)
SELECT COUNT(*) AS negative_delivery FROM fact_sales WHERE delivery_days < 0;

-- 5. Review score range (expected 1 to 5)
SELECT MIN(review_score) AS min_score, MAX(review_score) AS max_score FROM fact_sales;

-- 6. Orphan checks (all expected 0)
SELECT COUNT(*) AS orphan_customer FROM fact_sales f
  LEFT JOIN dim_customer c ON f.customer_key = c.customer_key WHERE c.customer_key IS NULL;
SELECT COUNT(*) AS orphan_product FROM fact_sales f
  LEFT JOIN dim_product p ON f.product_key = p.product_key WHERE p.product_key IS NULL;
SELECT COUNT(*) AS orphan_seller FROM fact_sales f
  LEFT JOIN dim_seller s ON f.seller_key = s.seller_key WHERE s.seller_key IS NULL;
SELECT COUNT(*) AS orphan_date FROM fact_sales f
  LEFT JOIN dim_date d ON f.date_key = d.date_key WHERE d.date_key IS NULL;

-- 7. Date range (expected 2016-09-04 to 2018-10-17)
SELECT MIN(full_date) AS first_date, MAX(full_date) AS last_date FROM dim_date;

-- 8. Row counts (expected: 112650, 99441, 32951, 3095, 774)
SELECT COUNT(*) AS fact_rows FROM fact_sales;
SELECT COUNT(*) AS customers FROM dim_customer;
SELECT COUNT(*) AS products  FROM dim_product;
SELECT COUNT(*) AS sellers   FROM dim_seller;
SELECT COUNT(*) AS dates     FROM dim_date;
