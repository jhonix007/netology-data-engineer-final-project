-- === DIMENSIONS ===

CREATE TABLE IF NOT EXISTS d_date (
    date_key    INT PRIMARY KEY,         -- YYYYMMDD
    dt          DATE UNIQUE NOT NULL,
    day         SMALLINT,
    month       SMALLINT,
    year        SMALLINT,
    quarter     SMALLINT,
    day_of_week SMALLINT,
    is_weekend  BOOLEAN
);

CREATE TABLE IF NOT EXISTS d_time (
    time_key   INT PRIMARY KEY,          -- HHMM
    tm         TIME UNIQUE NOT NULL,
    hour       SMALLINT,
    minute     SMALLINT,
    time_of_day VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS d_branch (
    branch_key  SERIAL PRIMARY KEY,
    branch_code VARCHAR(5) NOT NULL,
    city_name   VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS d_product (
    product_key       SERIAL PRIMARY KEY,
    product_line_name VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS d_customer_segment (
    customer_segment_key SERIAL PRIMARY KEY,
    customer_type_name   VARCHAR(50) NOT NULL,
    gender_name          VARCHAR(10) NOT NULL
);

CREATE TABLE IF NOT EXISTS d_payment_method (
    payment_method_key  SERIAL PRIMARY KEY,
    payment_method_name VARCHAR(50) NOT NULL
);

-- === FACT ===

CREATE TABLE IF NOT EXISTS f_sales (
    sales_key             BIGSERIAL PRIMARY KEY,
    invoice_id            VARCHAR(20) NOT NULL,

    date_key              INT NOT NULL REFERENCES d_date(date_key),
    time_key              INT NOT NULL REFERENCES d_time(time_key),
    branch_key            INT NOT NULL REFERENCES d_branch(branch_key),
    product_key           INT NOT NULL REFERENCES d_product(product_key),
    customer_segment_key  INT NOT NULL REFERENCES d_customer_segment(customer_segment_key),
    payment_method_key    INT NOT NULL REFERENCES d_payment_method(payment_method_key),

    quantity              INT,
    unit_price            NUMERIC(10,2),
    cogs                  NUMERIC(10,2),
    tax_amount            NUMERIC(10,2),
    total_amount          NUMERIC(10,2),
    gross_income          NUMERIC(10,2),
    gross_margin_percentage NUMERIC(10,6),
    rating                NUMERIC(3,1)
);

CREATE UNIQUE INDEX IF NOT EXISTS ux_f_sales_invoice_id
    ON f_sales(invoice_id);
