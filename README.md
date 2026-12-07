# TELECOM CHURN ANALYSIS

Analysing churn among 6,418 telecom customers using SQL and Power BI, and predicting churn risk for new customers using a Random Forest model.

## Key findings

- 1,732 of 6,418 customers churned, resulting in a churn rate of **28.8%**.
- Month-to-month contracts have the highest churn rate at **52.4%**, compared to 11.2% for one-year and 2.8% for two-year contracts.
- Fiber optic customers churn at **42.5%**, compared to 27.6% for cable, 20.8% for DSL and 8.9% for customers with no internet.
- Mailed-check payers have the highest churn rate at **42.9%**, compared to 36.0% for bank withdrawal and 16.2% for credit card.
- Customers aged 50+ represent **44% of the customer base** and have a churn rate of 32.8%.
- Tenure and gender show relatively little variation in churn rates: 27.8%–29.4% across tenure groups, and 29.4% for women versus 27.9% for men.
- Competitors are the leading reason for customer churn, accounting for **761 of 1,732 churned customers**.
- Jammu & Kashmir has the highest state-level churn rate at **58.5%** (320 customers). States with fewer than 100 customers are excluded from the ranking.

## Data cleaning

- Created staging and production tables, performed null checks, and replaced blank values with explicit categories (`None`, `No`, `Others`).
- Created SQL views for churned customers, retained customers and new joiners.
- Grouped age and tenure into non-overlapping categories using mapping tables and custom sort columns.
- Excluded 411 new joiners from the churn rate denominator and model training because their churn outcomes are not yet available.
- Removed churn category and churn reason from model features to prevent target leakage.
- Excluded five cumulative billing columns (total revenue, total charges, total long-distance charges, total refunds and total extra data charges) because of significant differences between new joiners and existing customers, which caused the initial model to flag 93% of new joiners.
- Applied label encoding to categorical columns and reused the same encoders for new joiner predictions.

## Models

Random Forest (100 trees), trained on 6,007 customers with known churn outcomes using an 80/20 stratified train-test split. Two versions were evaluated: a baseline model using all features and a final model excluding cumulative billing columns.

| Model | ROC-AUC | Precision | Recall | Accuracy |
|---|---:|---:|---:|---:|
| Baseline (all features) | 0.891 | 0.80 | 0.61 | 0.84 |
| **Final (selected features)** | **0.863** | **0.71** | **0.59** | **0.81** |

The final model reduced new joiners flagged as high-risk from 93% to 35% (142 of 411 customers).

Churn represents approximately 29% of customers, making accuracy alone misleading. A model predicting every customer as retained would achieve approximately 71% accuracy. Recall and ROC-AUC are therefore important evaluation metrics.

Decision threshold: **0.5** (default).

Final results on the 20% hold-out set (1,202 customers: 855 stayed, 347 churned):

| Metric | Count |
|---|---:|
| Churners caught (TP) | 205 |
| Churners missed (FN) | 142 |
| False alarms (FP) | 83 |
| Correct stayers (TN) | 772 |

Churner recall: **0.59** | Churner precision: **0.71**.

Most influential features: contract type (0.176), monthly charge (0.112), age (0.104), tenure (0.082) and state (0.075).

The model identified 142 of the 411 new joiners as potentially high-risk. All 142 flagged customers have month-to-month contracts. These are predicted risk scores, not confirmed churn cases.

## Dashboard

Interactive two-page Power BI report:

- **Churn Dashboard:** KPI cards for total customers, new joiners, churned customers and churn rate. Includes slicers for monthly charge range and marital status, along with visualizations covering gender, age group, tenure, contract type, internet type, payment method, state, churn reasons and subscribed services.
- **Churn Risk – New Joiners:** Displays model-generated churn probabilities for 411 new joiners, with a ranked table of flagged customers, customer profile charts and an explanation of the prediction threshold.

## Recommendations

- Encourage month-to-month customers to switch to longer-term contracts through targeted incentives.
- Investigate the high churn rate among fiber optic customers by reviewing pricing and service quality.
- Promote automatic payment methods and investigate the higher churn among mailed-check customers.
- Develop targeted retention strategies for customers aged 50+.
- Analyse competitor offers and customer feedback, as competitors are the leading reason for churn.
- Prioritise outreach to high-risk new joiners using model-generated scores and evaluate retention efforts through A/B testing.

*Recommendations are proposed actions based on observed patterns, not measured outcomes.*

## Limitations

- Identified patterns represent associations and do not establish causation.
- New joiners have no confirmed churn outcomes, so their predicted risk cannot yet be validated.
- The Random Forest model uses default settings and a single 80/20 train-test split.
- Recall of 0.59 means approximately 4 out of 10 actual churners are missed at the selected threshold.
- Removing cumulative billing features slightly reduced ROC-AUC, representing a trade-off between model performance and more realistic new joiner predictions.
- Random Forest feature importance does not indicate the direction of a feature's relationship with churn and can favour continuous variables.
- Churn rates for smaller groups, including customers under 20 and states with small customer counts, may be unreliable.

## Files

## Files

- `sql/01_etl_and_views.sql`: SQL queries for staging table exploration, data quality checks, production table creation and customer views.
- `sql/02_validation_queries.sql`: SQL queries for validating dashboard metrics, churn calculations and key findings.
- `churn_model_pipeline.py`: Data preparation, Random Forest model training, evaluation and new joiner risk scoring.
- `powerbi/`: Power BI dashboard template and PDF export.
- `screenshots/`: Dashboard visuals and SQL validation screenshots.
