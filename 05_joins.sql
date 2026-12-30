-- =====================================================================
-- 05_joins.sql : INNER JOIN, LEFT JOIN, multi-table joins, join with a derived table
-- =====================================================================
USE brightcart_db;

-- J1. INNER JOIN: every product with its category
SELECT p.product_id, p.product_name, cat.category_name, p.unit_price
FROM products p
INNER JOIN categories cat ON cat.category_id = p.category_id
ORDER BY cat.category_name, p.unit_price DESC;

-- J2. INNER JOIN: the 10 latest orders with the customer's name and city
SELECT o.order_id, o.order_date, c.customer_name, c.city, o.status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
ORDER BY o.order_date DESC, o.order_id DESC
LIMIT 10;

-- J3. LEFT JOIN + IS NULL: customers who have never placed an order
SELECT c.customer_id, c.customer_name, c.city, c.signup_date
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- J4. LEFT JOIN + IS NULL: products that have never been sold
SELECT p.product_id, p.product_name, cat.category_name
FROM products p
JOIN categories cat ON cat.category_id = p.category_id
LEFT JOIN order_items oi ON oi.product_id = p.product_id
WHERE oi.order_item_id IS NULL;

-- J5. Orders per customer, including customers with zero (LEFT JOIN + COUNT of the right-hand column)
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS orders_placed
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY orders_placed DESC, c.customer_id
LIMIT 10;

-- J6. Five-table join: revenue by category inside each city (top 10 combinations)
SELECT c.city, cat.category_name,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS revenue
FROM order_items oi
JOIN orders      o   ON o.order_id      = oi.order_id
JOIN customers   c   ON c.customer_id   = o.customer_id
JOIN products    p   ON p.product_id    = oi.product_id
JOIN categories  cat ON cat.category_id = p.category_id
WHERE o.status = 'Delivered'
GROUP BY c.city, cat.category_name
ORDER BY revenue DESC
LIMIT 10;

-- J7. Top 10 customers by lifetime value
SELECT c.customer_id, c.customer_name, c.city,
       COUNT(DISTINCT o.order_id)                                               AS delivered_orders,
       ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)), 2) AS lifetime_value
FROM customers c
JOIN orders      o  ON o.customer_id = c.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.customer_name, c.city
ORDER BY lifetime_value DESC
LIMIT 10;

-- J8. Join with a derived table: products priced above their own category's average
SELECT p.product_name, cat.category_name, p.unit_price, ca.avg_price
FROM products p
JOIN categories cat ON cat.category_id = p.category_id
JOIN (SELECT category_id, ROUND(AVG(unit_price), 2) AS avg_price
      FROM products
      GROUP BY category_id) ca ON ca.category_id = p.category_id
WHERE p.unit_price > ca.avg_price
ORDER BY cat.category_name, p.unit_price DESC;
