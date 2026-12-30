-- =====================================================================
-- 03_basic_queries.sql : SELECT, WHERE, ORDER BY, LIMIT, DISTINCT, LIKE, IN, BETWEEN
-- =====================================================================
USE brightcart_db;

-- Q1. Premium products (price above 3,000), most expensive first
SELECT product_id, product_name, unit_price
FROM products
WHERE unit_price > 3000
ORDER BY unit_price DESC;

-- Q2. Tamil Nadu customers who joined in 2025
SELECT customer_name, city, signup_date
FROM customers
WHERE state = 'Tamil Nadu' AND signup_date >= '2025-01-01'
ORDER BY signup_date;

-- Q3. UPI orders delivered in the festive quarter (BETWEEN)
SELECT order_id, order_date, payment_method
FROM orders
WHERE status = 'Delivered'
  AND payment_method = 'UPI'
  AND order_date BETWEEN '2025-10-01' AND '2025-12-31'
ORDER BY order_date
LIMIT 10;

-- Q4. Customers in Chennai or Coimbatore (IN)
SELECT customer_name, city
FROM customers
WHERE city IN ('Chennai', 'Coimbatore')
ORDER BY city, customer_name;

-- Q5. Products with "Wireless" in the name (LIKE)
SELECT product_name, unit_price
FROM products
WHERE product_name LIKE '%Wireless%';

-- Q6. The 10 most recent orders
SELECT order_id, customer_id, order_date, status
FROM orders
ORDER BY order_date DESC, order_id DESC
LIMIT 10;

-- Q7. Which states and cities do customers come from? (DISTINCT)
SELECT DISTINCT state, city
FROM customers
ORDER BY state, city;

-- Q8. How many orders were cancelled?
SELECT COUNT(*) AS cancelled_orders
FROM orders
WHERE status = 'Cancelled';

-- Q9. Five products with the best profit margin (calculated columns)
SELECT product_name, unit_price, cost_price,
       unit_price - cost_price                                   AS profit_per_unit,
       ROUND((unit_price - cost_price) / unit_price * 100, 1)    AS margin_pct
FROM products
ORDER BY margin_pct DESC
LIMIT 5;
