import os
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine

DB_USER = os.getenv("DB_USER", "dw_user")
DB_PASS = os.getenv("DB_PASS")
DB_HOST = os.getenv("DB_HOST", "host.docker.internal")
DB_PORT = os.getenv("DB_PORT", "5433")
DB_NAME = os.getenv("DB_NAME", "sales_dw")

if not DB_PASS:
    raise RuntimeError("Set DB_PASS environment variable before running ETL.")

# базовая папка = папка, где лежит этот скрипт
BASE_DIR = Path(__file__).resolve().parent
CSV_PATH = BASE_DIR / "sales.csv"


# создаём подключение
engine = create_engine(
    f"postgresql+psycopg2://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

# читаем CSV
df = pd.read_csv(CSV_PATH)

# переименуем колонки под stg_sales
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

# приведение типов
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

# загружаем в stg_sales
with engine.begin() as conn:
    # просто аппендим — load_dttm проставится DEFAULT now() на стороне БД
    df.to_sql("stg_sales", conn, if_exists="append", index=False)

print("Загрузка в stg_sales завершена успешно.")
