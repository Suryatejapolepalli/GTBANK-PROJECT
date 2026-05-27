CREATE OR REPLACE PROCEDURE `globaltrust-banking-platform.gtbank_analytics.sp_customer_scd2_load`()
BEGIN
DECLARE v_run_id STRING DEFAULT CONCAT('RUN_', FORMAT_TIMESTAMP('%Y%m%d_%H%M%S', CURRENT_TIMESTAMP()));
DECLARE v_start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP();

DECLARE v_total_records INT64 DEFAULT 0;
DECLARE v_insert_count INT64 DEFAULT 0;
DECLARE v_update_count INT64 DEFAULT 0;
DECLARE v_update_insert_count INT64 DEFAULT 0;
DECLARE v_unchanged_count INT64 DEFAULT 0;
DECLARE v_reject_count INT64 DEFAULT 0;


LOAD DATA OVERWRITE `globaltrust-banking-platform.gtbank_analytics.stg_customer`
  FROM FILES (
    format = 'PARQUET',
    uris = ['gs://gtbank-curated-surya/customers/*']
  );

SET v_total_records = (
  SELECT COUNT(*) FROM `globaltrust-banking-platform.gtbank_analytics.stg_customer`
);

CREATE OR REPLACE TEMP TABLE valid_stg AS
SELECT *,
  TO_HEX(MD5(CONCAT(
    COALESCE(customer_name,''),
    COALESCE(city,''),
    COALESCE(state,''),
    COALESCE(segment,''),
    COALESCE(kyc_status,'')
  ))) AS new_hash
FROM `globaltrust-banking-platform.gtbank_analytics.stg_customer`
WHERE customer_id IS NOT NULL
  AND customer_name IS NOT NULL
  AND kyc_status IN ('Approved','Pending');

CREATE OR REPLACE TEMP TABLE reject_stg AS
SELECT *
FROM `globaltrust-banking-platform.gtbank_analytics.stg_customer`
WHERE customer_id IS NULL
   OR customer_name IS NULL
   OR kyc_status NOT IN ('Approved','Pending');

SET v_reject_count = (SELECT COUNT(*) FROM reject_stg);

CREATE OR REPLACE TEMP TABLE new_customers AS
SELECT s.*
FROM valid_stg s
LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2` d
  ON s.customer_id = d.customer_id
 AND d.is_current = TRUE
WHERE d.customer_id IS NULL;

CREATE OR REPLACE TEMP TABLE changed_customers AS
SELECT s.*
FROM valid_stg s
JOIN `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2` d
  ON s.customer_id = d.customer_id
 AND d.is_current = TRUE
WHERE s.new_hash != d.record_hash;

CREATE OR REPLACE TEMP TABLE unchanged_customers AS
SELECT s.*
FROM valid_stg s
JOIN `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2` d
  ON s.customer_id = d.customer_id
 AND d.is_current = TRUE
WHERE s.new_hash = d.record_hash;

SET v_insert_count = (SELECT COUNT(*) FROM new_customers);
SET v_update_count = (SELECT COUNT(*) FROM changed_customers);
SET v_update_insert_count = (SELECT COUNT(*) FROM changed_customers);
SET v_unchanged_count = (SELECT COUNT(*) FROM unchanged_customers);

UPDATE `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2` d
SET
  is_current = FALSE,
  effective_end_date = CURRENT_TIMESTAMP(),
  updated_run_id = v_run_id,
  updated_timestamp = CURRENT_TIMESTAMP()
WHERE d.is_current = TRUE
  AND d.customer_id IN (
    SELECT customer_id FROM changed_customers
  );

INSERT INTO `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2`
(
  customer_sk, customer_id, customer_name, city, state, segment, kyc_status,
  effective_start_date, effective_end_date, is_current, record_hash,
  load_timestamp, created_run_id, updated_run_id, created_timestamp, updated_timestamp
)
SELECT
  GENERATE_UUID(),
  customer_id,
  customer_name,
  city,
  state,
  segment,
  kyc_status,
  CURRENT_TIMESTAMP(),
  TIMESTAMP('9999-12-31'),
  TRUE,
  new_hash,
  load_timestamp,
  v_run_id,
  CAST(NULL AS STRING),
  CURRENT_TIMESTAMP(),
  CAST(NULL AS TIMESTAMP)
FROM new_customers

UNION ALL

SELECT
  GENERATE_UUID(),
  customer_id,
  customer_name,
  city,
  state,
  segment,
  kyc_status,
  CURRENT_TIMESTAMP(),
  TIMESTAMP('9999-12-31'),
  TRUE,
  new_hash,
  load_timestamp,
  v_run_id,
  CAST(NULL AS STRING),
  CURRENT_TIMESTAMP(),
  CAST(NULL AS TIMESTAMP)
FROM changed_customers;

INSERT INTO `globaltrust-banking-platform.gtbank_analytics.etl_audit_log`
VALUES
(
  v_run_id,
  'CUSTOMER_SCD2_LOAD',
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