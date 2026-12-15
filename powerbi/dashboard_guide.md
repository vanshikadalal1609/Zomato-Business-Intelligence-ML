# Power BI Dashboard Guide

The project provides cleaned CSV outputs, DAX measures and a six-page implementation blueprint. Create and save the final .pbix in Power BI Desktop.

## Data model
Import the 12 cleaned tables plus order-level features, churn features and model holdout exports. Use single-direction relationships from dimensions to facts:
- cities → customers, restaurants, delivery_partners, weather, traffic
- customers → orders
- restaurants → menu and orders
- delivery_partners → orders
- promotions → orders
- orders → order_items, payments, customer_feedback
- menu → order_items

Create a dedicated Date dimension for date slicers. Avoid ambiguous bidirectional relationships and avoid joining all fact tables into one flat table.

## Six required pages
1. **Executive Dashboard** — Total revenue, orders, average delivery time, average rating, active customers and late-delivery rate; city/date slicers; revenue by city and order status.
2. **Customer Analytics** — repeat customer rate, customer growth, membership mix, customer segments and CLV distribution.
3. **Restaurant Analytics** — top/bottom restaurants by revenue, rating and cancellation rate; cuisine-level revenue and rating.
4. **Delivery Analytics** — partner leaderboard, delivery-time trends, traffic/weather impact and vehicle comparison.
5. **Sales Dashboard** — daily/monthly revenue, coupon usage and discount impact, payment method mix and payment success.
6. **ML Dashboard** — predicted vs actual delivery time, residuals, feature importance, churn probability, confusion matrix, ROC curve and churn drivers.

Use DAX_Measures.dax for KPI measures. Keep revenue definitions consistent. Use a navy/teal/light-grey theme and City/Date slicers where relevant.

**ML warning:** Delivery holdout R² is negative. Churn ROC-AUC is approximately 0.50 and the label is highly imbalanced. These models are not approved for operational use.

**Limitations:** Weather and traffic are city-day aggregates. Customer coordinates are not supplied, so distance cannot be calculated. Power BI Desktop is required to create the final .pbix and is not natively supported on macOS.