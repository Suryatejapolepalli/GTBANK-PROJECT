# GTBank Enterprise Banking Data Platform on GCP

## Project Overview

This project demonstrates the design and implementation of an enterprise-grade banking data platform on Google Cloud Platform (GCP). The platform supports both batch and real-time data processing using modern cloud-native architectures and enterprise ETL frameworks.

The solution processes customer, account, card, loan, and transaction data using scalable PySpark pipelines on Dataproc, stores curated analytical datasets in BigQuery, and orchestrates workflows using Cloud Composer (Airflow).

The project implements enterprise data engineering concepts including:

- Config-driven ETL framework
- Schema enforcement
- Incremental warehouse loading
- Slowly Changing Dimension (SCD Type 2)
- Audit and reject frameworks
- Real-time transaction streaming
- Cloud-native orchestration
- Analytical data marts and business views

---

# Business Problem

Modern banking systems generate massive volumes of transactional and customer data from multiple internal platforms such as:

- Core Banking Systems
- Customer KYC Systems
- Card Processing Platforms
- Loan Management Systems
- Real-Time Payment Gateways

The challenge is to:

- Consolidate data from multiple systems
- Process batch and streaming workloads
- Maintain historical customer/account changes
- Provide analytical reporting
- Support fraud monitoring
- Build scalable and cost-optimized pipelines

---

## Architecture Diagram

![GCP Banking Architecture](architecture/gcp_architecture.png)


## Batch Pipeline

```text
GCS Raw Layer
      ↓
Dataproc PySpark ETL
      ↓
Curated / Reject / Audit Layers
      ↓
BigQuery Staging
      ↓
SCD2 / Fact Procedures
      ↓
Analytics Views
```

## Real-Time Streaming Pipeline

```text
Transaction Producer
      ↓
Pub/Sub
      ↓
Cloud Function
      ↓
BigQuery fact_transactions_stream
      ↓
Fraud Analytics Views
```

## Orchestration

```text
Cloud Composer (Airflow)
      ↓
Start Dataproc Cluster
      ↓
Run PySpark ETL
      ↓
Execute BigQuery Procedures
      ↓
Stop Dataproc Cluster
```

---

# GCP Services Used

| Service | Purpose |
|---|---|
| Google Cloud Storage (GCS) | Raw, Curated, Reject, Audit storage |
| Dataproc | Distributed PySpark ETL processing |
| BigQuery | Enterprise Data Warehouse |
| Pub/Sub | Real-time transaction streaming |
| Cloud Functions | Event-driven transaction ingestion |
| Cloud Composer | Workflow orchestration using Airflow |
| IAM | Access management and security |
| Cloud Logging | Monitoring and troubleshooting |

---

# Data Sources

| Source System | Description |
|---|---|
| Customer KYC | Customer onboarding and KYC data |
| Core Banking | Account and balance information |
| Card Systems | Credit/Debit card data |
| Loan Systems | Loan account information |
| Transaction Stream | Real-time payment transactions |

---

# Enterprise Data Lake Architecture

## Raw Layer

Stores source CSV files from internal banking systems.

```text
gs://gtbank-raw-surya/
```

## Curated Layer

Validated and transformed datasets stored in Parquet format.

```text
gs://gtbank-curated-surya/
```

## Reject Layer

Invalid records with reject reasons.

```text
gs://gtbank-reject-surya/
```

## Audit Layer

ETL execution statistics and audit metrics.

```text
gs://gtbank-audit-surya/
```

---

# PySpark Batch ETL Framework

The ETL framework was developed using PySpark on Dataproc with reusable config-driven architecture.

## Features

- Dynamic source processing
- Explicit schema enforcement
- Mandatory column validation
- Reject handling framework
- Audit logging
- Partition-ready curated storage
- Parquet optimization
- Reusable ETL design

---

# BigQuery Warehouse Design

## Staging Tables

- stg_customer
- stg_account
- stg_card
- stg_loan

## SCD Type 2 Dimensions

- dim_customer_scd2
- dim_account_scd2
- dim_card_scd2

## Fact Tables

- fact_loan
- fact_transactions_stream

## Audit Tables

- etl_audit_log

---

# SCD Type 2 Implementation

The warehouse implements Slowly Changing Dimension Type 2 logic for maintaining historical changes.

## Features

- Historical versioning
- Effective start/end dates
- Current active record tracking
- Hash-based change detection
- Incremental merge logic
- Audit tracking

## Example

| customer_id | city | is_current |
|---|---|---|
| C101 | Dallas | FALSE |
| C101 | Chicago | TRUE |

---

# Cloud Composer Orchestration

Airflow DAG automates the complete batch pipeline.

## Workflow

```text
Start Dataproc Cluster
        ↓
Run Batch ETL
        ↓
Execute BigQuery Procedures
        ↓
Load Warehouse Tables
        ↓
Stop Dataproc Cluster
```

## Benefits

- Workflow automation
- Dependency management
- Retry handling
- Centralized orchestration
- Cost optimization

---

# Real-Time Fraud Monitoring

The platform supports streaming transaction analytics using Pub/Sub and Cloud Functions.

## Features

- Real-time transaction ingestion
- Fraud analytics
- Transaction aggregation
- Streaming architecture
- Low-latency analytics

---

# Analytics Views

## Customer 360

Combines customer, account, card, and loan information into a unified analytical view.

## Fraud Summary

Provides transaction aggregation and fraud monitoring insights.

## Risk Analytics

Generates customer risk categorization based on loan exposure and account balances.

## Segment Analysis

Provides customer segmentation analytics for business reporting.

---

# Repository Structure

```text
GTBANK-PROJECT/
│
├── airflow/
│   └── gtbank_batch_pipeline_dag.py
│
├── cloud-function/
│
├── data/
│
├── datagenerator/
│
├── pyspark/
│   └── banking_batch_etl.py
│
├── sql/
│   ├── 01_ddl_tables.sql
│   ├── 02_load_staging.sql
│   ├── 03_customer_scd2_procedure.sql
│   ├── 04_account_scd2_procedure.sql
│   ├── 05_card_scd2_procedure.sql
│   ├── 06_loan_fact_procedure.sql
│   ├── 07_master_batch_procedure.sql
│   └── 08_analytics_views.sql
│
└── README.md
```

---

# Key Enterprise Features

- Enterprise ETL Architecture
- Reusable PySpark Framework
- Schema Enforcement
- Incremental Warehouse Loads
- SCD Type 2 Processing
- Audit & Reject Frameworks
- Real-Time Streaming
- Cloud Composer Orchestration
- BigQuery Analytics Warehouse
- Production-Style Cloud Architecture

---

# Future Enhancements

- Looker / Power BI Dashboards
- CI/CD Deployment Pipelines
- Terraform Infrastructure Automation
- Data Quality Monitoring
- ML-Based Fraud Detection
- Data Catalog Integration
- Monitoring & Alerting Frameworks

---

# Author

Surya Teja Polepalli

Master’s in Business Analytics  
Enterprise Data Engineering | Cloud Data Platforms | Big Data | Analytics Engineering