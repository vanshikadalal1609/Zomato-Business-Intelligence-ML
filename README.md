# Zomato Business Intelligence & Machine Learning

**Data Science internship capstone | Python • Pandas • NumPy • PostgreSQL • scikit-learn • Power BI**

This repository contains the code and documentation for an end-to-end analytics project based on the 12-table internship training dataset supplied for the Zomato business case.

> **Data transparency:** The supplied files are training/simulation records and have not been independently verified as live Zomato production data. Dataset files and trained model binaries are not committed publicly because the source customer table contains contact-like fields. The complete private submission ZIP contains the working data package.

## Scope
- Clean and validate 12 relational tables.
- Create an order-level analytics table and customer 60-day inactivity snapshot.
- Answer 25 business questions with PostgreSQL.
- Produce 30 EDA visualizations (15 Matplotlib + 15 Seaborn).
- Compare four delivery-time regressors and four churn classifiers.
- Provide a six-page Power BI dashboard blueprint and DAX measures.

## Run locally
Python 3.10+ is recommended. Place permitted source CSVs in `data/raw/` and run `python run_pipeline.py` after installing `requirements.txt`.

## Current model results
Delivery Gradient Boosting holdout: MAE 11.44 minutes, RMSE 15.32 minutes, R² -0.015. The PRD target R² ≥ 0.75 is not met.

Churn Gradient Boosting: F1 0.931, ROC-AUC 0.497; majority-class baseline F1 0.931, ROC-AUC 0.500. F1 is inflated by class imbalance and the model has no useful ranking power. Neither model is production-ready.

## Power BI
The six-page blueprint covers Executive, Customer, Restaurant, Delivery, Sales and ML dashboards. DAX measures are provided. The final `.pbix` must be created in Power BI Desktop and is not generated here. Power BI Desktop is not natively available on macOS.

## Limitations
Customer coordinates are not supplied, so distance cannot be calculated. Weather and traffic are joined at city-day level. The data is a training dataset, not verified live Zomato production data.

See `documentation/PROJECT_STATUS.md` and `powerbi/dashboard_guide.md` for details.