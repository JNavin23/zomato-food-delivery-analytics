# End-to-End Zomato Food Delivery Analytics Project (Pandas → NumPy → MySQL → Power BI)

-- DATABASE CREATED
CREATE DATABASE zomato_analytics;
USE zomato_analytics;

-- FIX DATE
ALTER TABLE orders
MODIFY order_date DATE;

# Exploratory Data Analysis
-- Total Revenue
SELECT 
ROUND(SUM(order_amount),2) AS total_revenue
FROM orders;

-- Total Orders
SELECT 
COUNT(order_id) AS total_orders
FROM orders;

-- Unique Customers
SELECT
COUNT(DISTINCT customer_id) AS unique_customers
FROM orders;

-- Revenue by City
SELECT
city,
ROUND(SUM(order_amount), 2) AS revenue
FROM orders
GROUP BY city
ORDER BY revenue DESC;

-- Orders by City
SELECT
city,
COUNT(*) AS total_orders
FROM orders
GROUP BY city
ORDER BY total_orders DESC;

-- Revenue by Cuisine
SELECT 
cuisine,
ROUND(SUM(order_amount), 2) AS revenue
FROM orders
GROUP BY cuisine
ORDER BY revenue DESC;

-- Revenue by Payment Method
SELECT
payment_method,
ROUND(SUM(order_amount),2) revenue
FROM orders
GROUP BY payment_method
ORDER BY revenue DESC;

-- Average Order Value
SELECT
ROUND(AVG(order_amount),2) AS avg_order_value
FROM orders;

-- Top 10 Customers
SELECT
customer_id,
ROUND(SUM(order_amount),2) total_spent
FROM orders
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

-- Monthly Revenue Trend
SELECT
order_year,
order_month,
ROUND(SUM(order_amount),2) revenue
FROM orders
GROUP BY order_year, order_month
ORDER BY order_year, revenue DESC;

-- Top 3 Customers Per City
WITH customer_revenue AS (
SELECT
city,
customer_id,
ROUND(SUM(order_amount),2) AS revenue,
DENSE_RANK() OVER (PARTITION BY city ORDER BY SUM(order_amount) DESC) AS rn
FROM orders
GROUP BY city, customer_id
)

SELECT *
FROM customer_revenue
WHERE rn <= 3;

-- Highest Revenue Restaurant Per City
WITH cte AS (
SELECT
city,
restaurant_id,
SUM(order_amount) AS revenue,
ROW_NUMBER() OVER (PARTITION BY city ORDER BY SUM(order_amount) DESC) rn
FROM orders
GROUP BY city, restaurant_id
)

SELECT *
FROM cte
WHERE rn = 1;

-- Revenue Share by Cuisine
SELECT
cuisine,
ROUND(SUM(order_amount),2) AS revenue,
ROUND(SUM(order_amount) / 
SUM(SUM(order_amount)) OVER() * 100, 2) AS contribution 
FROM orders
GROUP BY cuisine;

-- Second Highest Revenue Customer
WITH cte AS (
SELECT 
customer_id,
SUM(order_amount) AS revenue,
DENSE_RANK() OVER(ORDER BY SUM(order_amount) DESC) AS rn
FROM orders
GROUP BY customer_id
)

SELECT *
FROM cte
WHERE rn = 2;