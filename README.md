# Credit Card Default Risk Analysis & Prediction

An end-to-end credit risk analytics and predictive modeling project analyzing 30,000 credit card client records to identify key default drivers and estimate the probability of default (PD).

## Tech Stack
* **Database & ETL:** PostgreSQL (pgAdmin 4)
* **Statistical Modeling & EDA:** R, Python (`pandas`, `numpy`, `scikit-learn`, `xgboost`)
* **Visualization & Reporting:** Power BI, Python (`matplotlib` / `seaborn`)

---

## Project Workflow

### 1. Data Cleaning & Validation (PostgreSQL)
* Audited 30,000 client records across 23 explanatory variables (demographics, credit limits, 6-month billing, payment, and repayment history).
* Handled undocumented categorical anomalies in `education` and `timeliness` (repayment status) and validated negative balance/credit limit rules.
* Standardized the target variable (`default`) into binary format (`1` = Default, `0` = Non-Default).

### 2. Feature Engineering
Engineered behavioral risk indicators to capture repayment capacity and delinquency momentum:
* `credit_utilization`: Ratio of bill statement amount to credit limit.
* `max_delinquency`: Maximum repayment delay observed across the 6-month window.
* `payment_to_bill_ratio`: Proportion of monthly bill statements paid off.
* `delinquency_trend`: Directional trajectory of payment delays over time.

### 3. Predictive Modeling & Evaluation
Evaluated three classification models on an out-of-sample test split, focusing on ranking power (ROC-AUC, KS) and probability calibration (PR-AUC, Brier Score):

| Model | ROC-AUC | PR-AUC | KS Statistic | Brier Score |
| :--- | :---: | :---: | :---: | :---: |
| **XGBoost** | **0.7682** | **0.5143** | **0.4232** | **0.1404** |
| **Random Forest** | 0.7661 | 0.5070 | 0.4106 | 0.1416 |
| **Logistic Regression** | 0.7225 | 0.4662 | 0.3920 | 0.1486 |

* **Key Takeaway:** XGBoost achieved the strongest overall performance across all four metrics, showing superior separation between defaulters and non-defaulters (KS = 0.4232) and better-calibrated default probabilities (lowest Brier Score = 0.1404).

---

## Repository Structure
```text
├── sql/              # PostgreSQL data cleaning & feature engineering scripts
├── notebooks/        # Python & R exploratory analysis and modeling notebooks
├── visualisations/   # Charts and Power BI dashboard files
└── README.md
