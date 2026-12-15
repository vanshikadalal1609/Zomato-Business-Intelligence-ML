# Power BI Dashboard Guide

Import the cleaned CSV exported from Colab. Add prediction exports only after training and evaluating the relevant model.

## Page 1 — Business Overview
- KPI cards: total orders, revenue (if available), average order value and cancellation rate (if available).
- Orders over time.
- Orders by restaurant or location.
- Date, area, restaurant and order-status slicers.

## Page 2 — Delivery Operations
- Average and median delivery duration.
- Delivery duration by traffic, weather and distance.
- Actual vs predicted duration.
- Prediction error distribution and MAE.

## Page 3 — Customer Analytics
- Unique customers and repeat-customer rate.
- Order-frequency distribution.
- Churn rate and risk segments only when a valid churn definition and model exist.
- Use anonymized customer IDs; never display personal information.

## Example DAX measures
```DAX
Total Orders = COUNTROWS(Orders)
Average Delivery Minutes = AVERAGE(Orders[delivery_time_min])
Total Revenue = SUM(Orders[order_value])
Unique Customers = DISTINCTCOUNT(Orders[customer_id])
Cancelled Orders = CALCULATE(COUNTROWS(Orders), Orders[order_status] = "Cancelled")
Cancellation Rate = DIVIDE([Cancelled Orders], [Total Orders])
```

Rename table and column references to match imported data. Hide any measure whose source field is unavailable or unreliable.

## Quality checklist
- Clear titles, units, reporting period and source.
- Useful filters and tooltips.
- Predictions clearly labelled as predictions.
- One business implication explained per page.
