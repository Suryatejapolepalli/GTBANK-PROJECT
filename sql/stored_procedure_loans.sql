CREATE OR REPLACE PROCEDURE `globaltrust-banking-platform.gtbank_analytics.sp_load_loan_fact`()
BEGIN

LOAD DATA OVERWRITE `globaltrust-banking-platform.gtbank_analytics.stg_loan`
FROM FILES (
  format='PARQUET',
  uris=['gs://gtbank-curated-surya/loans/*']
);

MERGE `globaltrust-banking-platform.gtbank_analytics.fact_loan` t
USING `globaltrust-banking-platform.gtbank_analytics.stg_loan` s

ON t.loan_id = s.loan_id

WHEN NOT MATCHED THEN
INSERT
(
  loan_id,
  customer_id,
  loan_amount,
  loan_type,
  run_id,
  load_timestamp
)
VALUES
(
  s.loan_id,
  s.customer_id,
  s.loan_amount,
  s.loan_type,
  s.run_id,
  s.load_timestamp
);

END;