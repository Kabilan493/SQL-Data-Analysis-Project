-- =====================================================================
-- BrightCart: Business Data Analysis with SQL
-- 01_schema.sql : creates the database, tables, indexes and a helper view
-- Works on MySQL 8.0+ (MariaDB 10.5+ also runs it)
-- =====================================================================
CREATE DATABASE IF NOT EXISTS brightcart_db CHARACTER SET utf8mb4;
USE brightcart_db;

-- drop in dependency order so the script can be re-run safely
DROP VIEW  IF EXISTS sales_detail;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id    INT          PRIMARY KEY,
    category_name  VARCHAR(50)  NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id    INT            PRIMARY KEY,
    product_name  VARCHAR(80)    NOT NULL,
    category_id   INT            NOT NULL,
    unit_price    DECIMAL(10,2)  NOT NULL CHECK (unit_price > 0),   -- selling price (INR)
    cost_price    DECIMAL(10,2)  NOT NULL CHECK (cost_price > 0),   -- what BrightCart pays
    FOREIGN KEY (category_id) REFERENCES categories (category_id)
);

CREATE TABLE customers (
    customer_id    INT           PRIMARY KEY,
    customer_name  VARCHAR(80)   NOT NULL,
    email          VARCHAR(120)  NOT NULL UNIQUE,
    city           VARCHAR(50)   NOT NULL,
    state          VARCHAR(50)   NOT NULL,
    signup_date    DATE          NOT NULL
);

CREATE TABLE orders (
    order_id        INT          PRIMARY KEY,
    customer_id     INT          NOT NULL,
    order_date      DATE         NOT NULL,
    status          ENUM('Delivered', 'Cancelled', 'Returned') NOT NULL,
    payment_method  ENUM('UPI', 'Credit Card', 'Debit Card', 'Cash on Delivery', 'Net Banking') NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
);

CREATE TABLE order_items (
    order_item_id  INT            AUTO_INCREMENT PRIMARY KEY,
    order_id       INT            NOT NULL,
    product_id     INT            NOT NULL,
    quantity       INT            NOT NULL CHECK (quantity > 0),
    unit_price     DECIMAL(10,2)  NOT NULL,                         -- price at the time of sale
    discount_pct   DECIMAL(5,2)   NOT NULL DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100),
    FOREIGN KEY (order_id)   REFERENCES orders (order_id),
    FOREIGN KEY (product_id) REFERENCES products (product_id)
);

CREATE INDEX idx_orders_date   ON orders (order_date);
CREATE INDEX idx_orders_status ON orders (status);

-- One row per order line with customer, product, category, revenue and profit already worked out.
-- revenue = quantity x unit_price x (1 - discount);  profit = revenue - quantity x cost_price
CREATE VIEW sales_detail AS
SELECT oi.order_item_id, o.order_id, o.order_date, o.status, o.payment_method,
       c.customer_id, c.customer_name, c.city, c.state,
       p.product_id, p.product_name, cat.category_name,
       oi.quantity, oi.unit_price, oi.discount_pct,
       ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100), 2)                       AS revenue,
       ROUND(oi.quantity * (oi.unit_price * (1 - oi.discount_pct / 100) - p.cost_price), 2)      AS profit
FROM order_items oi
JOIN orders      o   ON o.order_id     = oi.order_id
JOIN customers   c   ON c.customer_id  = o.customer_id
JOIN products    p   ON p.product_id   = oi.product_id
JOIN categories  cat ON cat.category_id = p.category_id;
