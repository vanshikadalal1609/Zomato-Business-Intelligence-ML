"""Run the complete Zomato BI project from repository root."""
from src.project_pipeline import run

if __name__ == "__main__":
    delivery, churn = run(".")
    print("\nDelivery model comparison\n", delivery.to_string(index=False))
    print("\nChurn model comparison\n", churn.to_string(index=False))
