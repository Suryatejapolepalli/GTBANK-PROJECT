from datetime import datetime
from airflow import DAG
from airflow.providers.google.cloud.operators.dataproc import (
    DataprocStartClusterOperator,
    DataprocSubmitJobOperator,
    DataprocStopClusterOperator,
)
from airflow.providers.google.cloud.operators.bigquery import BigQueryInsertJobOperator

PROJECT_ID = "globaltrust-banking-platform"
REGION = "us-central1"
CLUSTER_NAME = "gtbank-spark-cluster"

PYSPARK_JOB = {
    "reference": {"project_id": PROJECT_ID},
    "placement": {"cluster_name": CLUSTER_NAME},
    "pyspark_job": {
        "main_python_file_uri": "gs://gtbank-temp-surya/scripts/banking_batch_etl.py"
    },
}

with DAG(
    dag_id="gtbank_batch_warehouse_pipeline",
    start_date=datetime(2026, 1, 1),
    schedule=None,
    catchup=False,
    tags=["gtbank"],
) as dag:

    start_cluster = DataprocStartClusterOperator(
        task_id="start_dataproc_cluster",
        project_id=PROJECT_ID,
        region=REGION,
        cluster_name=CLUSTER_NAME,
    )

    run_batch_etl = DataprocSubmitJobOperator(
        task_id="run_dataproc_batch_etl",
        project_id=PROJECT_ID,
        region=REGION,
        job=PYSPARK_JOB,
    )

    run_warehouse_load = BigQueryInsertJobOperator(
        task_id="run_bigquery_warehouse_procedures",
        configuration={
            "query": {
                "query": """
CALL `globaltrust-banking-platform.gtbank_analytics.sp_run_batch_warehouse_load`();
""",
                "useLegacySql": False,
            }
        },
    )

    stop_cluster = DataprocStopClusterOperator(
        task_id="stop_dataproc_cluster",
        project_id=PROJECT_ID,
        region=REGION,
        cluster_name=CLUSTER_NAME,
        trigger_rule="all_done",
    )

    start_cluster >> run_batch_etl >> run_warehouse_load >> stop_cluster