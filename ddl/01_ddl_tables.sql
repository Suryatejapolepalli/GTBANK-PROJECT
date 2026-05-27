-- Dataset
CREATE SCHEMA IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics`;

-- Staging Tables
CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.stg_customer`
(
  customer_id STRING,
  customer_name STRING,
  city STRING,
  state STRING,
  segment STRING,
  kyc_status STRING,
  run_id STRING,
  source_name STRING,
  load_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.stg_account`
(
  account_id STRING,
  customer_id STRING,
  account_type STRING,
  balance FLOAT64,
  run_id STRING,
  source_name STRING,
  load_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.stg_card`
(
  card_id STRING,
  customer_id STRING,
  card_type STRING,
  credit_limit FLOAT64,
  run_id STRING,
  source_name STRING,
  load_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.stg_loan`
(
  loan_id STRING,
  customer_id STRING,
  loan_amount FLOAT64,
  loan_type STRING,
  run_id STRING,
  source_name STRING,
  load_timestamp TIMESTAMP
);

-- SCD2 Dimensions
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
  load_timestamp TIMESTAMP,
  created_run_id STRING,
  updated_run_id STRING,
  created_timestamp TIMESTAMP,
  updated_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.dim_account_scd2`
(
  account_sk STRING,
  account_id STRING,
  customer_id STRING,
  account_type STRING,
  balance FLOAT64,
  effective_start_date TIMESTAMP,
  effective_end_date TIMESTAMP,
  is_current BOOL,
  record_hash STRING,
  load_timestamp TIMESTAMP,
  created_run_id STRING,
  updated_run_id STRING,
  created_timestamp TIMESTAMP,
  updated_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.dim_card_scd2`
(
  card_sk STRING,
  card_id STRING,
  customer_id STRING,
  card_type STRING,
  credit_limit FLOAT64,
  effective_start_date TIMESTAMP,
  effective_end_date TIMESTAMP,
  is_current BOOL,
  record_hash STRING,
  load_timestamp TIMESTAMP,
  created_run_id STRING,
  updated_run_id STRING,
  created_timestamp TIMESTAMP,
  updated_timestamp TIMESTAMP
);

-- Fact Tables
CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.fact_loan`
(
  loan_id STRING,
  customer_id STRING,
  loan_amount FLOAT64,
  loan_type STRING,
  run_id STRING,
  load_timestamp TIMESTAMP
);

CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.fact_transactions_stream`
(
  txn_id STRING,
  account_id STRING,
  amount FLOAT64,
  merchant STRING,
  location STRING,
  channel STRING,
  event_time TIMESTAMP,
  ingestion_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP()
);

-- Audit Table
CREATE TABLE IF NOT EXISTS `globaltrust-banking-platform.gtbank_analytics.etl_audit_log`
(
  run_id STRING,
  job_name STRING,
  total_records INT64,
  insert_count INT64,
  update_count INT64,
  update_insert_count INT64,
  unchanged_count INT64,
  reject_count INT64,
  job_status STRING,
  start_time TIMESTAMP,
  end_time TIMESTAMP
);