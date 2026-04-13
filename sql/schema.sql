-- ============================================================
-- Olist E-Commerce Database Schema
-- Star-schema design for analytical queries
-- ============================================================

-- Dimension: Customers
CREATE TABLE IF NOT EXISTS dim_customers (
    customer_id TEXT PRIMARY KEY,
    customer_unique_id TEXT NOT NULL,
    customer_zip_code_prefix TEXT,
    customer_city TEXT,
    customer_state TEXT
);

-- Dimension: Sellers
CREATE TABLE IF NOT EXISTS dim_sellers (
    seller_id TEXT PRIMARY KEY,
    seller_zip_code_prefix TEXT,
    seller_city TEXT,
    seller_state TEXT
);

-- Dimension: Products
CREATE TABLE IF NOT EXISTS dim_products (
    product_id TEXT PRIMARY KEY,
    product_category_name TEXT,
    product_category_name_english TEXT,
    product_name_length REAL,
    product_description_length REAL,
    product_photos_qty REAL,
    product_weight_g REAL,
    product_length_cm REAL,
    product_height_cm REAL,
    product_width_cm REAL
);

-- Fact: Orders (core fact table)
CREATE TABLE IF NOT EXISTS fact_orders (
    order_id TEXT PRIMARY KEY,
    customer_id TEXT NOT NULL,
    order_status TEXT,
    order_purchase_timestamp TEXT,
    order_approved_at TEXT,
    order_delivered_carrier_date TEXT,
    order_delivered_customer_date TEXT,
    order_estimated_delivery_date TEXT,
    FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
);

-- Fact: Order Items (bridge between orders, products, sellers)
CREATE TABLE IF NOT EXISTS fact_order_items (
    order_id TEXT NOT NULL,
    order_item_id INTEGER NOT NULL,
    product_id TEXT NOT NULL,
    seller_id TEXT NOT NULL,
    shipping_limit_date TEXT,
    price REAL,
    freight_value REAL,
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES fact_orders(order_id),
    FOREIGN KEY (product_id) REFERENCES dim_products(product_id),
    FOREIGN KEY (seller_id) REFERENCES dim_sellers(seller_id)
);

-- Fact: Payments
CREATE TABLE IF NOT EXISTS fact_payments (
    order_id TEXT NOT NULL,
    payment_sequential INTEGER NOT NULL,
    payment_type TEXT,
    payment_installments INTEGER,
    payment_value REAL,
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES fact_orders(order_id)
);

-- Fact: Reviews
CREATE TABLE IF NOT EXISTS fact_reviews (
    review_id TEXT,
    order_id TEXT NOT NULL,
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TEXT,
    review_answer_timestamp TEXT,
    FOREIGN KEY (order_id) REFERENCES fact_orders(order_id)
);

-- Dimension: Geolocation (reference table)
CREATE TABLE IF NOT EXISTS dim_geolocation (
    geolocation_zip_code_prefix TEXT,
    geolocation_lat REAL,
    geolocation_lng REAL,
    geolocation_city TEXT,
    geolocation_state TEXT
);

-- ============================================================
-- Indexes for query performance
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_orders_customer ON fact_orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON fact_orders(order_status);
CREATE INDEX IF NOT EXISTS idx_orders_purchase_date ON fact_orders(order_purchase_timestamp);
CREATE INDEX IF NOT EXISTS idx_items_product ON fact_order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_items_seller ON fact_order_items(seller_id);
CREATE INDEX IF NOT EXISTS idx_payments_order ON fact_payments(order_id);
CREATE INDEX IF NOT EXISTS idx_reviews_order ON fact_reviews(order_id);
CREATE INDEX IF NOT EXISTS idx_reviews_score ON fact_reviews(review_score);
CREATE INDEX IF NOT EXISTS idx_customers_state ON dim_customers(customer_state);
CREATE INDEX IF NOT EXISTS idx_products_category ON dim_products(product_category_name_english);
