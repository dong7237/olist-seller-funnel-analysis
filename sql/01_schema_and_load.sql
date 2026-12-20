-- 01. 스키마 생성과 원본 적재 (MySQL 8 / MariaDB 10.11에서 실행 확인)
-- 실행: 저장소 루트에서  mysql --local-infile=1 < sql/01_schema_and_load.sql
CREATE DATABASE IF NOT EXISTS olist_funnel DEFAULT CHARACTER SET utf8mb4;
USE olist_funnel;

DROP TABLE IF EXISTS mql, closed_deals, orders, order_items;

-- 마케팅 퍼널: 리드(MQL) 8,000건
CREATE TABLE mql (
    mql_id              CHAR(32)    NOT NULL,
    first_contact_date  DATE        NOT NULL,
    landing_page_id     CHAR(32),
    origin              VARCHAR(32),
    KEY idx_mql (mql_id)
);

-- 마케팅 퍼널: 계약이 성사된 리드 842건 (모든 행이 계약 완료)
CREATE TABLE closed_deals (
    mql_id                        CHAR(32) NOT NULL,
    seller_id                     CHAR(32),
    sdr_id                        CHAR(32),
    sr_id                         CHAR(32),
    won_date                      DATETIME,
    business_segment              VARCHAR(64),
    lead_type                     VARCHAR(32),
    lead_behaviour_profile        VARCHAR(32),
    has_company                   VARCHAR(8),
    has_gtin                      VARCHAR(8),
    average_stock                 VARCHAR(32),
    business_type                 VARCHAR(32),
    declared_product_catalog_size DECIMAL(10,1),
    declared_monthly_revenue      DECIMAL(14,1),
    KEY idx_cd_mql (mql_id),
    KEY idx_cd_seller (seller_id)
);

-- 이커머스 주문: 계약 판매자의 첫 판매 시점을 찾는 데만 사용
CREATE TABLE orders (
    order_id                 CHAR(32) NOT NULL,
    customer_id              CHAR(32),
    order_status             VARCHAR(16),
    order_purchase_timestamp DATETIME,
    KEY idx_o (order_id)
);

CREATE TABLE order_items (
    order_id      CHAR(32) NOT NULL,
    order_item_id INT,
    product_id    CHAR(32),
    seller_id     CHAR(32),
    price         DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    KEY idx_oi_order (order_id),
    KEY idx_oi_seller (seller_id)
);

LOAD DATA LOCAL INFILE 'data/raw/olist_marketing_qualified_leads_dataset.csv'
INTO TABLE mql
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(mql_id, first_contact_date, @lp, @origin)
SET landing_page_id = NULLIF(@lp, ''),
    origin          = NULLIF(TRIM(TRAILING '\r' FROM @origin), '');

LOAD DATA LOCAL INFILE 'data/raw/olist_closed_deals_dataset.csv'
INTO TABLE closed_deals
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(mql_id, @seller, @sdr, @sr, @won, @seg, @lt, @lbp, @hc, @hg, @stock, @bt, @cat, @rev)
SET seller_id = NULLIF(@seller, ''), sdr_id = NULLIF(@sdr, ''), sr_id = NULLIF(@sr, ''),
    won_date = NULLIF(@won, ''), business_segment = NULLIF(@seg, ''), lead_type = NULLIF(@lt, ''),
    lead_behaviour_profile = NULLIF(@lbp, ''), has_company = NULLIF(@hc, ''), has_gtin = NULLIF(@hg, ''),
    average_stock = NULLIF(@stock, ''), business_type = NULLIF(@bt, ''),
    declared_product_catalog_size = NULLIF(@cat, ''),
    declared_monthly_revenue = NULLIF(TRIM(TRAILING '\r' FROM @rev), '');

LOAD DATA LOCAL INFILE 'data/raw/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, customer_id, order_status, @ts, @d1, @d2, @d3, @d4)
SET order_purchase_timestamp = NULLIF(@ts, '');

LOAD DATA LOCAL INFILE 'data/raw/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES
(order_id, order_item_id, product_id, seller_id, @ship, price, @fr)
SET freight_value = NULLIF(TRIM(TRAILING '\r' FROM @fr), '');
