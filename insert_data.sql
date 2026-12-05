-- MySQL 8 data loader. Run database_setup.sql first.
-- Save/keep this script in the project root beside the dataset/ folder.
-- If LOCAL INFILE is disabled, use Workbench > Table Data Import Wizard and
-- import each CSV into its matching table in the order shown below.
USE ecommerce_sales_analysis;

LOAD DATA LOCAL INFILE 'dataset/customers.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id, customer_name, city, state, country);

LOAD DATA LOCAL INFILE 'dataset/products.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id, category, product_name, unit_price, unit_cost);

LOAD DATA LOCAL INFILE 'dataset/orders.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id, customer_id, order_date, status);

LOAD DATA LOCAL INFILE 'dataset/order_items.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_item_id, order_id, product_id, quantity, unit_price);

SELECT 'customers' AS table_name, COUNT(*) AS rows_loaded FROM customers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;
