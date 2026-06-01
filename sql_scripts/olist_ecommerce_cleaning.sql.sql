CREATE TABLE geolocation (
  geolocation_zip_code_prefix INT,
  geolocation_lat DECIMAL(10, 8),
  geolocation_lng DECIMAL(10, 8),
  geolocation_city VARCHAR(100),
  geolocation_state VARCHAR(10)
);

CREATE TABLE customers (
  customer_id VARCHAR(50) PRIMARY KEY,
  customer_unique_id VARCHAR(50),
  customer_zip_code_prefix INT,
  customer_city VARCHAR(100),
  customer_state VARCHAR(10)
);

CREATE TABLE sellers (
  seller_id VARCHAR(50) PRIMARY KEY,
  seller_zip_code_prefix INT,
  seller_city VARCHAR(100),
  seller_state VARCHAR(10)
);

CREATE TABLE products (
  product_id VARCHAR(50) PRIMARY KEY,
  product_category_name VARCHAR(100),
  product_name_lenght INT,
  product_description_lenght INT,
  product_photos_qty INT,
  product_weight_g INT,
  product_length_cm INT,
  product_height_cm INT,
  product_width_cm INT
);

CREATE TABLE orders (
  order_id VARCHAR(50) PRIMARY KEY,
  customer_id VARCHAR(50),
  order_status VARCHAR(30),
  order_purchase_timestamp TIMESTAMP,
  order_approved_at TIMESTAMP,
  order_delivered_carrier_date TIMESTAMP,
  order_delivered_customer_date TIMESTAMP,
  order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
  order_id VARCHAR(50),
  order_item_id INT,
  product_id VARCHAR(50),
  seller_id VARCHAR(50),
  shipping_limit_date TIMESTAMP,
  price DECIMAL(10, 2),
  freight_value DECIMAL(10, 2),
  PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE order_payments(
  order_id VARCHAR(50),
  payment_sequential INT,
  payment_type VARCHAR(30),
  payment_installments INT,
  payment_value DECIMAL(10, 2)
);

CREATE TABLE order_reviews (
  review_id VARCHAR(50),
  order_id VARCHAR(50),
  review_score INT,
  review_comment_title VARCHAR(255),
  review_comment_message TEXT,
  review_creation_date TIMESTAMP,
  review_answer_timestamp TIMESTAMP
);

CREATE TABLE product_category_translation (
  product_category_name VARCHAR(100),
  product_category_name_english VARCHAR(100)
);


SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_geolocation_dataset.csv'
INTO TABLE geolocation FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_customers_dataset.csv'
INTO TABLE customers FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_sellers_dataset.csv'
INTO TABLE sellers FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_products_dataset.csv'
INTO TABLE products FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_orders_dataset.csv'
INTO TABLE orders FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_order_items_dataset.csv'
INTO TABLE order_items FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_order_payments_dataset.csv'
INTO TABLE order_payments FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

-- 9. Traducere Categorii
LOAD DATA LOCAL INFILE 'C:/Users/User/Desktop/2.Proiect - Sales Analysis/product_category_name_translation.csv'
INTO TABLE product_category_translation FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES;

-- Data Quality CHECK 1: Referential Integrity check
-- Purpose: Verify if there are any "orphan" orders that do not link to an existing customer.
-- Expected Result: 0 rows (This confirms perfect referential integrity between tables).
SELECT COUNT(*) as orphan_orders_count
FROM orders o
LEFT JOIN customers c ON o.customer_id=c.customer_id
WHERE c.customer_id IS NULL;

-- Data Quality CHECK 2: Order Status Distribution
-- Purpose: Understand the breakdown of order statuses (delivery, canceled, shipped, etc) to know which records to include in the final sales calculations.
-- Expected Result: A list of statuses with 'delivered' as the clear majority.
SELECT order_status, COUNT(*) as total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Data Quality CHECK 3: Payment Value Anomalies
-- Purpose: Idntify any potential data entry errors, such as transactions with zero or negative monetary values.
-- Expected Result: 0 or a very low number of rows (vouchers or system errors to be filtered out later).
SELECT COUNT(*) as anomalous_payment_count
FROM order_payments
WHERE payment_value <=0;

-- VIEW 1: Cleaned Products Dimension
-- Purpose: Translate product categories from Portuguese to English and handle missing values.
-- Expected Result: A clean table of products wit English categories; missing categories labeled as 'Unknown'.
CREATE OR REPLACE VIEW v_products_cleaned AS
SELECT
  p.product_id,
  coalesce(t.product_category_name_english, p.product_category_name, 'Unknown') as product_category,
  p.product_weight_g,
  p.product_length_cm,
  p.product_height_cm,
  p.product_width_cm
FROM products p
LEFT JOIN product_category_translation t
  ON p.product_category_name=t.product_category_name;
  
SELECT * FROM v_products_cleaned LIMIT 5;
  
-- VIEW 2: Cleaned Customers Dimension
-- Purpose: Clean customer location data and ensure proper text formatting.
-- Expected Result: Unique customer IDs with properly structured city and state fields.
CREATE OR REPLACE VIEW v_customers_cleaned as
SELECT
  customer_id,
  customer_unique_id,
  customer_zip_code_prefix AS zip_code,
  UPPER(customer_city) AS city,
  UPPER(customer_state) AS state
FROM customers;

SELECT * FROM v_customers_cleaned LIMIT 5;

-- VIEW 3: Cleaned Seller Dimension
-- Purpose: Standardize seller location data and format citynames to uppercase.
-- Expected Result: A clean dimension table of unique seller locations.
CREATE OR REPLACE VIEW v_sellers_cleaned AS
SELECT 
  seller_id,
  seller_zip_code_prefix AS zip_code,
  UPPER(seller_city) AS city,
  UPPER(seller_state) AS state
FROM sellers;

SELECT * FROM v_sellers_cleaned LIMIT 5;

-- VIEW 4: Core E-Commerce Sales Fact Table
-- Purpose: Combine orders and line items, calculate total monetary values, and compute shipping duration metrics in days.
-- Expected Result: One row per order item containing price, freight, total value, and delivery performance metrics.
CREATE OR REPLACE VIEW v_sales_fact AS
SELECT 
  oi.order_id,
  oi.order_item_id,
  oi.product_id,
  oi.seller_id,
  o.customer_id,
  o.order_status,
  -- Key Calendar Dates
  o.order_purchase_timestamp as purchase_date,
  o.order_delivered_customer_date as actual_delivery_date,
  o.order_estimated_delivery_date as estimated_delivery_date,
  -- Raw Financial Metrics
  oi.price,
  oi.freight_value,
  (oi.price+oi.freight_value) as total_value,
   -- Logistic Performance: Actual vs Estimated Delivery Days (using DATEDIFF)
  DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp) as actual_delivery_days,
  DATEDIFF( o.order_estimated_delivery_date, o.order_purchase_timestamp) as estimated_delivery_days
FROM order_items oi
INNER JOIN orders o ON oi.order_id=o.order_id;

SELECT * FROM v_sales_fact LIMIT 5;

-- VIEW 5: Order Payments Dimension / Detail Table
-- Purpose: Consolidate payment methods and total values per order to analyze financial channel.
-- Expected Result: Clean financial rows showing payment types, installments, and amounts per transaction.
CREATE OR REPLACE VIEW v_payments_cleaned AS
SELECT
 order_id,
 payment_sequential,
 payment_type,
 payment_installments,
 payment_value
FROM order_payments;

SELECT * FROM v_payments_cleaned LIMIT 5;

SELECT * FROM v_products_cleaned;
SELECT * FROM v_customers_cleaned;
SELECT * FROM v_sellers_cleaned;
SELECT * FROM v_sales_fact;
SELECT * FROM v_payments_cleaned;

select count(*) from  v_sales_fact;