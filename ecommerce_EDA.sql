-- Exploratory Data Analysis

-- Sales and Revenue
-- 1. What are the total revenue, total orders, and average order value broken down by time period and category?
-- 2. Which product categories generate the highest total revenue and total orders?
-- 3. What are the most popular payment type? What is the relationship between payment type and order value?

SELECT *
FROM orders;

SELECT *
FROM order_items;

SELECT DISTINCT(order_status)
FROM orders;

-- 1.1
SELECT ROUND(SUM(price) + SUM(shipping_charges), 2) AS total_revenue, YEAR(order_purchase_timestamp) AS 'year'
FROM order_items oi
JOIN orders o
	ON o.order_id = oi.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY YEAR(order_purchase_timestamp);

-- 1.2
SELECT YEAR(order_purchase_timestamp) AS 'year', 
QUARTER(order_purchase_timestamp) AS 'quarter',
ROUND(SUM(price) + SUM(shipping_charges), 2) AS total_revenue
FROM order_items oi
JOIN orders o
	ON o.order_id = oi.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY YEAR(order_purchase_timestamp), QUARTER(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp), QUARTER(order_purchase_timestamp);

-- 1.3
SELECT COUNT(oi.order_id) AS total_orders, YEAR(order_purchase_timestamp) AS 'year'
FROM order_items oi
JOIN orders o
	ON o.order_id = oi.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY YEAR(order_purchase_timestamp);

-- 1.4
SELECT YEAR(order_purchase_timestamp) AS 'year', 
QUARTER(order_purchase_timestamp) AS 'quarter',
COUNT(oi.order_id) AS total_orders
FROM order_items oi
JOIN orders o
	ON o.order_id = oi.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY YEAR(order_purchase_timestamp), QUARTER(order_purchase_timestamp)
ORDER BY YEAR(order_purchase_timestamp), QUARTER(order_purchase_timestamp);

-- 1.5
SELECT ROUND(AVG(price), 2) AS avg_order_value, YEAR(order_purchase_timestamp) AS 'year'
FROM order_items oi
JOIN orders o
	ON o.order_id = oi.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY YEAR(order_purchase_timestamp);


-- 2.1
SELECT product_category_name AS product_category,
ROUND(SUM(price) + SUM(shipping_charges), 2) AS total_revenue, 
RANK()OVER (ORDER BY ROUND(SUM(price) + SUM(shipping_charges), 2) DESC) AS `rank`
FROM order_items oi
JOIN products p
	ON oi.product_id = p.product_id
JOIN orders o
	ON oi.order_id = o.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY product_category_name;

-- 2.2
SELECT product_category_name AS product_category,
COUNT(oi.order_id) AS total_orders,
RANK()OVER (ORDER BY COUNT(oi.order_id) DESC) AS `rank`
FROM order_items oi
JOIN products p
	ON oi.product_id = p.product_id
JOIN orders o
	ON oi.order_id = o.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY product_category_name;


SELECT product_category_name AS product_category,
COUNT(oi.order_id) AS total_orders
FROM order_items oi
JOIN products p
	ON oi.product_id = p.product_id
JOIN orders o
	ON oi.order_id = o.order_id
WHERE order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY product_category_name
ORDER BY COUNT(oi.order_id) DESC;


-- 3.1
SELECT payment_type, COUNT(order_id) AS order_count
FROM payments
GROUP BY payment_type
ORDER BY COUNT(order_id) DESC;

-- 3.2
SELECT payment_type, ROUND(AVG(payment_value),2) AS avg_payment_value
FROM payments
GROUP BY payment_type
ORDER BY AVG(payment_value) DESC;

SELECT payment_type, ROUND(SUM(payment_value),2) AS total_payment_value
FROM payments
GROUP BY payment_type
ORDER BY SUM(payment_value) DESC;


-- Operations and Fulfillment
-- 4. What is the average time between order purchase time and order delivered time overall and by customer state? 
-- 5. How does the actual delivery time compare to estimated delivery time, and what is the average variance overall and by customer state?
-- 6. What is the overall distribution of order_status? What is the percentage of canceled orders?

-- 4.1

SELECT ROUND(AVG(TIMESTAMPDIFF(DAY, order_purchase_date, order_delivered_date)), 0) AS avg_del_days
FROM orders o
WHERE order_purchase_date IS NOT NULL AND 
order_delivered_date IS NOT NULL AND
order_status != 'canceled' AND
order_status != 'unavailable';


-- 4.2
SELECT customer_state, ROUND(AVG(TIMESTAMPDIFF(DAY, order_purchase_date, order_delivered_date)), 0) AS avg_del_days
FROM orders o
JOIN customers c
	ON o.customer_id = c.customer_id
WHERE order_purchase_date IS NOT NULL AND 
order_delivered_date IS NOT NULL AND
order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY customer_state;

-- 5.1
SELECT ROUND(AVG(TIMESTAMPDIFF(DAY, order_estimated_delivery_date, order_delivered_date)), 0) AS del_days_variance
FROM orders o
WHERE order_purchase_date IS NOT NULL AND 
order_delivered_date IS NOT NULL AND
order_status != 'canceled' AND
order_status != 'unavailable';

-- 5.2
SELECT customer_state, ROUND(AVG(TIMESTAMPDIFF(DAY, order_estimated_delivery_date, order_delivered_date)), 0) AS del_days_variance
FROM orders o
JOIN customers c
	ON o.customer_id = c.customer_id
WHERE order_purchase_date IS NOT NULL AND 
order_delivered_date IS NOT NULL AND
order_status != 'canceled' AND
order_status != 'unavailable'
GROUP BY customer_state;

-- 6.1
SELECT order_status, COUNT(order_status) AS order_count
FROM orders
GROUP BY order_status;

-- 6.2
WITH canceled_orders AS
(SELECT order_id, order_status
FROM orders
WHERE order_status= 'canceled')
SELECT ROUND(((COUNT(co.order_id)/COUNT(o.order_id)) * 100), 2) AS cancellation_rate
FROM orders o
LEFT JOIN canceled_orders CO
	ON o.order_id = co.order_id;
    
-- Customer and Geographic 
-- 7. What is the distribution of customers across different states and cities? 
-- 8. Which locations are the top contributors to total revenue and orders volume?

-- 7.1
SELECT customer_state, COUNT(customer_id) AS customer_count
FROM customers
GROUP BY customer_state
ORDER BY COUNT(customer_id) DESC;

-- 7.2
SELECT customer_city, customer_state, COUNT(customer_id) AS customer_count
FROM customers
GROUP BY customer_city, customer_state
ORDER BY COUNT(customer_id) DESC;


-- 8.1
SELECT customer_state, ROUND(SUM(price) + SUM(shipping_charges), 2) AS total_revenue
FROM customers c
JOIN orders o
	ON c.customer_id = o.customer_id
JOIN order_items oi
	ON o.order_id = oi.order_id
WHERE order_status != 'canceled' AND 
order_status != 'unavailable'
GROUP BY customer_state
ORDER BY ROUND(SUM(price) + SUM(shipping_charges), 2) DESC;

-- 8.2
SELECT customer_state, COUNT(order_id) AS total_orders
FROM customers c
JOIN orders o
	ON c.customer_id = o.customer_id
WHERE order_status != 'canceled' AND 
order_status != 'unavailable'
GROUP BY customer_state
ORDER BY COUNT(order_id) DESC;




