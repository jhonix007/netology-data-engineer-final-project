"""
Все проверки смотрят только на последние загруженные данные через view v_stg_sales_last_batch:

CREATE OR REPLACE VIEW v_stg_sales_last_batch AS
SELECT *
FROM stg_sales
WHERE load_dttm = (SELECT MAX(load_dttm) FROM stg_sales);

"""

-- DQ1: дубликаты Invoice ID в последнем батче
SELECT
    'DQ1_DUP_INVOICE' AS check_code,
    COUNT(*)          AS duplicated_invoices
FROM (
    SELECT invoice_id
    FROM v_stg_sales_last_batch
    GROUP BY invoice_id
    HAVING COUNT(*) > 1
) d;


-- DQ2: пропуски в критичных полях
SELECT
    'DQ2_NULLS' AS check_code,
    SUM(CASE WHEN invoice_id IS NULL THEN 1 ELSE 0 END) AS null_invoice_id,
    SUM(CASE WHEN branch     IS NULL THEN 1 ELSE 0 END) AS null_branch,
    SUM(CASE WHEN city       IS NULL THEN 1 ELSE 0 END) AS null_city,
    SUM(CASE WHEN total      IS NULL THEN 1 ELSE 0 END) AS null_total,
    SUM(CASE WHEN cogs       IS NULL THEN 1 ELSE 0 END) AS null_cogs,
    SUM(CASE WHEN sale_date  IS NULL THEN 1 ELSE 0 END) AS null_sale_date,
    SUM(CASE WHEN sale_time  IS NULL THEN 1 ELSE 0 END) AS null_sale_time
FROM v_stg_sales_last_batch;

-- DQ3: несогласованные суммы (total != cogs + tax_5)
SELECT
    'DQ3_TOTAL_VS_COGS_TAX' AS check_code,
    COUNT(*) AS rows_failed
FROM v_stg_sales_last_batch
WHERE ABS(total - (cogs + tax_5)) > 0.01;



-- DQ4: рейтинг вне диапазона 0..10
SELECT
    'DQ4_RATING_RANGE' AS check_code,
    COUNT(*) AS rows_failed
FROM v_stg_sales_last_batch
WHERE rating < 0 OR rating > 10 OR rating IS NULL;


-- DQ6: проверка диапазона дат
SELECT
    'DQ6_DATE_RANGE' AS check_code,
    MIN(sale_date)   AS min_date,
    MAX(sale_date)   AS max_date
FROM v_stg_sales_last_batch;
