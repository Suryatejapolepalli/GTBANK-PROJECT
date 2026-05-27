-- =====================================================
-- CUSTOMER 360 VIEW
-- =====================================================

CREATE OR REPLACE VIEW `globaltrust-banking-platform.gtbank_analytics.vw_customer_360`
AS

SELECT
    c.customer_id,
    c.customer_name,
    c.city,
    c.state,
    c.segment,
    c.kyc_status,

    a.account_id,
    a.account_type,
    a.balance,

    cd.card_id,
    cd.card_type,
    cd.credit_limit,

    l.loan_id,
    l.loan_amount,
    l.loan_type

FROM `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2` c

LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` a
ON c.customer_id = a.customer_id
AND a.is_current = TRUE

LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.dim_card_scd2` cd
ON c.customer_id = cd.customer_id
AND cd.is_current = TRUE

LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.fact_loan` l
ON c.customer_id = l.customer_id

WHERE c.is_current = TRUE;


-- =====================================================
-- FRAUD SUMMARY VIEW
-- =====================================================

CREATE OR REPLACE VIEW `globaltrust-banking-platform.gtbank_analytics.vw_fraud_summary`
AS

SELECT
    a.customer_id,

    COUNT(*) AS total_transactions,
    SUM(t.amount) AS total_transaction_amount,
    AVG(t.amount) AS avg_transaction_amount,
    MAX(t.amount) AS max_transaction_amount

FROM `globaltrust-banking-platform.gtbank_analytics.fact_transactions_stream` t

JOIN `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` a
ON t.account_id = a.account_id
AND a.is_current = TRUE

GROUP BY a.customer_id;

-- =====================================================
-- RISK ANALYTICS VIEW
-- =====================================================

CREATE OR REPLACE VIEW `globaltrust-banking-platform.gtbank_analytics.vw_risk_analytics`
AS

SELECT
    c.customer_id,
    c.customer_name,
    c.segment,

    a.balance,

    l.loan_amount,
    l.loan_type,

    CASE
        WHEN l.loan_amount >= 50000 THEN 'HIGH'
        WHEN l.loan_amount >= 20000 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS risk_category

FROM `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2` c

LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` a
ON c.customer_id = a.customer_id
AND a.is_current = TRUE

LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.fact_loan` l
ON c.customer_id = l.customer_id

WHERE c.is_current = TRUE;


-- =====================================================
-- ACCOUNT BALANCE SUMMARY
-- =====================================================

CREATE OR REPLACE VIEW `globaltrust-banking-platform.gtbank_analytics.vw_account_balance_summary`
AS

SELECT
    account_type,
    COUNT(*) AS total_accounts,
    SUM(balance) AS total_balance,
    AVG(balance) AS avg_balance,
    MAX(balance) AS max_balance,
    MIN(balance) AS min_balance

FROM `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2`

WHERE is_current = TRUE

GROUP BY account_type;


-- =====================================================
-- CUSTOMER SEGMENT ANALYTICS
-- =====================================================

CREATE OR REPLACE VIEW `globaltrust-banking-platform.gtbank_analytics.vw_customer_segment_analysis`
AS

SELECT
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT account_id) AS total_accounts,
    SUM(balance) AS total_balance

FROM `globaltrust-banking-platform.gtbank_analytics.vw_customer_360`

GROUP BY segment;