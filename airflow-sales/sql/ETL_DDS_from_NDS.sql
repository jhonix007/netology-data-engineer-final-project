-- 1. d_date из nds_calendar
INSERT INTO d_date (date_key, dt, day, month, year, quarter, day_of_week, is_weekend)
SELECT
    (EXTRACT(YEAR FROM c.dt)::INT * 10000 +
     EXTRACT(MONTH FROM c.dt)::INT * 100 +
     EXTRACT(DAY FROM c.dt)::INT) AS date_key,
    c.dt,
    c.day,
    c.month,
    c.year,
    c.quarter,
    c.day_of_week,
    c.is_weekend
FROM nds_calendar c
LEFT JOIN d_date d ON d.dt = c.dt
WHERE d.date_key IS NULL;

-- 2. d_time из уникальных времен в nds_sales
INSERT INTO d_time (time_key, tm, hour, minute, time_of_day)
SELECT DISTINCT
    (EXTRACT(HOUR FROM s.sale_time)::INT * 100 +
     EXTRACT(MINUTE FROM s.sale_time)::INT) AS time_key,
    date_trunc('minute', s.sale_time)::time AS tm,
    EXTRACT(HOUR FROM s.sale_time)::INT   AS hour,
    EXTRACT(MINUTE FROM s.sale_time)::INT AS minute,
    CASE
        WHEN EXTRACT(HOUR FROM s.sale_time) BETWEEN 6 AND 11 THEN 'Morning'
        WHEN EXTRACT(HOUR FROM s.sale_time) BETWEEN 12 AND 17 THEN 'Afternoon'
        WHEN EXTRACT(HOUR FROM s.sale_time) BETWEEN 18 AND 22 THEN 'Evening'
        ELSE 'Night'
    END AS time_of_day
FROM nds_sales s
LEFT JOIN d_time t
  ON t.time_key = (EXTRACT(HOUR FROM s.sale_time)::INT * 100 +
                   EXTRACT(MINUTE FROM s.sale_time)::INT)
WHERE t.time_key IS NULL;

-- 3. d_branch из nds_branch + nds_city
INSERT INTO d_branch (branch_code, city_name)
SELECT DISTINCT
    b.branch_code,
    ci.city_name
FROM nds_branch b
JOIN nds_city ci ON ci.city_id = b.city_id
LEFT JOIN d_branch db
  ON db.branch_code = b.branch_code
 AND db.city_name   = ci.city_name
WHERE db.branch_key IS NULL;

-- 4. d_product из nds_product_line
INSERT INTO d_product (product_line_name)
SELECT DISTINCT pl.product_line_name
FROM nds_product_line pl
LEFT JOIN d_product dp
  ON dp.product_line_name = pl.product_line_name
WHERE dp.product_key IS NULL;

-- 5. d_customer_segment из комбинации customer_type + gender в nds_sales
INSERT INTO d_customer_segment (customer_type_name, gender_name)
SELECT DISTINCT
    ct.customer_type_name,
    g.gender_name
FROM nds_sales s
JOIN nds_customer_type ct ON ct.customer_type_id = s.customer_type_id
JOIN nds_gender g         ON g.gender_id = s.gender_id
LEFT JOIN d_customer_segment dcs
  ON dcs.customer_type_name = ct.customer_type_name
 AND dcs.gender_name        = g.gender_name
WHERE dcs.customer_segment_key IS NULL;

-- 6. d_payment_method
INSERT INTO d_payment_method (payment_method_name)
SELECT DISTINCT pm.payment_method_name
FROM nds_payment_method pm
LEFT JOIN d_payment_method dpm
  ON dpm.payment_method_name = pm.payment_method_name
WHERE dpm.payment_method_key IS NULL;

-- 7. f_sales из nds_sales и измерений
INSERT INTO f_sales (
    invoice_id,
    date_key,
    time_key,
    branch_key,
    product_key,
    customer_segment_key,
    payment_method_key,
    quantity,
    unit_price,
    cogs,
    tax_amount,
    total_amount,
    gross_income,
    gross_margin_percentage,
    rating
)
SELECT
    s.invoice_id,

    -- date_key
    (EXTRACT(YEAR FROM cal.dt)::INT * 10000 +
     EXTRACT(MONTH FROM cal.dt)::INT * 100 +
     EXTRACT(DAY FROM cal.dt)::INT) AS date_key,

    -- time_key
    (EXTRACT(HOUR FROM s.sale_time)::INT * 100 +
     EXTRACT(MINUTE FROM s.sale_time)::INT) AS time_key,

    db.branch_key,
    dp.product_key,
    dcs.customer_segment_key,
    dpm.payment_method_key,

    s.quantity,
    s.unit_price,
    s.cogs,
    s.tax_5,
    s.total,
    s.gross_income,
    s.gross_margin_percentage,
    s.rating
FROM nds_sales s
JOIN nds_calendar cal        ON cal.calendar_id = s.calendar_id
JOIN nds_branch b            ON b.branch_id = s.branch_id
JOIN nds_city ci             ON ci.city_id = b.city_id
JOIN nds_product_line pl     ON pl.product_line_id = s.product_line_id
JOIN nds_customer_type ct    ON ct.customer_type_id = s.customer_type_id
JOIN nds_gender g            ON g.gender_id = s.gender_id
JOIN nds_payment_method pm   ON pm.payment_method_id = s.payment_method_id

JOIN d_branch db             ON db.branch_code        = b.branch_code
                             AND db.city_name         = ci.city_name
JOIN d_product dp            ON dp.product_line_name  = pl.product_line_name
JOIN d_customer_segment dcs  ON dcs.customer_type_name = ct.customer_type_name
                             AND dcs.gender_name       = g.gender_name
JOIN d_payment_method dpm    ON dpm.payment_method_name = pm.payment_method_name

LEFT JOIN f_sales fs         ON fs.invoice_id = s.invoice_id
WHERE fs.sales_key IS NULL;      -- не дублируем, если перезапускаем ETL
-- === Конец ETL в DDS ===