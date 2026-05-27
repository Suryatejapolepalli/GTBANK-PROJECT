from pyspark.sql import SparkSession, Row
from pyspark.sql.functions import col, current_timestamp, lit
from pyspark.sql.types import *
from functools import reduce
import uuid

spark = SparkSession.builder.appName("GTBank_Batch_ETL_Framework").getOrCreate()

RUN_ID = "RUN_" + str(uuid.uuid4())

sources = [
    {
        "source_name": "customer",
        "input_path": "gs://gtbank-raw-surya/internal/customer_kyc/*.csv",
        "curated_path": "gs://gtbank-curated-surya/customer/",
        "reject_path": "gs://gtbank-reject-surya/customer/",
        "audit_path": "gs://gtbank-audit-surya/customer/",
        "mandatory_cols": ["customer_id", "customer_name", "kyc_status"],
        "schema": StructType([
            StructField("customer_id", StringType(), True),
            StructField("customer_name", StringType(), True),
            StructField("city", StringType(), True),
            StructField("state", StringType(), True),
            StructField("segment", StringType(), True),
            StructField("kyc_status", StringType(), True)
        ])
    },
    {
        "source_name": "accounts",
        "input_path": "gs://gtbank-raw-surya/internal/core_banking/*.csv",
        "curated_path": "gs://gtbank-curated-surya/accounts/",
        "reject_path": "gs://gtbank-reject-surya/accounts/",
        "audit_path": "gs://gtbank-audit-surya/accounts/",
        "mandatory_cols": ["account_id", "customer_id", "account_type"],
        "schema": StructType([
            StructField("account_id", StringType(), True),
            StructField("customer_id", StringType(), True),
            StructField("account_type", StringType(), True),
            StructField("balance", DoubleType(), True)
        ])
    },
    {
        "source_name": "cards",
        "input_path": "gs://gtbank-raw-surya/internal/card_system/*.csv",
        "curated_path": "gs://gtbank-curated-surya/cards/",
        "reject_path": "gs://gtbank-reject-surya/cards/",
        "audit_path": "gs://gtbank-audit-surya/cards/",
        "mandatory_cols": ["card_id", "customer_id", "card_type"],
        "schema": StructType([
            StructField("card_id", StringType(), True),
            StructField("customer_id", StringType(), True),
            StructField("card_type", StringType(), True),
            StructField("credit_limit", DoubleType(), True)
        ])
    },
    {
        "source_name": "loans",
        "input_path": "gs://gtbank-raw-surya/internal/loan_system/*.csv",
        "curated_path": "gs://gtbank-curated-surya/loans/",
        "reject_path": "gs://gtbank-reject-surya/loans/",
        "audit_path": "gs://gtbank-audit-surya/loans/",
        "mandatory_cols": ["loan_id", "customer_id", "loan_type"],
        "schema": StructType([
            StructField("loan_id", StringType(), True),
            StructField("customer_id", StringType(), True),
            StructField("loan_amount", DoubleType(), True),
            StructField("loan_type", StringType(), True)
        ])
    }
]

def process_source(cfg):
    source_name = cfg["source_name"]

    df = spark.read.csv(
        cfg["input_path"],
        header=True,
        schema=cfg["schema"]
    )

    validation_condition = reduce(
        lambda a, b: a & b,
        [col(c).isNotNull() for c in cfg["mandatory_cols"]]
    )

    valid_df = (
        df.filter(validation_condition)
          .withColumn("run_id", lit(RUN_ID))
          .withColumn("source_name", lit(source_name))
          .withColumn("load_timestamp", current_timestamp())
    )

    reject_df = (
        df.filter(~validation_condition)
          .withColumn("run_id", lit(RUN_ID))
          .withColumn("source_name", lit(source_name))
          .withColumn("reject_reason", lit("MANDATORY_FIELD_NULL"))
          .withColumn("reject_timestamp", current_timestamp())
    )

    total_count = df.count()
    valid_count = valid_df.count()
    reject_count = reject_df.count()

    valid_df.write.mode("overwrite").parquet(cfg["curated_path"])
    reject_df.write.mode("overwrite").parquet(cfg["reject_path"])

    audit_df = spark.createDataFrame([
        Row(
            run_id=RUN_ID,
            source_name=source_name,
            total_records=total_count,
            valid_records=valid_count,
            reject_records=reject_count,
            job_status="SUCCESS"
        )
    ]).withColumn("audit_timestamp", current_timestamp())

    audit_df.write.mode("overwrite").parquet(cfg["audit_path"])

    print(f"{source_name} completed")
    print(f"Total={total_count}, Valid={valid_count}, Reject={reject_count}")

for source in sources:
    process_source(source)

spark.stop()