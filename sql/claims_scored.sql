CREATE DATABASE IF NOT EXISTS insurance_db ;
USE insurance_db;
SELECT * FROM claims;

SELECT VERSION(); 
SELECT COUNT(*) AS total_rows FROM claims;
DESCRIBE claims;

SELECT policy_bind_date, incident_date FROM claims LIMIT 5;
ALTER TABLE claims MODIFY policy_bind_date DATE;
ALTER TABLE claims MODIFY incident_date DATE; 

SELECT DISTINCT incident_severity FROM claims;
SELECT DISTINCT police_report_available FROM claims;
SELECT DISTINCT insured_hobbies FROM claims;

/*Overall fraud rate and money at stake*/

SELECT COUNT(*) AS total_claims,
SUM(fraud_flag) AS fraud_claims,
ROUND(100 * SUM(fraud_flag) / COUNT(*) , 1) AS fraud_rate_pct,
ROUND(SUM(total_claim_amount) , 0) AS total_claimed,
ROUND(SUM(CASE WHEN  fraud_flag = 1 THEN total_claim_amount ELSE 0 END) , 0) AS claimed_in_fraud_cases
FROM claims;

/* Average claim: fraud vs non-fraud*/

SELECT fraud_flag,
	COUNT(*) AS claims,
    ROUND(AVG(total_claim_amount), 0) AS avg_claim_account
FROM claims
GROUP BY fraud_flag;

/*Which segments have unusually high fraud rates?
One query checks many columns. Look for fraud_rate_pct well above
the overall rate (about 1.5x higher) with at least 20 claims.*/

WITH seg AS(
SELECT 'incident_severity' AS factor , CAST(incident_severity AS CHAR) AS value,
		COUNT(*) claims, SUM(fraud_flag) AS fraud_claims
FROM claims GROUP BY incident_severity
UNION ALL
SELECT 'incident_type' , CAST(incident_type AS CHAR), COUNT(*), SUM(fraud_flag) 
FROM claims GROUP BY incident_type
UNION ALL
SELECT 'collision_type' , CAST(collision_type AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY collision_type
UNION ALL
SELECT 'police_report_available', CAST(police_report_available AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY police_report_available
UNION ALL
SELECT 'property_damage', CAST(property_damage AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY property_damage
UNION ALL
SELECT 'authorities_contacted', CAST(authorities_contacted AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY authorities_contacted
UNION ALL
SELECT 'insured_hobbies', CAST(insured_hobbies AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY insured_hobbies
UNION ALL
SELECT 'insured_occupation', CAST(insured_occupation AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY insured_occupation
UNION ALL
SELECT 'incident_state', CAST(incident_state AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY incident_state
UNION ALL
SELECT 'claim_band', CAST(claim_band AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY claim_band
UNION ALL
SELECT 'age_group', CAST(age_group AS CHAR), COUNT(*), SUM(fraud_flag)
FROM claims GROUP BY age_group
)
SELECT factor, value, claims, fraud_claims,
	   ROUND(100 * fraud_claims / claims, 1) AS fraud_rate_pct
FROM seg
WHERE claims >=20
ORDER BY  fraud_rate_pct DESC;

/*Window functions 
-- Top 5 largest claims in each state*/

SELECT * 
FROM ( 
	SELECT claim_id, incident_state, total_claim_amount, fraud_flag,
		RANK() OVER(PARTITION BY incident_state ORDER BY total_claim_amount DESC) AS rnk
	FROM claims
) t
WHERE rnk <= 5
ORDER BY incident_state , rnk;

/*Monthly claims with a running total*/

SELECT incident_month,
	   COUNT(*) AS claims,
       SUM(COUNT(*)) OVER (ORDER BY incident_month) AS running_total_claims
FROM claims
GROUP BY incident_month
ORDER BY incident_month;


CREATE OR REPLACE VIEW claims_scored AS 
SELECT s.*,
		CASE WHEN s.risk_score >= 4 THEN 'High'
			 WHEN s.risk_score >= 2 THEN 'Medium'
             ELSE 'Low' END AS risk_band
FROM (
	SELECT c.*,
			( CASE WHEN c.incident_severity = "Major Damage" THEN 2
ELSE 0 END
		+ CASE WHEN c.insured_hobbies IN ('chess','cross-fit') THEN 2
ELSE 0 END
		+ CASE WHEN c.total_claim_amount > 6000 THEN 1
ELSE 0 END
		) AS risk_score
	FROM claims c 

) s;

SELECT claim_id,total_claim_amount,risk_score,risk_band,fraud_flag
FROM  claims_scored
ORDER BY  risk_score DESC
LIMIT 20;

SELECT risk_band,
	   COUNT(*) AS claims,
       SUM(fraud_flag) AS fraud_claims,
       ROUND(100 * SUM(fraud_flag) / COUNT(*), 1) AS
fraud_rate_pct,
		ROUND(100 * SUM(fraud_flag)/(SELECT SUM(fraud_flag) FROM claims),
1) AS pct_of_all_fraud_caught,
	  ROUND(SUM(total_claim_amount), 0) AS total_claimed
FROM claims_scored
GROUP BY risk_band
ORDER BY FIELD(risk_band, 'High','Medium','Low');

/*Fraud rate for each individual score value*/

SELECT risk_score,
	   COUNT(*) AS claims,
       ROUND(100 * SUM(fraud_flag) / COUNT(*), 1) AS fraud_rate_pct
FROM claims_scored
GROUP BY risk_score
ORDER BY risk_score;

SELECT risk_band,
       COUNT(*) AS claims,
       ROUND(100 * SUM(fraud_flag) / COUNT(*), 1) AS fraud_rate_pct
FROM claims_scored
WHERE claim_id > 700
GROUP BY risk_band
ORDER BY FIELD(risk_band, 'High', 'Medium', 'Low');

SELECT * FROM claims_scored;


	