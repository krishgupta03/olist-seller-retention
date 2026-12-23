-- Olist seller retention: database schema (MySQL 8)
-- 11 tables, 9 foreign keys. Structure only, no data.
-- Tables are listed so that each one comes after the tables it refers to.
-- closed_deals.seller_id has no foreign key on purpose: only 380 of the
-- 842 sellers in closed_deals ever made a sale on the marketplace.

CREATE DATABASE IF NOT EXISTS olist_ecommerce
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE olist_ecommerce;

CREATE TABLE category_translation (
  product_category_name varchar(100) NOT NULL,
  product_category_name_english varchar(100) DEFAULT NULL,
  PRIMARY KEY (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE region_state (
  state_code char(2) NOT NULL,
  state_name varchar(30) NOT NULL,
  region_name varchar(20) NOT NULL,
  PRIMARY KEY (state_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE marketing_qualified_leads (
  mql_id char(32) NOT NULL,
  first_contact_date date DEFAULT NULL,
  landing_page_id char(32) DEFAULT NULL,
  origin varchar(100) DEFAULT NULL,
  PRIMARY KEY (mql_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE orders (
  order_id char(32) NOT NULL,
  customer_id char(32) NOT NULL,
  order_status varchar(30) DEFAULT NULL,
  order_purchase_timestamp datetime DEFAULT NULL,
  order_approved_at datetime DEFAULT NULL,
  order_delivered_carrier_date datetime DEFAULT NULL,
  order_delivered_customer_date datetime DEFAULT NULL,
  order_estimated_delivery_date datetime DEFAULT NULL,
  PRIMARY KEY (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reviews (
  review_id char(32) NOT NULL,
  review_score tinyint NOT NULL,
  review_creation_date datetime NOT NULL,
  review_answer_timestamp datetime NOT NULL,
  PRIMARY KEY (review_id),
  CONSTRAINT chk_reviews_score CHECK ((review_score between 1 and 5))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE sellers (
  seller_id char(32) NOT NULL,
  seller_zip_code_prefix varchar(10) DEFAULT NULL,
  seller_city varchar(100) DEFAULT NULL,
  seller_state char(2) DEFAULT NULL,
  PRIMARY KEY (seller_id),
  KEY fk_sellers_state (seller_state),
  CONSTRAINT fk_sellers_state FOREIGN KEY (seller_state) REFERENCES region_state (state_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE products (
  product_id char(32) NOT NULL,
  product_category_name varchar(100) DEFAULT NULL,
  product_name_length int DEFAULT NULL,
  product_description_length int DEFAULT NULL,
  product_photos_qty int DEFAULT NULL,
  product_weight_g decimal(12,2) DEFAULT NULL,
  product_length_cm decimal(10,2) DEFAULT NULL,
  product_height_cm decimal(10,2) DEFAULT NULL,
  product_width_cm decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (product_id),
  KEY fk_products_category (product_category_name),
  CONSTRAINT fk_products_category FOREIGN KEY (product_category_name) REFERENCES category_translation (product_category_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE closed_deals (
  mql_id char(32) NOT NULL,
  seller_id char(32) DEFAULT NULL,
  sdr_id char(32) DEFAULT NULL,
  sr_id char(32) DEFAULT NULL,
  won_date datetime DEFAULT NULL,
  business_segment varchar(100) DEFAULT NULL,
  lead_type varchar(100) DEFAULT NULL,
  lead_behaviour_profile varchar(100) DEFAULT NULL,
  has_company tinyint(1) DEFAULT NULL,
  has_gtin tinyint(1) DEFAULT NULL,
  average_stock varchar(20) DEFAULT NULL,
  business_type varchar(100) DEFAULT NULL,
  declared_product_catalog_size int DEFAULT NULL,
  declared_monthly_revenue decimal(15,2) DEFAULT NULL,
  PRIMARY KEY (mql_id),
  CONSTRAINT fk_deals_lead FOREIGN KEY (mql_id) REFERENCES marketing_qualified_leads (mql_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE order_items (
  order_id char(32) NOT NULL,
  order_item_id int NOT NULL,
  product_id char(32) NOT NULL,
  seller_id char(32) NOT NULL,
  shipping_limit_date datetime DEFAULT NULL,
  price decimal(12,2) DEFAULT NULL,
  freight_value decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (order_id,order_item_id),
  KEY fk_items_product (product_id),
  KEY fk_items_seller (seller_id),
  CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
  CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products (product_id),
  CONSTRAINT fk_items_seller FOREIGN KEY (seller_id) REFERENCES sellers (seller_id),
  CONSTRAINT chk_freight_value CHECK ((freight_value >= 0)),
  CONSTRAINT chk_item_price CHECK ((price >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE review_orders (
  review_id char(32) NOT NULL,
  order_id char(32) NOT NULL,
  PRIMARY KEY (review_id,order_id),
  KEY fk_review_orders_order (order_id),
  CONSTRAINT fk_review_orders_order FOREIGN KEY (order_id) REFERENCES orders (order_id),
  CONSTRAINT fk_review_orders_review FOREIGN KEY (review_id) REFERENCES reviews (review_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE seller_retention_summary (
  seller_id char(32) NOT NULL,
  q1_2018_order_count int NOT NULL,
  q1_2018_sales_value_brl decimal(12,2) NOT NULL,
  q2_2018_order_count int NOT NULL,
  q2_2018_sales_value_brl decimal(12,2) NOT NULL,
  sold_in_q2_2018 tinyint NOT NULL,
  main_category varchar(100) NOT NULL,
  avg_review_score_q1 decimal(3,2) DEFAULT NULL,
  PRIMARY KEY (seller_id),
  CONSTRAINT fk_summary_seller FOREIGN KEY (seller_id) REFERENCES sellers (seller_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
