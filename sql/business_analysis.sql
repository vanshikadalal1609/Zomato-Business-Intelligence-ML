-- PostgreSQL 14+ | 25 curated BI questions aligned to schema.sql
-- 01 Top restaurants by revenue
SELECT r.RestaurantID,r.RestaurantName,r.City,SUM(o.FinalAmount) revenue,COUNT(*) orders
FROM orders o JOIN restaurants r USING(RestaurantID)
WHERE o.OrderStatus IN ('Delivered','Delivered Late')
GROUP BY 1,2,3 ORDER BY revenue DESC LIMIT 10;

-- 02 Average delivery time by city
SELECT r.City,ROUND(AVG(o.DeliveryTimeMinutes),2) avg_minutes,COUNT(*) n
FROM orders o JOIN restaurants r USING(RestaurantID)
WHERE o.DeliveryTimeMinutes IS NOT NULL GROUP BY r.City ORDER BY avg_minutes DESC;

-- 03 Cancellation rate by cuisine
SELECT r.Cuisine,COUNT(*) total_orders,
SUM(CASE WHEN o.OrderStatus='Cancelled' THEN 1 ELSE 0 END) cancelled,
ROUND(100.0*SUM(CASE WHEN o.OrderStatus='Cancelled' THEN 1 ELSE 0 END)/COUNT(*),2) cancellation_pct
FROM orders o JOIN restaurants r USING(RestaurantID) GROUP BY r.Cuisine ORDER BY cancellation_pct DESC;

-- 04 Top decile delivery partners
SELECT * FROM (SELECT DeliveryPartnerID,Name,City,Rating,CompletedDeliveries,
NTILE(10) OVER(ORDER BY CompletedDeliveries DESC,Rating DESC) decile FROM delivery_partners) x
WHERE decile=1 ORDER BY CompletedDeliveries DESC;

-- 05 Customer recency
SELECT c.CustomerID,c.Name,MAX(o.OrderDate) last_order,CURRENT_DATE-MAX(o.OrderDate) days_since_last_order
FROM customers c LEFT JOIN orders o USING(CustomerID) GROUP BY c.CustomerID,c.Name
ORDER BY days_since_last_order DESC NULLS FIRST;

-- 06 Coupon usage
SELECT p.CouponCode,p.CampaignName,COUNT(o.OrderID) coupon_orders,SUM(o.Discount) total_discount,
SUM(o.FinalAmount) net_revenue FROM promotions p LEFT JOIN orders o USING(CouponCode)
GROUP BY p.CouponCode,p.CampaignName ORDER BY total_discount DESC NULLS LAST;

-- 07 INNER JOIN orders with customer and restaurant
SELECT o.OrderID,c.Name,r.RestaurantName,o.FinalAmount,o.OrderStatus
FROM orders o JOIN customers c USING(CustomerID) JOIN restaurants r USING(RestaurantID) LIMIT 100;

-- 08 LEFT JOIN every restaurant, including zero-order restaurants
SELECT r.RestaurantID,r.RestaurantName,COUNT(o.OrderID) order_count
FROM restaurants r LEFT JOIN orders o USING(RestaurantID)
GROUP BY r.RestaurantID,r.RestaurantName ORDER BY order_count;

-- 09 RIGHT JOIN all payments to order context
SELECT p.PaymentID,p.OrderID,p.PaymentStatus,o.FinalAmount,o.OrderStatus
FROM orders o RIGHT JOIN payments p USING(OrderID) ORDER BY p.PaymentID;

-- 10 SELF JOIN partners in same city with time difference
SELECT a.DeliveryPartnerID partner_a,b.DeliveryPartnerID partner_b,a.City,
a.AverageDeliveryTime time_a,b.AverageDeliveryTime time_b
FROM delivery_partners a JOIN delivery_partners b
ON a.City=b.City AND a.DeliveryPartnerID<b.DeliveryPartnerID
WHERE ABS(a.AverageDeliveryTime-b.AverageDeliveryTime)>20;

-- 11 UNION low-rated restaurants and partners
SELECT RestaurantID::text entity_id,RestaurantName entity_name,'Restaurant' entity_type,Rating
FROM restaurants WHERE Rating<3
UNION ALL
SELECT DeliveryPartnerID::text,Name,'Delivery Partner',Rating FROM delivery_partners WHERE Rating<3
ORDER BY Rating;

-- 12 CASE delivery tiers
SELECT OrderID,DeliveryTimeMinutes,
CASE WHEN DeliveryTimeMinutes IS NULL THEN 'Unknown' WHEN DeliveryTimeMinutes<=20 THEN 'Fast'
WHEN DeliveryTimeMinutes<=40 THEN 'On Time' WHEN DeliveryTimeMinutes<=60 THEN 'Delayed'
ELSE 'Severely Delayed' END delivery_tier FROM orders;

-- 13 CASE customer value segments
SELECT c.CustomerID,c.Name,SUM(o.FinalAmount) lifetime_spend,
CASE WHEN SUM(o.FinalAmount)>=20000 THEN 'Platinum' WHEN SUM(o.FinalAmount)>=10000 THEN 'Gold'
WHEN SUM(o.FinalAmount)>=3000 THEN 'Silver' ELSE 'Bronze' END value_segment
FROM customers c JOIN orders o USING(CustomerID) GROUP BY c.CustomerID,c.Name;

-- 14 Scalar subquery: above-average restaurant cost
SELECT RestaurantID,RestaurantName,AverageCost FROM restaurants
WHERE AverageCost>(SELECT AVG(AverageCost) FROM restaurants);

-- 15 Correlated subquery: latest order cancelled
SELECT c.CustomerID,c.Name FROM customers c
WHERE (SELECT o.OrderStatus FROM orders o WHERE o.CustomerID=c.CustomerID
ORDER BY o.OrderDate DESC,o.OrderTime DESC LIMIT 1)='Cancelled';

-- 16 CTE + LAG monthly revenue by city
WITH monthly AS (SELECT r.City,DATE_TRUNC('month',o.OrderDate) month,SUM(o.FinalAmount) revenue
FROM orders o JOIN restaurants r USING(RestaurantID)
WHERE o.OrderStatus IN ('Delivered','Delivered Late')
GROUP BY r.City,DATE_TRUNC('month',o.OrderDate))
SELECT City,month,revenue,LAG(revenue) OVER(PARTITION BY City ORDER BY month) previous_month
FROM monthly ORDER BY City,month;

-- 17 CTE one-time vs repeat customers
WITH counts AS (SELECT CustomerID,COUNT(*) n FROM orders GROUP BY CustomerID)
SELECT CASE WHEN n=1 THEN 'One-time' ELSE 'Repeat' END segment,COUNT(*) customers
FROM counts GROUP BY 1;

-- 18 RANK restaurants within city
WITH rev AS (SELECT r.RestaurantID,r.RestaurantName,r.City,SUM(o.FinalAmount) revenue
FROM restaurants r JOIN orders o USING(RestaurantID)
WHERE o.OrderStatus IN ('Delivered','Delivered Late') GROUP BY 1,2,3)
SELECT *,RANK() OVER(PARTITION BY City ORDER BY revenue DESC) city_rank FROM rev;

-- 19 Top 3 restaurants per city
WITH ranked AS (SELECT r.RestaurantID,r.RestaurantName,r.City,SUM(o.FinalAmount) revenue,
ROW_NUMBER() OVER(PARTITION BY r.City ORDER BY SUM(o.FinalAmount) DESC) rn
FROM restaurants r JOIN orders o USING(RestaurantID)
WHERE o.OrderStatus IN ('Delivered','Delivered Late') GROUP BY 1,2,3)
SELECT * FROM ranked WHERE rn<=3 ORDER BY City,rn;

-- 20 LAG and LEAD order values per customer
SELECT CustomerID,OrderDate,FinalAmount,
LAG(FinalAmount) OVER(PARTITION BY CustomerID ORDER BY OrderDate,OrderID) previous_value,
LEAD(FinalAmount) OVER(PARTITION BY CustomerID ORDER BY OrderDate,OrderID) next_value
FROM orders WHERE OrderStatus IN ('Delivered','Delivered Late');

-- 21 Day-of-week demand
SELECT TO_CHAR(OrderDate,'Day') day_name,EXTRACT(ISODOW FROM OrderDate) day_num,
COUNT(*) orders,SUM(FinalAmount) revenue FROM orders GROUP BY 1,2 ORDER BY day_num;

-- 22 Weather impact
SELECT w.WeatherCondition,ROUND(AVG(o.DeliveryTimeMinutes),2) avg_delivery,COUNT(*) orders
FROM orders o JOIN restaurants r USING(RestaurantID)
JOIN weather w ON w.City=r.City AND w.Date=o.OrderDate
WHERE o.DeliveryTimeMinutes IS NOT NULL GROUP BY w.WeatherCondition ORDER BY avg_delivery DESC;

-- 23 Traffic impact
SELECT t.TrafficLevel,ROUND(AVG(o.DeliveryTimeMinutes),2) avg_delivery,COUNT(*) orders
FROM orders o JOIN restaurants r USING(RestaurantID)
JOIN traffic t ON t.City=r.City AND t.Date=o.OrderDate
WHERE o.DeliveryTimeMinutes IS NOT NULL GROUP BY t.TrafficLevel ORDER BY avg_delivery DESC;

-- 24 Restaurant scorecard view
CREATE OR REPLACE VIEW vw_restaurant_scorecard AS
SELECT r.RestaurantID,r.RestaurantName,r.City,r.Cuisine,r.Rating,COUNT(o.OrderID) total_orders,
SUM(CASE WHEN o.OrderStatus='Cancelled' THEN 1 ELSE 0 END) cancelled_orders,
ROUND(AVG(o.DeliveryTimeMinutes),2) avg_delivery_minutes,
SUM(CASE WHEN o.OrderStatus IN ('Delivered','Delivered Late') THEN o.FinalAmount ELSE 0 END) delivered_revenue
FROM restaurants r LEFT JOIN orders o USING(RestaurantID)
GROUP BY r.RestaurantID,r.RestaurantName,r.City,r.Cuisine,r.Rating;

-- 25 Order analytics view
CREATE OR REPLACE VIEW vw_order_analytics AS
SELECT o.OrderID,o.OrderDate,o.OrderTime,o.CustomerID,o.RestaurantID,o.DeliveryPartnerID,
o.DeliveryTimeMinutes,o.FinalAmount,o.OrderStatus,r.City,r.Cuisine,dp.VehicleType,dp.Rating partner_rating
FROM orders o JOIN restaurants r USING(RestaurantID)
JOIN delivery_partners dp USING(DeliveryPartnerID);

CREATE INDEX IF NOT EXISTS idx_orders_customer_date ON orders(CustomerID,OrderDate);
CREATE INDEX IF NOT EXISTS idx_orders_restaurant_date ON orders(RestaurantID,OrderDate);
CREATE INDEX IF NOT EXISTS idx_weather_city_date ON weather(City,Date);
CREATE INDEX IF NOT EXISTS idx_traffic_city_date ON traffic(City,Date);
