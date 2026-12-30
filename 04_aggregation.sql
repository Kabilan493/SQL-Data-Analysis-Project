-- =====================================================================
-- 04_aggregation.sql : COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
-- "Revenue" counts Delivered orders only, after discounts (see view sales_detail).
-- =====================================================================
USE brightcart_db;

-- A1. Headline numbers for the year
SELECT COUNT(DISTINCT order_id)                             AS delivered_orders,
       COUNT(DISTINCT customer_id)                          AS buying_customers,
       SUM(quantity)                                        AS units_sold,
       ROUND(SUM(revenue), 2)                               AS revenue,
       ROUND(SUM(profit), 2)                                AS profit,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2)    AS avg_order_value,
       ROUND(SUM(profit) / SUM(revenue) * 100, 1)           AS profit_margin_pct
FROM sales_detail
WHERE status = 'Delivered';

-- A2. Order status split
SELECT status,
       COUNT(*)                                    AS orders,
       ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (), 1) AS pct_of_orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

-- A3. Revenue, profit and margin by category
SELECT category_name,
       SUM(quantity)                                AS units_sold,
       ROUND(SUM(revenue), 2)                       AS revenue,
       ROUND(SUM(profit), 2)                        AS profit,
       ROUND(SUM(profit) / SUM(revenue) * 100, 1)   AS margin_pct
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY category_name
ORDER BY revenue DESC;

-- A4. Payment methods: how many orders, and how many get cancelled?
SELECT payment_method,
       COUNT(*)                                          AS orders,
       SUM(status = 'Cancelled')                         AS cancelled,
       ROUND(SUM(status = 'Cancelled') * 100 / COUNT(*), 1) AS cancel_rate_pct
FROM orders
GROUP BY payment_method
ORDER BY orders DESC;

-- A5. Revenue by city
SELECT state, city,
       COUNT(DISTINCT order_id)  AS orders,
       ROUND(SUM(revenue), 2)    AS revenue
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY state, city
ORDER BY revenue DESC;

-- A6. Monthly orders and revenue
SELECT DATE_FORMAT(order_date, '%Y-%m')  AS month,
       COUNT(DISTINCT order_id)          AS orders,
       ROUND(SUM(revenue), 2)            AS revenue
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY DATE_FORMAT(order_date, '%Y-%m')
ORDER BY month;

-- A7. HAVING: loyal customers with 4 or more delivered orders
SELECT customer_name,
       COUNT(DISTINCT order_id)  AS delivered_orders,
       ROUND(SUM(revenue), 2)    AS total_spent
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY customer_id, customer_name
HAVING COUNT(DISTINCT order_id) >= 4
ORDER BY total_spent DESC;

-- A8. HAVING: products that sold more than 40 units
SELECT product_name, SUM(quantity) AS units_sold
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY product_id, product_name
HAVING SUM(quantity) > 40
ORDER BY units_sold DESC;

-- A9. MIN / MAX / AVG price in each category
SELECT cat.category_name,
       COUNT(*)                    AS products,
       MIN(p.unit_price)           AS cheapest,
       MAX(p.unit_price)           AS dearest,
       ROUND(AVG(p.unit_price), 2) AS average_price
FROM products p
JOIN categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_id, cat.category_name
ORDER BY average_price DESC;
