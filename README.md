# Zomato Business Intelligence & Machine Learning Capstone

An end-to-end internship project covering all seven phases: data collection, cleaning, EDA, SQL, machine learning, Power BI dashboard design, and business recommendations.

## Data integrity
This project uses the 12 Zomato-related training CSVs supplied for the assignment. They are **not verified official Zomato production records**. The findings should be described as training-dataset analysis, not as official Zomato operational results.

## Work completed
- Audited all 12 source tables: cities, customers, restaurants, menu, delivery partners, promotions, orders, order items, payments, customer feedback, weather, and traffic.
- Cleaned mixed date formats, standardized text, removed duplicate primary-key rows, flagged invalid numeric/rating values, and produced cleaned CSVs and a data-quality log.
- Performed EDA for order trends, order status, city revenue, and delivery-time distribution.
- Included PostgreSQL schema and business query bank, plus dashboard-oriented SQL examples.
- Compared four regression algorithms for delivery time and three classification algorithms for a 60-day inactivity/churn label.
- Saved model artifacts, holdout predictions, evaluation tables, and plots.
- Prepared a six-page Power BI build guide with data relationships and starter DAX measures.
- Wrote business insights, recommendations, and limitations.

## Actual holdout results
| Workstream | Selected model | Results |
|---|---|---|
| Delivery time | Gradient Boosting | MAE 8.03 min; RMSE 10.05 min; R² -0.012 |
| 60-day inactivity | Random Forest | F1 0.931; ROC-AUC 0.491 |

**Interpretation:** delivery-time prediction is currently weak (negative R²). Churn F1 is inflated by a highly imbalanced label (87.2% positive); ROC-AUC near 0.5 indicates near-random ranking. Neither model is production-ready. These limitations are explicitly documented rather than hidden.

## Submission package
Download the complete project ZIP from the ChatGPT conversation attachment. It contains raw and cleaned CSVs, notebook, SQL, models, charts, metrics, reports, and Power BI guide.

## Run in Google Colab
Open `notebooks/Zomato_Project_Google_Colab.ipynb` from the ZIP in Google Colab. Follow the setup instructions and set the extracted project directory. Dependencies are listed in `requirements.txt`.

## Power BI
See `powerbi/POWER_BI_DASHBOARD_GUIDE.md` for the six-page dashboard plan and DAX. A Power BI Desktop `.pbix` must be created in Power BI Desktop; this repository does not claim to contain one.

## Repository structure
- `data/` raw and cleaned training datasets
- `notebooks/` Colab notebook
- `sql/` database schema and business queries
- `models/` saved sklearn model pipelines
- `outputs/` evaluation results, predictions, charts, and reports
- `powerbi/` dashboard specification and DAX
- `docs/` cleaning and methodology notes
