SELECT COUNT(*) FROM credit_card_raw;
SELECT * FROM credit_card_raw LIMIT 5; 
----
SELECT
    education,
    COUNT(*) AS frequency
FROM credit_card_raw
GROUP BY education
ORDER BY frequency DESC;
----
SELECT DISTINCT gender
FROM credit_card_raw;

SELECT DISTINCT education
FROM credit_card_raw;

SELECT DISTINCT marital_status
FROM credit_card_raw;
----
SELECT
    "default",
    COUNT(*) AS frequency,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS percentage
FROM credit_card_raw
GROUP BY "default";
----
SELECT
    COUNT(*) FILTER (WHERE education IS NULL)
        AS missing_education,
    COUNT(*) FILTER (WHERE gender IS NULL)
        AS missing_gender,
    COUNT(*) FILTER (WHERE age IS NULL)
        AS missing_age
FROM credit_card_raw;
----
SELECT *
FROM credit_card_raw
WHERE age <= 0
   OR credit_limit < 0;
----
SELECT 
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE ABS((balance_1 + balance_2 + balance_3 + balance_4 + balance_5 + balance_6) / 6.0 - avg_balance) > 0.01
    ) AS bad_avg_balance_cnt,
    MAX(ABS((balance_1 + balance_2 + balance_3 + balance_4 + balance_5 + balance_6) / 6.0 - avg_balance)) AS max_bal_diff,

    COUNT(*) FILTER (
        WHERE ABS((payment_1 + payment_2 + payment_3 + payment_4 + payment_5 + payment_6) / 6.0 - avg_payment) > 0.01
    ) AS bad_avg_payment_cnt,
    MAX(ABS((payment_1 + payment_2 + payment_3 + payment_4 + payment_5 + payment_6) / 6.0 - avg_payment)) AS max_pay_diff
FROM credit_card_raw;
----
DROP TABLE IF EXISTS credit_card_clean;

CREATE TABLE credit_card_clean AS
WITH base AS (
    SELECT
        ROW_NUMBER() OVER () AS client_id,
        credit_limit,
        LOWER(TRIM(gender)) AS gender,
        CASE 
            WHEN education IN ('0', 'other1', 'other2', 'other3') THEN 'other'
            ELSE LOWER(TRIM(education))
        END AS education,
        CASE 
            WHEN marital_status = '0' THEN 'other'
            ELSE LOWER(TRIM(marital_status))
        END AS marital_status,
        age,
        REPLACE(REPLACE(timeliness_1, 'm', ''), '+', '')::INT AS timeliness_1,
        REPLACE(REPLACE(timeliness_2, 'm', ''), '+', '')::INT AS timeliness_2,
        REPLACE(REPLACE(timeliness_3, 'm', ''), '+', '')::INT AS timeliness_3,
        REPLACE(REPLACE(timeliness_4, 'm', ''), '+', '')::INT AS timeliness_4,
        REPLACE(REPLACE(timeliness_5, 'm', ''), '+', '')::INT AS timeliness_5,
        REPLACE(REPLACE(timeliness_6, 'm', ''), '+', '')::INT AS timeliness_6,
        balance_1, balance_2, balance_3, balance_4, balance_5, balance_6,
        payment_1, payment_2, payment_3, payment_4, payment_5, payment_6,
        avg_balance,
        avg_payment,
        CASE WHEN LOWER(TRIM("default")) = 'yes' THEN 1 ELSE 0 END AS is_default
    FROM credit_card_raw
)
SELECT
    *,
	-- 1. Average credit utilization ratio (negative balances represent overpayments, floored at 0 for easier business grouping)
    ROUND((GREATEST(0, avg_balance) / NULLIF(credit_limit, 0))::NUMERIC, 4) AS credit_utilization,
    -- 2. Maximum delinquency months over the 6-month period
    GREATEST(timeliness_1, timeliness_2, timeliness_3, timeliness_4, timeliness_5, timeliness_6) AS max_delinquency,
    -- 3. Average payment-to-bill ratio (average payment / average bill)
    ROUND((avg_payment / NULLIF(GREATEST(0, avg_balance), 0))::NUMERIC, 4) AS payment_to_bill_ratio,
    -- 4. Delinquency trend (most recent month minus earliest month; >0 indicates recent deterioration)
    (timeliness_1 - timeliness_6) AS delinquency_trend
FROM base;

