-- Adapt field names to the dataset before running.

-- Daily order volume
SELECT DATE(order_timestamp) AS order_date, COUNT(*) AS total_orders
FROM orders GROUP BY DATE(order_timestamp) ORDER BY order_date;

-- Delivery duration summary
SELECT ROUND(AVG(delivery_time_min),2) AS avg_delivery_minutes,
       MIN(delivery_time_min) AS min_delivery_minutes,
       MAX(delivery_time_min) AS max_delivery_minutes
FROM orders WHERE delivery_time_min > 0;

-- Delivery duration by traffic
SELECT traffic_level, COUNT(*) AS order_count,
       ROUND(AVG(delivery_time_min),2) AS avg_delivery_minutes
FROM orders WHERE delivery_time_min > 0
GROUP BY traffic_level ORDER BY avg_delivery_minutes DESC;

-- Top restaurants by order volume
SELECT restaurant_id, COUNT(*) AS total_orders
FROM orders GROUP BY restaurant_id ORDER BY total_orders DESC LIMIT 10;

-- Order status mix
SELECT order_status, COUNT(*) AS order_count
FROM orders GROUP BY order_status ORDER BY order_count DESC;

-- Revenue by date (only if order_value is reliable)
SELECT DATE(order_timestamp) AS order_date, ROUND(SUM(order_value),2) AS revenue
FROM orders GROUP BY DATE(order_timestamp) ORDER BY order_date;

-- Churn rate from a prepared customer_features table (1 = churned)
SELECT ROUND(100.0 * SUM(CASE WHEN churn=1 THEN 1 ELSE 0 END) / COUNT(*),2) AS churn_rate_percent
FROM customer_features;
