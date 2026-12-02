# Credit Card Default Risk Analysis & Prediction

An end-to-end credit risk analytics and predictive modeling project analyzing **30,000** credit card client records (`22.12%` baseline default rate) across PostgreSQL, R, Python, and Power BI to identify default drivers, estimate Probability of Default (PD), and support portfolio risk segmentation[cite: 2, 10, 13, 15].

## Tech Stack
- **Database & ETL:** PostgreSQL (`pgAdmin 4`, cleaned master table `credit_card_clean`)[cite: 2, 15, 20]
- **Statistical Audit & Modeling:** R, Python (`pandas`, `numpy`, `scikit-learn`, `xgboost`, `shap`, `ipywidgets`)[cite: 10, 15]
- **Visualization & Reporting:** Power BI, Python (`matplotlib` / `seaborn`)[cite: 10, 15]

---

## Project Workflow

### 1. Data Audit, Cleaning & Feature Engineering (PostgreSQL & R)
- Audited `30,000` client records and validated data quality across demographic, credit limit, 6-month repayment status (`timeliness_1`–`6`), billing (`balance_1`–`6`), and payment (`payment_1`–`6`) fields[cite: 15, 18, 20].
- Standardized undocumented category codes (`education`, `marital_status`) and target labels (`is_default`: `1` = Default, `0` = Non-Default) into `credit_card_clean`[cite: 20].
- Engineered behavioral risk features (`credit_utilization`, `max_delinquency`, `payment_to_bill_ratio`, `delinquency_trend`) and unified a **12-feature modeling schema** (`3` categorical + `9` numerical/engineered features, including `timeliness_1`)[cite: 2, 15, 20].

### 2. EDA, Baseline & Feature Ablation
- Conducted 12-feature default rate analysis against the `22.12%` baseline, uncovering strong delinquency/repayment signals and a U-shaped pattern in `delinquency_trend`[cite: 2, 4, 5].
- Built a leak-free 80/20 stratified split (`24,000` train / `6,000` test), an interpretable Logistic Regression baseline, and an interactive regression/PD calculator grounded in 1–6 month history.
- Validated via feature ablation (11 vs. 12 features) that adding `timeliness_1` improves ranking and probability metrics across tree ensembles[cite: 7].

### 3. Model Benchmarking, 5-Fold Tuning, Calibration & SHAP
- Benchmarked multiple model families (**XGBoost**, **Random Forest**, **MLP**, **KNN**, **Logistic Regression**, and **Calibrated Linear SVM**) and tuned XGBoost via 5-fold stratified cross-validation (`RandomizedSearchCV`)[cite: 8].
- Audited probability calibration (reliability curves, `Brier Score`, `Log Loss`) and applied **SHAP** (`TreeExplainer`) global summary and individual waterfall explanations alongside disagreement case analysis against Logistic Regression[cite: 10, 11, 12].

| Model (12 Features, Test Set) | ROC-AUC | PR-AUC | KS Statistic | Brier Score |
| :--- | :---: | :---: | :---: | :---: |
| **Tuned XGBoost (Champion)** | **0.7779** | **0.5634** | **0.4298** | **0.1345** |
| **Random Forest** | 0.7761 | 0.5587 | 0.4245 | 0.1353 |
| **Logistic Regression** | 0.7249 | 0.4989 | 0.3878 | 0.1457 |

- **Key Takeaway:** Tuned XGBoost delivers the strongest discrimination and probability accuracy on the held-out test set, exporting `champion_model_pd_table_final.csv` (`Optimal F1 Threshold = 0.289`) with clear separation across `Low Risk` (`11.15%` actual default rate), `Medium Risk` (`31.81%`), and `High Risk` (`67.34%`) tiers for Power BI reporting[cite: 8, 13].

---

## Repository Structure
```text
├── sql/              # PostgreSQL audit, cleaning & feature engineering scripts
├── notebooks/        # Python & R exploratory analysis, modeling & SHAP notebooks
├── outputs/          # Final test-set scoring table (champion_model_pd_table_final.csv) #haven't done
├── visualisations/   # Charts and Power BI dashboard files #haven't done
└── README.md
