-- E-Commerce Sales Analysis | MySQL 8
USE ecommerce_sales_analysis;

-- KPI rule: only Delivered orders count as sales. Revenue is quantity * transaction unit_price.
-- 01. Data validation: expected counts are 20, 15, 180, 280.
SELECT (SELECT COUNT(*) FROM customers) AS customers,
       (SELECT COUNT(*) FROM products) AS products,
       (SELECT COUNT(*) FROM orders) AS orders,
       (SELECT COUNT(*) FROM order_items) AS order_items;

-- 02. Overall delivered sales KPIs.
WITH order_totals AS (
  SELECT o.order_id, SUM(oi.quantity * oi.unit_price) AS order_value
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id
  WHERE o.status = 'Delivered' GROUP BY o.order_id
)
SELECT COUNT(*) AS delivered_orders,
       ROUND(SUM(order_value),2) AS delivered_revenue_inr,
       ROUND(AVG(order_value),2) AS average_order_value_inr
FROM order_totals;

-- 03. Revenue and order counts by status.
SELECT o.status, COUNT(DISTINCT o.order_id) AS order_count,
       ROUND(SUM(oi.quantity * oi.unit_price),2) AS item_value_inr
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
GROUP BY o.status ORDER BY item_value_inr DESC;

-- 04. Monthly delivered revenue.
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
WHERE o.status='Delivered' GROUP BY sales_month ORDER BY sales_month;

-- 05. Month-over-month revenue change (CTE + LAG).
WITH monthly AS (
  SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
         SUM(oi.quantity*oi.unit_price) AS revenue
  FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
  WHERE o.status='Delivered' GROUP BY sales_month
), compared AS (
  SELECT sales_month,revenue,LAG(revenue) OVER(ORDER BY sales_month) AS previous_revenue
  FROM monthly
)
SELECT sales_month,ROUND(revenue,2) AS revenue_inr,
       ROUND(previous_revenue,2) AS previous_month_inr,
       ROUND(100*(revenue-previous_revenue)/NULLIF(previous_revenue,0),2) AS mom_change_pct
FROM compared ORDER BY sales_month;

-- 06. Category revenue and units sold.
SELECT p.category,SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM order_items oi JOIN products p ON p.product_id=oi.product_id
JOIN orders o ON o.order_id=oi.order_id WHERE o.status='Delivered'
GROUP BY p.category ORDER BY revenue_inr DESC;

-- 07. Top 10 products by delivered revenue.
SELECT p.product_name,p.category,SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM order_items oi JOIN products p ON p.product_id=oi.product_id
JOIN orders o ON o.order_id=oi.order_id WHERE o.status='Delivered'
GROUP BY p.product_id,p.product_name,p.category ORDER BY revenue_inr DESC LIMIT 10;

-- 08. Top customers by delivered revenue.
SELECT c.customer_id,c.customer_name,COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM customers c JOIN orders o ON o.customer_id=c.customer_id
JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='Delivered'
GROUP BY c.customer_id,c.customer_name ORDER BY revenue_inr DESC LIMIT 10;

-- 09. Delivered revenue by state.
SELECT c.state,COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM customers c JOIN orders o ON o.customer_id=c.customer_id
JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='Delivered'
GROUP BY c.state ORDER BY revenue_inr DESC;

-- 10. Estimated gross profit and margin by product using fictional unit costs.
SELECT p.product_name,
       ROUND(SUM(oi.quantity*(oi.unit_price-p.unit_cost)),2) AS estimated_gross_profit_inr,
       ROUND(100*SUM(oi.quantity*(oi.unit_price-p.unit_cost)) /
             NULLIF(SUM(oi.quantity*oi.unit_price),0),2) AS estimated_margin_pct
FROM order_items oi JOIN products p ON p.product_id=oi.product_id
JOIN orders o ON o.order_id=oi.order_id WHERE o.status='Delivered'
GROUP BY p.product_id,p.product_name ORDER BY estimated_gross_profit_inr DESC;

-- 11. Repeat customers with at least two delivered orders.
SELECT c.customer_id,c.customer_name,COUNT(*) AS delivered_orders
FROM customers c JOIN orders o ON o.customer_id=c.customer_id
WHERE o.status='Delivered' GROUP BY c.customer_id,c.customer_name
HAVING COUNT(*)>=2 ORDER BY delivered_orders DESC,c.customer_name;

-- 12. Rank products within each category (CTE + DENSE_RANK).
WITH product_sales AS (
  SELECT p.category,p.product_id,p.product_name,
         SUM(oi.quantity*oi.unit_price) AS revenue
  FROM products p JOIN order_items oi ON oi.product_id=p.product_id
  JOIN orders o ON o.order_id=oi.order_id WHERE o.status='Delivered'
  GROUP BY p.category,p.product_id,p.product_name
)
SELECT category,product_name,ROUND(revenue,2) AS revenue_inr,
       DENSE_RANK() OVER(PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_sales ORDER BY category,category_rank;

-- 13. First delivered purchase date per customer.
WITH first_purchase AS (
  SELECT customer_id,MIN(order_date) AS first_order_date
  FROM orders WHERE status='Delivered' GROUP BY customer_id
)
SELECT c.customer_id,c.customer_name,f.first_order_date
FROM first_purchase f JOIN customers c ON c.customer_id=f.customer_id
ORDER BY f.first_order_date,c.customer_name;

-- 14. Category share and cumulative share of delivered revenue.
WITH category_sales AS (
  SELECT p.category,SUM(oi.quantity*oi.unit_price) AS revenue
  FROM products p JOIN order_items oi ON oi.product_id=p.product_id
  JOIN orders o ON o.order_id=oi.order_id WHERE o.status='Delivered'
  GROUP BY p.category
), shares AS (
  SELECT category,revenue,SUM(revenue) OVER() AS total_revenue,
         SUM(revenue) OVER(ORDER BY revenue DESC) AS cumulative_revenue
  FROM category_sales
)
SELECT category,ROUND(revenue,2) AS revenue_inr,
       ROUND(100*revenue/total_revenue,2) AS revenue_share_pct,
       ROUND(100*cumulative_revenue/total_revenue,2) AS cumulative_share_pct
FROM shares ORDER BY revenue DESC;

-- 15. Delivered orders containing multiple distinct products.
SELECT o.order_id,c.customer_name,COUNT(DISTINCT oi.product_id) AS distinct_products,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS basket_value_inr
FROM orders o JOIN customers c ON c.customer_id=o.customer_id
JOIN order_items oi ON oi.order_id=o.order_id WHERE o.status='Delivered'
GROUP BY o.order_id,c.customer_name HAVING COUNT(DISTINCT oi.product_id)>1
ORDER BY basket_value_inr DESC LIMIT 15;

-- 16. Cancellation rate across all orders.
SELECT COUNT(*) AS all_orders,
       SUM(status='Cancelled') AS cancelled_orders,
       ROUND(100*SUM(status='Cancelled')/COUNT(*),2) AS cancellation_rate_pct
FROM orders;

-- 17. Customers with no delivered orders (LEFT JOIN).
SELECT c.customer_id,c.customer_name
FROM customers c LEFT JOIN orders o
  ON o.customer_id=c.customer_id AND o.status='Delivered'
WHERE o.order_id IS NULL ORDER BY c.customer_id;

-- 18. Delivered revenue by weekday.
SELECT DAYNAME(o.order_date) AS weekday,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM orders o JOIN order_items oi ON oi.order_id=o.order_id
WHERE o.status='Delivered'
GROUP BY WEEKDAY(o.order_date),DAYNAME(o.order_date)
ORDER BY WEEKDAY(o.order_date);

-- 19. Products with above-average delivered revenue (subquery).
SELECT p.product_name,ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue_inr
FROM products p JOIN order_items oi ON oi.product_id=p.product_id
JOIN orders o ON o.order_id=oi.order_id WHERE o.status='Delivered'
GROUP BY p.product_id,p.product_name
HAVING SUM(oi.quantity*oi.unit_price) > (
  SELECT AVG(product_revenue) FROM (
    SELECT SUM(oi2.quantity*oi2.unit_price) AS product_revenue
    FROM order_items oi2 JOIN orders o2 ON o2.order_id=oi2.order_id
    WHERE o2.status='Delivered' GROUP BY oi2.product_id
  ) AS product_totals
)
ORDER BY revenue_inr DESC;

-- 20. Delivered orders by customer segment based on total delivered spend (CASE).
WITH customer_spend AS (
  SELECT c.customer_id,c.customer_name,
         COALESCE(SUM(CASE WHEN o.status='Delivered' THEN oi.quantity*oi.unit_price END),0) AS spend
  FROM customers c LEFT JOIN orders o ON o.customer_id=c.customer_id
  LEFT JOIN order_items oi ON oi.order_id=o.order_id
  GROUP BY c.customer_id,c.customer_name
)
SELECT customer_id,customer_name,ROUND(spend,2) AS delivered_spend_inr,
       CASE WHEN spend>=15000 THEN 'High value'
            WHEN spend>=7000 THEN 'Mid value'
            WHEN spend>0 THEN 'Low value'
            ELSE 'No delivered sales' END AS customer_segment
FROM customer_spend ORDER BY spend DESC,customer_name;
