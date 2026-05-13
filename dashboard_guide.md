-- =============================================================
-- star_schema.sql
-- Operations Intelligence Platform — Star Schema Definition
-- Creates fact and dimension tables for KPI reporting
-- =============================================================

CREATE DATABASE IF NOT EXISTS ops_intelligence;
USE ops_intelligence;

-- --------------------------------------------------------
-- DIMENSION: Date
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_date (
    date_key        INT PRIMARY KEY,          -- YYYYMMDD format
    full_date       DATE NOT NULL,
    day_of_week     TINYINT,                  -- 1=Mon ... 7=Sun
    day_name        VARCHAR(10),
    week_number     TINYINT,
    month_number    TINYINT,
    month_name      VARCHAR(10),
    quarter         TINYINT,
    year            SMALLINT,
    is_weekend      BOOLEAN,
    is_month_end    BOOLEAN
);

-- --------------------------------------------------------
-- DIMENSION: Product
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_product (
    product_key     INT AUTO_INCREMENT PRIMARY KEY,
    product_id      VARCHAR(20) NOT NULL UNIQUE,
    product_name    VARCHAR(100) NOT NULL,
    category        VARCHAR(50),
    sub_category    VARCHAR(50),
    unit_cost       DECIMAL(10,2),
    list_price      DECIMAL(10,2),
    is_active       BOOLEAN DEFAULT TRUE
);

-- --------------------------------------------------------
-- DIMENSION: Region
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_region (
    region_key      INT AUTO_INCREMENT PRIMARY KEY,
    region_id       VARCHAR(10) NOT NULL UNIQUE,
    region_name     VARCHAR(50) NOT NULL,
    country         VARCHAR(50),
    territory       VARCHAR(50),
    sales_manager   VARCHAR(100)
);

-- --------------------------------------------------------
-- DIMENSION: Cost Center
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_cost_center (
    cost_center_key     INT AUTO_INCREMENT PRIMARY KEY,
    cost_center_id      VARCHAR(20) NOT NULL UNIQUE,
    cost_center_name    VARCHAR(100) NOT NULL,
    department          VARCHAR(50),
    budget_annual       DECIMAL(15,2),
    cost_type           VARCHAR(30)           -- Fixed / Variable / Semi-Variable
);

-- --------------------------------------------------------
-- FACT: Transactions
-- Central fact table — one row per transaction line item
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS fact_transactions (
    transaction_key     BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_id      VARCHAR(30) NOT NULL,
    date_key            INT NOT NULL,
    product_key         INT NOT NULL,
    region_key          INT NOT NULL,
    cost_center_key     INT NOT NULL,
    units_sold          INT NOT NULL DEFAULT 0,
    unit_price          DECIMAL(10,2) NOT NULL,
    revenue             DECIMAL(15,2) NOT NULL,
    cogs                DECIMAL(15,2) NOT NULL,   -- Cost of Goods Sold
    gross_profit        DECIMAL(15,2) NOT NULL,
    actual_cost         DECIMAL(15,2),
    budgeted_cost       DECIMAL(15,2),
    discount_pct        DECIMAL(5,2) DEFAULT 0,
    channel             VARCHAR(30),              -- Online / Retail / Partner
    CONSTRAINT fk_date         FOREIGN KEY (date_key)         REFERENCES dim_date(date_key),
    CONSTRAINT fk_product      FOREIGN KEY (product_key)      REFERENCES dim_product(product_key),
    CONSTRAINT fk_region       FOREIGN KEY (region_key)       REFERENCES dim_region(region_key),
    CONSTRAINT fk_cost_center  FOREIGN KEY (cost_center_key)  REFERENCES dim_cost_center(cost_center_key)
);

-- Indexes for query performance
CREATE INDEX idx_fact_date         ON fact_transactions(date_key);
CREATE INDEX idx_fact_product      ON fact_transactions(product_key);
CREATE INDEX idx_fact_region       ON fact_transactions(region_key);
CREATE INDEX idx_fact_channel      ON fact_transactions(channel);
