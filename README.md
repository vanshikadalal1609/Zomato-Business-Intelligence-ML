# Zomato Business Intelligence & Predictive Analytics

**End-to-end Data Science portfolio project | Python • SQL • Machine Learning • Power BI**

This repository is a starter framework to analyze food-delivery operations and build two predictive workflows: delivery-time estimation (regression) and customer churn risk (classification).

> **Data transparency:** No proprietary Zomato data is included. Add a permitted public or mentor-provided dataset, cite its source and license, and report results only after running the analysis. Do not invent model scores or business findings.

## Objectives
- Clean and validate order, customer, restaurant and delivery data.
- Explore operational trends and customer behaviour.
- Answer business questions with SQL.
- Train and evaluate a delivery-duration regression model.
- Train a churn classifier when a valid customer-level churn label exists.
- Present KPIs and insights in Power BI.

## Tech stack
Python, Google Colab, Pandas, NumPy, Matplotlib, Seaborn, SQL/SQLite, Scikit-learn and Power BI.

## Repository structure
```
.
├── notebooks/Zomato_BI_ML_Project.ipynb
├── sql/business_analysis.sql
├── powerbi/dashboard_guide.md
├── data/README.md
├── requirements.txt
├── .gitignore
├── LICENSE
└── README.md
```

## Getting started
1. Open the notebook in Google Colab.
2. Upload your orders CSV when prompted.
3. Update filenames and column mappings to match the dataset.
4. Run cells from top to bottom.
5. Prepare a customer-level `customer_features.csv` with a documented churn target before running churn classification.
6. Export the clean data and connect it to Power BI.

## Data requirements
Orders should ideally include an order timestamp, actual delivery duration, customer and restaurant IDs, distance, traffic, weather, preparation duration, order value and order status. Customer-level history should include a customer ID, activity features and a `churn` label (0/1) created using a documented observation date and future inactivity window. Predictors must use only information available before the prediction date.

## Evaluation
- Delivery regression: MAE, RMSE and R².
- Churn classification: precision, recall, F1-score, confusion matrix and ROC-AUC where appropriate.
- Compare against a simple baseline and discuss class imbalance, temporal leakage and limitations.

## Responsible data use
Do not commit personal, restricted or confidential data. Follow dataset terms and licenses. Prefer aggregated or anonymized information in dashboards.

## Project status
This repository currently contains a reproducible starter workflow. Dataset-backed results, final insights and Power BI screenshots must be added after analysis.

## Author
**Vanshika Dalal**  
GitHub: https://github.com/vanshikadalal1609


## Synthetic demonstration package

A separate reproducible demo package includes generated order/customer CSVs, a Colab notebook, trained model artifacts, holdout predictions and diagnostic plots. **These are synthetic demonstration data, not actual Zomato records.** Use them to verify the workflow only; replace them with approved/licensed data before presenting business conclusions.

See [dataset provenance](data/DATA_NOTICE.md) and [demonstration model results](docs/DEMO_MODEL_RESULTS.md).
