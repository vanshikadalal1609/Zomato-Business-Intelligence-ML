# Source modules

The complete modular implementation is included in the private ZIP under src/. The main modules are:
- ingest.py — guarded CSV loading
- clean.py — duplicate handling, mixed-date parsing, range validation, missing-value handling and FK checks
- features.py — order-level analytical table and point-in-time 60-day inactivity labels
- model_delivery.py — four regression candidates, CV and feature importance
- model_churn.py — four classification candidates and imbalance-aware evaluation

Run the complete project from the extracted ZIP with python run_pipeline.py. The public repository intentionally excludes customer-level CSV data and model binaries.