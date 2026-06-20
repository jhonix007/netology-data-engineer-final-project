import os
from datetime import datetime
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine

from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.postgres.operators.postgres import PostgresOperator

BASE_DIR = Path("/opt/airflow")
CSV_PATH = BASE_DIR / "etl" / "sales.csv"

DB_USER = os.getenv("DB_USER", "dw_user")
DB_PASS = os.getenv("DB_PASS")
DB_HOST = os.getenv("DB_HOST", "host.docker.internal")
DB_PORT = os.getenv("DB_PORT", "5433")
DB_NAME = os.getenv("DB_NAME", "sales_dw")


def load_stg_sales():
    if not DB_PASS:
        raise RuntimeError("Set DB_PASS environment variable before running DAG.")

    engine = create_engine(
        f"postgresql+psycopg2://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
    )

    df = pd.read_csv(CSV_PATH)
    df = df.rename(
        columns={
            "Invoice ID": "invoice_id",
            "Branch": "branch",
            "City": "city",
            "Customer type": "customer_type",
            "Gender": "gender",
            "Product line": "product_line",
            "Unit price": "unit_price",
            "Quantity": "quantity",
            "Tax 5%": "tax_5",
            "Total": "total",
            "Date": "sale_date",
            "Time": "sale_time",
            "Payment": "payment",
            "cogs": "cogs",
            "gross margin percentage": "gross_margin_percentage",
            "gross income": "gross_income",
            "Rating": "rating",
        }
    )

    df["sale_date"] = pd.to_datetime(df["sale_date"]).dt.date
    df["sale_time"] = pd.to_datetime(df["sale_time"]).dt.time

    numeric_cols = [
        "unit_price",
        "quantity",
        "tax_5",
        "total",
        "cogs",
        "gross_margin_percentage",
        "gross_income",
        "rating",
    ]
    for col in numeric_cols:
        df[col] = pd.to_numeric(df[col])

    with engine.begin() as conn:
        df.to_sql("stg_sales", conn, if_exists="append", index=False)


with DAG(
    dag_id="sales_dw_etl",
    start_date=datetime(2025, 12, 1),
    schedule_interval=None,
    catchup=False,
    description="ETL: CSV -> STG -> NDS -> DDS",
    tags=["sales_dw"],
    template_searchpath=["/opt/airflow/sql"],  # <<< ВАЖНО
) as dag:

    load_stg = PythonOperator(
        task_id="load_stg_sales",
        python_callable=load_stg_sales,
    )

    load_nds = PostgresOperator(
        task_id="load_nds_from_stg",
        postgres_conn_id="postgres_dw",
        sql="ETL_NDS_from_STG.sql",      # <<< только имя файла
    )

    load_dds = PostgresOperator(
        task_id="load_dds_from_nds",
        postgres_conn_id="postgres_dw",
        sql="ETL_DDS_from_NDS.sql",      # <<< только имя файла
    )

    load_stg >> load_nds >> load_dds
