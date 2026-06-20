# Хранилище данных продаж

Учебный проект по построению DWH для продаж супермаркета: загрузка CSV в STG, преобразование в NDS, формирование DDS в формате звезды, оркестрация ETL в Apache Airflow и визуализация в Tableau.

## Состав проекта

- `data/sales.csv` - исходные данные.
- `sql/` - SQL-скрипты схем, ETL и проверок качества данных.
- `airflow-sales/` - DAG, SQL и CSV для запуска пайплайна в Airflow.
- `diagrams/` - ERD и схемы ETL.
- `tableau/` - Tableau workbook с дашбордами.
- `project.txt` - подробное описание проекта.

## Настройка подключения

Реальные параметры подключения не хранятся в Git. Создайте локальный `.env` на основе примера:

```powershell
Copy-Item .env.example .env
```

Затем укажите свой пароль и при необходимости остальные параметры:

```env
DB_USER=dw_user
DB_PASS=your_password
DB_HOST=host.docker.internal
DB_PORT=5433
DB_NAME=sales_dw
```

## Запуск Airflow

```powershell
cd airflow-sales
docker compose up
```

Airflow будет доступен на `http://localhost:8080`. В Airflow нужно настроить подключение `postgres_dw` к PostgreSQL, затем запустить DAG `sales_dw_etl`.

## Ручной запуск загрузки STG

Перед запуском задайте переменные окружения или используйте `.env` в своей среде:

```powershell
$env:DB_USER="dw_user"
$env:DB_PASS="your_password"
$env:DB_HOST="host.docker.internal"
$env:DB_PORT="5433"
$env:DB_NAME="sales_dw"
python airflow-sales/etl/etl_stg_load.py
```
