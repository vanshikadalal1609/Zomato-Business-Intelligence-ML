# Demonstration Model Results

**Status: synthetic demonstration only.**

The attached completed demo package contains generated datasets and fitted scikit-learn pipelines. The values below are reproducible demonstration metrics, not measured Zomato business performance.

## Dataset sizes
- Delivery orders: 6,000 simulated rows.
- Customer profiles: 1,000 simulated rows.
- Delivery model split: 4,800 train / 1,200 test.
- Churn model split: 800 train / 200 test.
- Simulated churn prevalence: 8.9%.

## Delivery-time regression
Random Forest Regressor, held-out test set:
- MAE: 3.118 minutes
- RMSE: 3.918 minutes
- R²: 0.8742

## Customer churn classification
Random Forest Classifier, held-out test set, default probability threshold 0.50:
- Accuracy: 0.9150
- Precision: 0.5556
- Recall: 0.2778
- F1: 0.3704
- ROC-AUC: 0.7952

A lower decision threshold increases recall at the cost of more false positives. Threshold selection should be based on the relative business costs of missed churners and unnecessary retention outreach. The notebook also demonstrates threshold tuning.

## Interpretation and limitations
The delivery target and churn labels were generated using simulated relationships. The models therefore learn patterns from those generated rules. These metrics validate that the end-to-end training and evaluation code executes; they do not establish expected performance on real Zomato data.

For a valid internship/business result:
1. Replace generated CSVs with approved or licensed real data.
2. Document the source, coverage and data dictionary.
3. Define churn with an observation date and future inactivity window.
4. Use chronological validation where appropriate.
5. Refit, compare baselines and report fresh test metrics.
