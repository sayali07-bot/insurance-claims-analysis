# Insurance Claims Risk and Fraud Analysis

![Dashboard](dashboard/dashboard_main.png)

## Problem Statement
Which types of auto insurance claims are most likely to be fraudulent, and how much money do they put at risk? This project analyzes 1,000 claims with SQL, Python and Power BI to find high-risk claim patterns and build a simple, explainable risk score that helps decide which claims to review first.

## Dataset
Public auto insurance claims dataset (`insurance_claims.csv`), 1,000 claims and about 40 columns, available on Kaggle and [Mendeley Data](https://data.mendeley.com/datasets/992mh7dk9y). Claims cover January to March 2015.

## Tools Used
- **Python** (Pandas, NumPy): data cleaning and feature engineering
- **MySQL**: analysis with GROUP BY, HAVING, CASE, CTEs and window functions; risk score view
- **Power BI** (DAX): interactive dashboard with KPI cards, slicers and charts

## Process
1. **Cleaning (Python):** replaced `?` placeholders with `Unknown` in `collision_type`, `property_damage` and `police_report_available`; removed the empty extra column; fixed column names; converted dates; checked duplicates and missing values; created `fraud_flag`, `policy_age_days`, `claim_band`, `age_group`, `incident_month` and a `claim_id`.
2. **Analysis (SQL):** calculated overall fraud rate and money at stake, compared fraud rates across segments (severity, incident type, hobbies, occupation, state, claim size, age), and used window functions to rank large claims per state.
3. **Risk score (SQL):** built a rule-based score from the strongest patterns and grouped claims into High Risk (score 2 or more) and Low Risk.
4. **Dashboard (Power BI):** KPI cards, fraud rate by risk level, severity, hobby and incident type, with slicers for state, age group and claim size.

## Key Insights
1. **24.7% of claims (247 of 1,000) are marked as fraud**, involving about 14.9M of the 52.8M claimed.
2. **Major Damage claims are fraud 60.5% of the time**, against 6.7% to 12.9% for every other severity level.
3. **Claimants with chess (82.6%) or cross-fit (74.3%) hobbies** show the highest fraud rates, but the groups are small (46 and 35 claims).
4. **The High Risk level flags 337 claims with a 65.0% fraud rate** and contains 88.7% of all fraud. The remaining 663 claims have only 4.2%.

## Recommendations
- Send High Risk claims, especially Major Damage claims, for manual review first.
- Use the risk score to prioritize investigator time instead of reviewing claims in order of arrival.
- Track the score on new claims before relying on it (see limitations).

## Limitations
- **Small public sample.** The data has 1,000 claims from three months, so results may not hold for a real insurer. The hobby pattern is probably a quirk of this dataset and not a real-world rule.
- **The score was built and tested on the same data,** so its real-world performance would likely be lower than shown here. To check this, I tested it on claims 701 to 1,000 only (Section 7 of `sql/analysis_queries.sql`): High Risk fraud rate **X%**, Low Risk fraud rate **Y%**. *(Replace X and Y with your own results.)*
- **This is pattern analysis, not fraud detection.** The `fraud_reported` labels are given in the dataset, and the score only highlights claims that resemble past flagged claims.
- **No time trend.** All claims fall in January to March 2015, so monthly trends are not analyzed.

## Repository Structure
```text
insurance-claims-analysis/
├── data/
│   ├── raw/        (original insurance_claims.csv)
│   └── cleaned/    (insurance_clean.csv, claims_scored.csv)
├── notebooks/      (01_cleaning.ipynb)
├── sql/            (analysis_queries.sql)
├── dashboard/      (insurance_claims_dashboard.pbix, dashboard_main.png)
├── images/
└── README.md
```

## How to Use
1. Run `notebooks/01_cleaning.ipynb` to create the cleaned dataset.
2. Load `data/cleaned/insurance_clean.csv` into MySQL as a table named `claims` and run `sql/analysis_queries.sql`.
3. Open `dashboard/insurance_claims_dashboard.pbix` in Power BI Desktop to explore the dashboard.
4. copy and paste link into browser to see web dashboard 
file:///C:/Users/SAYALI/Documents/Insurance%20Claims%20Risk%20and%20Fraud%20Analysis/docs/index.html

## Author
Sayali Dabade | [LinkedIn](https://linkedin.com/in/sayali-dabade-138680231) | [GitHub](https://github.com/sayali07-bot)