CREATE OR REPLACE PROCEDURE `globaltrust-banking-platform.gtbank_analytics.sp_load_card_scd2`()
BEGIN

DECLARE v_run_id STRING DEFAULT CONCAT('RUN_CARD_', FORMAT_TIMESTAMP('%Y%m%d_%H%M%S', CURRENT_TIMESTAMP()));

LOAD DATA OVERWRITE `globaltrust-banking-platform.gtbank_analytics.stg_card`
FROM FILES (
  format='PARQUET',
  uris=['gs://gtbank-curated-surya/cards/*']
);

CREATE OR REPLACE TEMP TABLE valid_card AS
SELECT *,
TO_HEX(MD5(CONCAT(
  COALESCE(card_id,''),
  COALESCE(customer_id,''),
  COALESCE(card_type,''),
  COALESCE(CAST(credit_limit AS STRING),'')
))) AS new_hash
FROM `globaltrust-banking-platform.gtbank_analytics.stg_card`;

CREATE OR REPLACE TEMP TABLE new_card AS
SELECT s.*
FROM valid_card s
LEFT JOIN `globaltrust-banking-platform.gtbank_analytics.dim_card_scd2` d
ON s.card_id=d.card_id
AND d.is_current=TRUE
WHERE d.card_id IS NULL;

CREATE OR REPLACE TEMP TABLE changed_card AS
SELECT s.*
FROM valid_card s
JOIN `globaltrust-banking-platform.gtbank_analytics.dim_card_scd2` d
ON s.card_id=d.card_id
AND d.is_current=TRUE
WHERE s.new_hash != d.record_hash;

UPDATE `globaltrust-banking-platform.gtbank_analytics.dim_card_scd2`
SET
  is_current=FALSE,
  effective_end_date=CURRENT_TIMESTAMP(),
  updated_run_id=v_run_id,
  updated_timestamp=CURRENT_TIMESTAMP()
WHERE is_current=TRUE
AND card_id IN (
  SELECT card_id FROM changed_card
);

INSERT INTO `globaltrust-banking-platform.gtbank_analytics.dim_card_scd2`
(
  card_sk,
  card_id,
  customer_id,
  card_type,
  credit_limit,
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
  card_id,
  customer_id,
  card_type,
  credit_limit,
  CURRENT_TIMESTAMP(),
  TIMESTAMP('9999-12-31'),
  TRUE,
  new_hash,
  load_timestamp,
  v_run_id,
  CAST(NULL AS STRING),
  CURRENT_TIMESTAMP(),
  CAST(NULL AS TIMESTAMP)
FROM new_card

UNION ALL

SELECT
  GENERATE_UUID(),
  card_id,
  customer_id,
  card_type,
  credit_limit,
  CURRENT_TIMESTAMP(),
  TIMESTAMP('9999-12-31'),
  TRUE,
  new_hash,
  load_timestamp,
  v_run_id,
  CAST(NULL AS STRING),
  CURRENT_TIMESTAMP(),
  CAST(NULL AS TIMESTAMP)
FROM changed_card;

END;