-- === NDS: справочники ===

CREATE TABLE IF NOT EXISTS nds_city (
    city_id   SERIAL PRIMARY KEY,
    city_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS nds_branch (
    branch_id   SERIAL PRIMARY KEY,
    branch_code VARCHAR(5) UNIQUE NOT NULL,
    city_id     INT NOT NULL REFERENCES nds_city(city_id)
);

CREATE TABLE IF NOT EXISTS nds_customer_type (
    customer_type_id   SERIAL PRIMARY KEY,
    customer_type_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS nds_gender (
    gender_id   SERIAL PRIMARY KEY,
    gender_name VARCHAR(10) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS nds_product_line (
    product_line_id   SERIAL PRIMARY KEY,
    product_line_name VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS nds_payment_method (
    payment_method_id   SERIAL PRIMARY KEY,
    payment_method_name VARCHAR(50) UNIQUE NOT NULL
);

CREATE TABLE IF NOT EXISTS nds_calendar (
    calendar_id  SERIAL PRIMARY KEY,
    dt           DATE UNIQUE NOT NULL,
    day          SMALLINT,
    month        SMALLINT,
    year         SMALLINT,
    quarter      SMALLINT,
    day_of_week  SMALLINT,
    is_weekend   BOOLEAN
);

-- === NDS: факт ===

CREATE TABLE IF NOT EXISTS nds_sales (
    sales_id                BIGSERIAL PRIMARY KEY,
    invoice_id              VARCHAR(20) UNIQUE NOT NULL,
    branch_id               INT NOT NULL REFERENCES nds_branch(branch_id),
    customer_type_id        INT NOT NULL REFERENCES nds_customer_type(customer_type_id),
    gender_id               INT NOT NULL REFERENCES nds_gender(gender_id),
    product_line_id         INT NOT NULL REFERENCES nds_product_line(product_line_id),
    payment_method_id       INT NOT NULL REFERENCES nds_payment_method(payment_method_id),
    calendar_id             INT NOT NULL REFERENCES nds_calendar(calendar_id),
    sale_time               TIME NOT NULL,
    unit_price              NUMERIC(10,2),
    quantity                INT,
    tax_5                   NUMERIC(10,2),
    total                   NUMERIC(10,2),
    cogs                    NUMERIC(10,2),
    gross_margin_percentage NUMERIC(10,6),
    gross_income            NUMERIC(10,2),
    rating                  NUMERIC(3,1),
    src_system              VARCHAR(50),
    insert_dttm             TIMESTAMP DEFAULT now()
);
-- === Конец схемы NDS ===