CREATE OR REPLACE PROCEDURE `globaltrust-banking-platform.gtbank_analytics.sp_load_account_scd2`()
BEGIN

DECLARE v_run_id STRING DEFAULT CONCAT('RUN_ACCOUNT_', FORMAT_TIMESTAMP('%Y%m%d_%H%M%S', CURRENT_TIMESTAMP()));
DECLARE v_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP();

DECLARE v_total_records INT64 DEFAULT 0;
DECLARE v_insert_count INT64 DEFAULT 0;
DECLARE v_update_count INT64 DEFAULT 0;
DECLARE v_update_insert_count INT64 DEFAULT 0;
DECLARE v_unchanged_count INT64 DEFAULT 0;
DECLARE v_reject_count INT64 DEFAULT 0;

LOAD DATA OVERWRITE `globaltrust-banking-platform.gtbank_analytics.stg_account`
FROM FILES (
  format='PARQUET',
  uris=['gs://gtbank-curated-surya/accounts/*']
);

SET v_total_records = (
  SELECT COUNT(*) FROM `globaltrust-banking-platform.gtbank_analytics.stg_account`
);

CREATE OR REPLACE TEMP TABLE valid_account AS
SELECT *,
  TO_HEX(MD5(CONCAT(
    COALESCE(account_id,''),
    COALESCE(customer_id,''),
    COALESCE(account_type,''),
    COALESCE(CAST(balance AS STRING),'')
  ))) AS new_hash
FROM `globaltrust-banking-platform.gtbank_analytics.stg_account`
WHERE account_id IS NOT NULL
  AND customer_id IS NOT NULL
  AND account_type IS NOT NULL;

CREATE OR REPLACE TEMP TABLE reject_account AS
SELECT *
FROM `globaltrust-banking-platform.gtbank_analytics.stg_account`
WHERE account_id IS NULL
   OR customer_id IS NULL
   OR account_type IS NULL;

SET v_reject_count = (SELECT COUNT(*) FROM reject_account);

CREATE OR REPLACE TEMP TABLE new_accounts AS
SELECT s.*
FROM valid_account s
LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` d
ON s.account_id = d.account_id
AND d.is_current = TRUE
WHERE d.account_id IS NULL;

CREATE OR REPLACE TEMP TABLE changed_accounts AS
SELECT s.*
FROM valid_account s
JOIN `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` d
ON s.account_id = d.account_id
AND d.is_current = TRUE
WHERE s.new_hash != d.record_hash;

CREATE OR REPLACE TEMP TABLE unchanged_accounts AS
SELECT s.*
FROM valid_account s
JOIN `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` d
ON s.account_id = d.account_id
AND d.is_current = TRUE
WHERE s.new_hash = d.record_hash;

SET v_insert_count = (SELECT COUNT(*) FROM new_accounts);
SET v_update_count = (SELECT COUNT(*) FROM changed_accounts);
SET v_update_insert_count = (SELECT COUNT(*) FROM changed_accounts);
SET v_unchanged_count = (SELECT COUNT(*) FROM unchanged_accounts);

UPDATE `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2` d
SET
  is_current = FALSE,
  effective_end_date = CURRENT_TIMESTAMP(),
  updated_run_id = v_run_id,
  updated_timestamp = CURRENT_TIMESTAMP()
WHERE d.is_current = TRUE
AND d.account_id IN (
  SELECT account_id FROM changed_accounts
);

INSERT INTO `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2`
(
  account_sk,
  account_id,
  customer_id,
  account_type,
  balance,
  effective_start_date,
  effective_end_date,
  is_current,
  record_hash,
  load_timestamp,
  created_run_id,
  updated_run_id,
  created_timestamp,
  updated_timestamp
)
SELECT
  GENERATE_UUID(),
  account_id,
  customer_id,
  account_type,
  balance,
  CURRENT_TIMESTAMP(),
  TIMESTAMP('9999-12-31'),
  TRUE,
  new_hash,
  load_timestamp,
  v_run_id,
  CAST(NULL AS STRING),
  CURRENT_TIMESTAMP(),
  CAST(NULL AS TIMESTAMP)
FROM new_accounts

UNION ALL

SELECT
  GENERATE_UUID(),
  account_id,
  customer_id,
  account_type,
  balance,
  CURRENT_TIMESTAMP(),
  TIMESTAMP('9999-12-31'),
  TRUE,
  new_hash,
  load_timestamp,
  v_run_id,
  CAST(NULL AS STRING),
  CURRENT_TIMESTAMP(),
  CAST(NULL AS TIMESTAMP)
FROM changed_accounts;

INSERT INTO `globaltrust-banking-platform.gtbank_analytics.etl_audit_log`
VALUES
(
  v_run_id,
  'ACCOUNT_SCD2_LOAD',
  v_total_records,
  v_insert_count,
  v_update_count,
  v_update_insert_count,
  v_unchanged_count,
  v_reject_count,
  'SUCCESS',
  v_start_time,
  CURRENT_TIMESTAMP()
);

END;