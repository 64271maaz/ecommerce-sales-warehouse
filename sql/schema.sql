CREATE TABLE dim_customer (
    customer_key INT PRIMARY KEY, customer_id VARCHAR(50),
    customer_city VARCHAR(100), customer_state VARCHAR(10));
CREATE TABLE dim_product (
    product_key INT PRIMARY KEY, product_id VARCHAR(50), product_category VARCHAR(100),
    product_weight_g FLOAT, product_length_cm FLOAT, product_height_cm FLOAT, product_width_cm FLOAT);
CREATE TABLE dim_seller (
    seller_key INT PRIMARY KEY, seller_id VARCHAR(50), seller_city VARCHAR(100), seller_state VARCHAR(10));
CREATE TABLE dim_date (
    date_key INT PRIMARY KEY, full_date DATE, day INT, month INT, month_name VARCHAR(20), quarter INT, year INT);
CREATE TABLE fact_sales (
    sales_id INT IDENTITY(1,1) PRIMARY KEY, order_key VARCHAR(50),
    customer_key INT FOREIGN KEY REFERENCES dim_customer(customer_key),
    product_key INT FOREIGN KEY REFERENCES dim_product(product_key),
    seller_key INT FOREIGN KEY REFERENCES dim_seller(seller_key),
    date_key INT FOREIGN KEY REFERENCES dim_date(date_key),
    price FLOAT, freight_value FLOAT, quantity INT, delivery_days FLOAT, review_score FLOAT);
