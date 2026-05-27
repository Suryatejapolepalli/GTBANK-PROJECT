CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.fact_transactions_stream` (
  txn_id STRING,
  account_id STRING,
  amount FLOAT64,
  merchant STRING,
  location STRING,
  channel STRING,
  event_time TIMESTAMP,
  ingestion_time TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.dim_customer_scd2`
(
  customer_sk STRING,
  customer_id STRING,
  customer_name STRING,
  city STRING,
  state STRING,
  segment STRING,
  kyc_status STRING,
  effective_start_date TIMESTAMP,
  effective_end_date TIMESTAMP,
  is_current BOOL,
  record_hash STRING,
  load_timestamp TIMESTAMP
);

CREATE OR REPLACE TABLE `globaltrust-banking-platform.gtbank_analytics.stg_customer`
(
  customer_id STRING,
  customer_name STRING,
  city STRING,
  state STRING,
  segment STRING,
  kyc_status STRING,
  load_timestamp TIMESTAMP
);