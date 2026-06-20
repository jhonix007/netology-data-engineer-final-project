-- используем только последний батч из STG
-- уже существует view v_stg_sales_last_batch

-- 1. заполнение справочников

INSERT INTO nds_city (city_name)
SELECT DISTINCT s.city
FROM v_stg_sales_last_batch s
LEFT JOIN nds_city c ON c.city_name = s.city
WHERE c.city_id IS NULL;

INSERT INTO nds_branch (branch_code, city_id)
SELECT DISTINCT s.branch, c.city_id
FROM v_stg_sales_last_batch s
JOIN nds_city c ON c.city_name = s.city
LEFT JOIN nds_branch b
  ON b.branch_code = s.branch
WHERE b.branch_id IS NULL;

INSERT INTO nds_customer_type (customer_type_name)
SELECT DISTINCT s.customer_type
FROM v_stg_sales_last_batch s
LEFT JOIN nds_customer_type ct
  ON ct.customer_type_name = s.customer_type
WHERE ct.customer_type_id IS NULL;

INSERT INTO nds_gender (gender_name)
SELECT DISTINCT s.gender
FROM v_stg_sales_last_batch s
LEFT JOIN nds_gender g
  ON g.gender_name = s.gender
WHERE g.gender_id IS NULL;

INSERT INTO nds_product_line (product_line_name)
SELECT DISTINCT s.product_line
FROM v_stg_sales_last_batch s
LEFT JOIN nds_product_line pl
  ON pl.product_line_name = s.product_line
WHERE pl.product_line_id IS NULL;

INSERT INTO nds_payment_method (payment_method_name)
SELECT DISTINCT s.payment
FROM v_stg_sales_last_batch s
LEFT JOIN nds_payment_method pm
  ON pm.payment_method_name = s.payment
WHERE pm.payment_method_id IS NULL;

-- 2. календарь

INSERT INTO nds_calendar (dt, day, month, year, quarter, day_of_week, is_weekend)
SELECT
    d::date AS dt,
    EXTRACT(DAY    FROM d)::INT,
    EXTRACT(MONTH  FROM d)::INT,
    EXTRACT(YEAR   FROM d)::INT,
    EXTRACT(QUARTER FROM d)::INT,
    EXTRACT(DOW    FROM d)::INT,
    CASE WHEN EXTRACT(DOW FROM d) IN (0,6) THEN TRUE ELSE FALSE END
FROM generate_series(
         (SELECT MIN(sale_date) FROM v_stg_sales_last_batch),
         (SELECT MAX(sale_date) FROM v_stg_sales_last_batch),
         interval '1 day'
     ) AS d
LEFT JOIN nds_calendar c ON c.dt = d::date
WHERE c.calendar_id IS NULL;

-- 3. факт nds_sales (только новые invoice_id из последнего батча)

INSERT INTO nds_sales (
    invoice_id,
    branch_id,
    customer_type_id,
    gender_id,
    product_line_id,
    payment_method_id,
    calendar_id,
    sale_time,
    unit_price,
    quantity,
    tax_5,
    total,
    cogs,
    gross_margin_percentage,
    gross_income,
    rating,
    src_system
)
SELECT
    s.invoice_id,
    b.branch_id,
    ct.customer_type_id,
    g.gender_id,
    pl.product_line_id,
    pm.payment_method_id,
    c.calendar_id,
    s.sale_time,
    s.unit_price,
    s.quantity,
    s.tax_5,
    s.total,
    s.cogs,
    s.gross_margin_percentage,
    s.gross_income,
    s.rating,
    'CSV_sales'
FROM v_stg_sales_last_batch s
JOIN nds_branch b          ON b.branch_code = s.branch
JOIN nds_city ci           ON ci.city_id = b.city_id AND ci.city_name = s.city
JOIN nds_customer_type ct  ON ct.customer_type_name = s.customer_type
JOIN nds_gender g          ON g.gender_name = s.gender
JOIN nds_product_line pl   ON pl.product_line_name = s.product_line
JOIN nds_payment_method pm ON pm.payment_method_name = s.payment
JOIN nds_calendar c        ON c.dt = s.sale_date
LEFT JOIN nds_sales ns     ON ns.invoice_id = s.invoice_id
WHERE ns.sales_id IS NULL;   -- чтобы не задвоить при повторной прогрузке
-- === Конец ETL в NDS ===
