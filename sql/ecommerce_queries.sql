-- E-commerce Sales Warehouse: analysis queries (Q1 to Q7)
-- Run in SQL Server Management Studio against ecommerce_dw.

USE ecommerce_dw;

-- Q1: Monthly revenue (year and month)
SELECT d.year, d.month, d.month_name, SUM(f.price) AS revenue
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;

-- Q2: Top 10 categories by revenue
SELECT TOP 10 p.product_category, SUM(f.price) AS revenue
FROM fact_sales f
JOIN dim_product p ON f.product_key = p.product_key
GROUP BY p.product_category
ORDER BY revenue DESC;

-- Q3: Seller ranking within each state (window function)
SELECT s.seller_state, s.seller_id,
       SUM(f.price) AS revenue,
       RANK() OVER (PARTITION BY s.seller_state ORDER BY SUM(f.price) DESC) AS state_rank
FROM fact_sales f
JOIN dim_seller s ON f.seller_key = s.seller_key
GROUP BY s.seller_state, s.seller_id
ORDER BY s.seller_state, state_rank;

-- Q4: Average delivery days and review score by seller state
SELECT s.seller_state,
       AVG(f.delivery_days) AS avg_delivery_days,
       AVG(f.review_score)  AS avg_review,
       COUNT(*)             AS item_count
FROM fact_sales f
JOIN dim_seller s ON f.seller_key = s.seller_key
GROUP BY s.seller_state
ORDER BY avg_delivery_days DESC;

-- Q5: Delivery band vs review score
SELECT
  CASE WHEN delivery_days <= 7  THEN '0-7 days'
       WHEN delivery_days <= 14 THEN '8-14 days'
       WHEN delivery_days <= 21 THEN '15-21 days'
       ELSE '22+ days' END AS delivery_band,
  AVG(review_score) AS avg_review,
  COUNT(*)          AS item_count
FROM fact_sales
WHERE delivery_days IS NOT NULL AND review_score IS NOT NULL
GROUP BY
  CASE WHEN delivery_days <= 7  THEN '0-7 days'
       WHEN delivery_days <= 14 THEN '8-14 days'
       WHEN delivery_days <= 21 THEN '15-21 days'
       ELSE '22+ days' END
ORDER BY MIN(delivery_days);

-- Q6: Roll-up by year and month, with year totals and grand total
SELECT
  CASE WHEN GROUPING(d.year) = 1 THEN 'Grand Total' ELSE CAST(d.year AS VARCHAR(4)) END AS year_label,
  CASE WHEN GROUPING(d.month) = 1 AND GROUPING(d.year) = 0 THEN 'Year Total'
       WHEN GROUPING(d.month) = 1 THEN ''
       ELSE CAST(d.month AS VARCHAR(2)) END AS month_label,
  SUM(f.price) AS revenue
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
GROUP BY ROLLUP (d.year, d.month)
ORDER BY GROUPING(d.year), d.year, GROUPING(d.month), d.month;

-- Q7: Slice (2017 only, by month)
SELECT d.month, SUM(f.price) AS revenue
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
WHERE d.year = 2017
GROUP BY d.month
ORDER BY d.month;
