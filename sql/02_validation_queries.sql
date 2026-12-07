-- Validation queries: confirm the Power BI dashboard figures against SQL Server.
-- Table and column names follow the production table used in this project
-- (prod_Churn, Customer_Status, Contract, Age). Adjust them if yours differ.
-- Churn rate = churned customers / (total customers - new joiners).

-- 1. Totals and overall churn rate
SELECT
  COUNT(*) AS total_customers,
  SUM(CASE WHEN Customer_Status = 'Joined'  THEN 1 ELSE 0 END) AS new_joiners,
  SUM(CASE WHEN Customer_Status = 'Churned' THEN 1 ELSE 0 END) AS churned,
  CAST(ROUND(100.0 * SUM(CASE WHEN Customer_Status = 'Churned' THEN 1 ELSE 0 END)
       / NULLIF(COUNT(*) - SUM(CASE WHEN Customer_Status = 'Joined' THEN 1 ELSE 0 END), 0), 1)
       AS DECIMAL(5,1)) AS churn_rate_pct
FROM prod_Churn;

-- 2. Churn rate by contract type
SELECT
  Contract,
  COUNT(*) AS customers,
  SUM(CASE WHEN Customer_Status = 'Churned' THEN 1 ELSE 0 END) AS churned,
  CAST(ROUND(100.0 * SUM(CASE WHEN Customer_Status = 'Churned' THEN 1 ELSE 0 END)
       / NULLIF(COUNT(*) - SUM(CASE WHEN Customer_Status = 'Joined' THEN 1 ELSE 0 END), 0), 1)
       AS DECIMAL(5,1)) AS churn_rate_pct
FROM prod_Churn
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

-- 3. Churn rate by age group (same bins as the dashboard)
SELECT
  CASE WHEN Age < 20 THEN 'Under 20'
       WHEN Age < 35 THEN '20-34'
       WHEN Age < 50 THEN '35-49'
       ELSE '50+' END AS age_group,
  COUNT(*) AS customers,
  SUM(CASE WHEN Customer_Status = 'Churned' THEN 1 ELSE 0 END) AS churned,
  CAST(ROUND(100.0 * SUM(CASE WHEN Customer_Status = 'Churned' THEN 1 ELSE 0 END)
       / NULLIF(COUNT(*) - SUM(CASE WHEN Customer_Status = 'Joined' THEN 1 ELSE 0 END), 0), 1)
       AS DECIMAL(5,1)) AS churn_rate_pct
FROM prod_Churn
GROUP BY CASE WHEN Age < 20 THEN 'Under 20'
              WHEN Age < 35 THEN '20-34'
              WHEN Age < 50 THEN '35-49'
              ELSE '50+' END
ORDER BY MIN(Age);
