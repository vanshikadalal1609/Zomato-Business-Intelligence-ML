# Model Results and Limitations

## Delivery-time regression
Four models were compared on a random 80/20 holdout split of delivered orders with usable delivery-time labels. Gradient Boosting was selected by RMSE.

- MAE: 8.03 minutes
- RMSE: 10.05 minutes
- R-squared: -0.012

The negative R-squared means the model did not outperform a mean-target baseline on this test split. Do not use it for live ETA decisions.

## Customer 60-day inactivity classification
The label is operationally defined as no orders in the 60 days after 2024-11-01, for customers with historical orders on/before the cutoff. The positive rate is 87.2%.

Random Forest results:
- Accuracy: 0.872
- Precision: 0.872
- Recall: 1.000
- F1: 0.931
- ROC-AUC: 0.491

The high F1 is driven by the majority class; ROC-AUC is close to random ranking. This is not evidence of useful churn discrimination. Revisit cohort definition, time-based validation, feature timing, class balance, and PR-AUC/lift before any business use.

## Data integrity
The uploaded training CSVs are not verified official Zomato production data. Treat all metrics and insights as training-project results only.
