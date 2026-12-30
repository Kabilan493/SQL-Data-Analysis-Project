-- =====================================================================
-- 06_business_insights.sql : CTEs and window functions that answer business questions
-- (needs MySQL 8.0+ for WITH and window functions)
-- =====================================================================
USE brightcart_db;

-- I1. Monthly revenue and month-on-month growth
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(revenue) AS revenue
    FROM sales_detail
    WHERE status = 'Delivered'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month)) * 100 / LAG(revenue) OVER (ORDER BY month), 1) AS mom_growth_pct
FROM monthly
ORDER BY month;

-- I2. Running total of revenue through the year
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(revenue) AS revenue
    FROM sales_detail
    WHERE status = 'Delivered'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT month,
       ROUND(revenue, 2)                                   AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2)        AS running_total
FROM monthly
ORDER BY month;

-- I3. Best-selling product (by units) in every category
WITH ranked AS (
    SELECT category_name, product_name, SUM(quantity) AS units_sold,
           ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY SUM(quantity) DESC) AS rn
    FROM sales_detail
    WHERE status = 'Delivered'
    GROUP BY category_name, product_name
)
SELECT category_name, product_name, units_sold
FROM ranked
WHERE rn = 1
ORDER BY units_sold DESC;

-- I4. Top 5 products by profit
SELECT product_name, category_name,
       SUM(quantity)           AS units_sold,
       ROUND(SUM(profit), 2)   AS profit
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY product_id, product_name, category_name
ORDER BY profit DESC
LIMIT 5;

-- I5. Customer segments by lifetime value (Gold >= 40,000; Silver >= 12,000; otherwise Bronze)
WITH ltv AS (
    SELECT customer_id, SUM(revenue) AS spent
    FROM sales_detail
    WHERE status = 'Delivered'
    GROUP BY customer_id
),
seg AS (
    SELECT spent,
           CASE WHEN spent >= 40000 THEN 'Gold'
                WHEN spent >= 12000 THEN 'Silver'
                ELSE 'Bronze' END AS segment
    FROM ltv
)
SELECT segment,
       COUNT(*)                                           AS customers,
       ROUND(SUM(spent), 2)                               AS revenue,
       ROUND(SUM(spent) * 100 / SUM(SUM(spent)) OVER (), 1) AS revenue_share_pct
FROM seg
GROUP BY segment
ORDER BY MIN(spent) DESC;

-- I6. Repeat-customer rate (customers with more than one delivered order)
WITH per_customer AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS orders
    FROM sales_detail
    WHERE status = 'Delivered'
    GROUP BY customer_id
)
SELECT COUNT(*)                                  AS buyers,
       SUM(orders > 1)                           AS repeat_buyers,
       ROUND(SUM(orders > 1) * 100 / COUNT(*), 1) AS repeat_rate_pct
FROM per_customer;

-- I7. Cancellation and return rate by category (share of order lines)
SELECT category_name,
       COUNT(*)                                             AS order_lines,
       ROUND(SUM(status = 'Cancelled') * 100 / COUNT(*), 1) AS cancelled_pct,
       ROUND(SUM(status = 'Returned')  * 100 / COUNT(*), 1) AS returned_pct
FROM sales_detail
GROUP BY category_name
ORDER BY returned_pct DESC;

-- I8. Do discounts lift the quantity bought? (delivered lines grouped by discount size)
SELECT CASE WHEN discount_pct = 0  THEN '1. No discount'
            WHEN discount_pct <= 10 THEN '2. 5-10% off'
            ELSE '3. 15-20% off' END       AS discount_band,
       COUNT(*)                            AS order_lines,
       ROUND(AVG(quantity), 2)             AS avg_units_per_line,
       ROUND(SUM(revenue), 2)              AS revenue
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY discount_band
ORDER BY discount_band;

-- I9. Weekday vs weekend
SELECT CASE WHEN DAYOFWEEK(order_date) IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
       COUNT(DISTINCT order_id)                                  AS orders,
       ROUND(SUM(revenue), 2)                                    AS revenue,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2)         AS avg_order_value
FROM sales_detail
WHERE status = 'Delivered'
GROUP BY day_type;

-- I10. Festive season (Oct-Nov) vs the other months: average monthly revenue
WITH monthly AS (
    SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(revenue) AS revenue
    FROM sales_detail
    WHERE status = 'Delivered'
    GROUP BY DATE_FORMAT(order_date, '%Y-%m')
)
SELECT CASE WHEN month IN ('2025-10', '2025-11') THEN 'Festive (Oct-Nov)' ELSE 'Other 10 months' END AS period,
       COUNT(*)                        AS months,
       ROUND(AVG(revenue), 2)          AS avg_monthly_revenue
FROM monthly
GROUP BY period;
