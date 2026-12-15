# Power BI Dashboard Guide

Import the cleaned CSVs from the submission bundle and create these six report pages:

1. Executive Overview: total orders, delivered orders, revenue, AOV, cancellation rate, monthly trends, city slicer.
2. Customer Analytics: membership mix, preferred cuisine, repeat customers, registration trends.
3. Restaurant Analytics: revenue/orders by restaurant, cuisine mix, ratings, cancellation watchlist.
4. Delivery Operations: average delivery minutes by city/hour/traffic/weather, partner performance.
5. Sales & Promotions: monthly revenue, city/cuisine revenue, coupon usage, discounts, payment mix.
6. Machine Learning: actual-vs-predicted delivery, model metrics, churn confusion matrix and class distribution. Clearly flag both models as not production-ready.

Starter DAX:
```DAX
Total Orders = DISTINCTCOUNT(orders[OrderID])
Delivered Orders = CALCULATE([Total Orders], orders[OrderStatus] = "Delivered")
Cancelled Orders = CALCULATE([Total Orders], orders[OrderStatus] = "Cancelled")
Total Revenue = CALCULATE(SUM(orders[FinalAmount]), orders[OrderStatus] = "Delivered")
Average Order Value = DIVIDE([Total Revenue], [Delivered Orders])
Average Delivery Minutes = AVERAGE(orders[DeliveryTimeMinutes])
Cancellation Rate = DIVIDE([Cancelled Orders], [Total Orders])
```

Create the relationships using IDs: customers-to-orders, restaurants-to-orders/menu, delivery partners-to-orders, orders-to-order_items/payments/feedback, menu-to-order_items, promotions-to-orders. Use cities as a shared dimension where appropriate.

A .pbix must be saved from Power BI Desktop. This guide is not a PBIX file.
