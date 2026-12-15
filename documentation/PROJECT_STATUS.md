# Project status and honest validation

- 12 input tables reviewed; cleaned exports and audit generated in the private submission ZIP.
- SQL query bank: 25 PostgreSQL queries covering joins, CASE, subqueries, CTEs, window functions, views and indexes.
- EDA: 15 Matplotlib + 15 Seaborn charts.
- Delivery models: Linear Regression, Decision Tree, Random Forest and Gradient Boosting compared. Gradient Boosting holdout MAE 11.44 min, RMSE 15.32 min, R² -0.015. PRD R² target ≥0.75 is not met.
- Churn models: Logistic Regression, Decision Tree, Random Forest and Gradient Boosting compared. Snapshot 2024-11-01; no order in next 60 days is positive label. Positive rate 87.2%. Gradient Boosting F1 0.931, ROC-AUC 0.497; majority baseline F1 0.931, ROC-AUC 0.500. Not useful for targeting.
- Power BI: six-page guide and DAX measures prepared; final .pbix must be created in Power BI Desktop.
- Limitations: no customer coordinates; weather/traffic joined at city-day level; dataset is training data, not verified live Zomato data.

Do not present the model metrics as successful production outcomes. Improve source signals and validate on a future-time holdout before deployment.