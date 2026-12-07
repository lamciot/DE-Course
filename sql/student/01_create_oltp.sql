-- Lab 1: tự hoàn thiện DDL theo business requirements và data contract.
-- Viết CREATE SCHEMA core, CREATE TABLE cho 6 entity, PK/FK/CHECK/UNIQUE,
-- index, và các câu SELECT kiểm chứng. Không nạp seed data ở Lab 1.

CREATE SCHEMA IF NOT EXISTS core;

-- TODO: categories
-- TODO: customers
-- TODO: products
-- TODO: orders
-- TODO: order_items
-- TODO: payments
-- TODO: indexes and verification queries

CREATE TABLE customers(
    id_num INT GENERATED ALWAYS AS IDENTITY UNIQUE,
    customer_id VARCHAR(20) GENERATED ALWAYS AS ('CUS' || LPAD(id_num::TEXT, 5, '0')) STORED PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(250) UNIQUE,
    segment VARCHAR(50),
    city VARCHAR(50),
    status VARCHAR(20),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP,
    source_system VARCHAR(50),
    CONSTRAINT chk_status CHECK (status IN ('active', 'inactive'))
);

CREATE TABLE orders(
    id_num INT GENERATED ALWAYS AS IDENTITY UNIQUE,
    order_id VARCHAR(20) GENERATED ALWAYS AS ('ORD' || LPAD(id_num::TEXT, 5, '0')) STORED PRIMARY KEY,
    customer_id VARCHAR(20),
    status VARCHAR(20),
    created_at TIMESTAMP NOT null DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    CONSTRAINT chk_status CHECK (status IN ('pending', 'confirmed','shipped','completed','cancelled')),
    CONSTRAINT chk_created_at CHECK (created_at is null or created_at <= NOW()),
    CONSTRAINT fk_customer_id FOREIGN KEY (customer_id) 
        REFERENCES customers(customer_id)
);

CREATE TABLE categories(
    id_num INT GENERATED ALWAYS AS IDENTITY UNIQUE,
    category_id VARCHAR(20) GENERATED ALWAYS AS ('CAT' || LPAD(id_num::TEXT, 2, '0')) STORED PRIMARY KEY,
    product_name VARCHAR(200),
    parent_id INT
);

CREATE TABLE products(
    id_num INT GENERATED ALWAYS AS IDENTITY UNIQUE,
    product_id VARCHAR(20) GENERATED ALWAYS AS ('PRD' || LPAD(id_num::TEXT, 5, '0')) STORED PRIMARY KEY,
    category_id VARCHAR(20),
    product_name VARCHAR(200),
    unit_price NUMERIC(12,2),
    cost_price NUMERIC(12,2),
    CONSTRAINT chk_unit_price CHECK (unit_price >= 0),
    CONSTRAINT chk_cost_price CHECK (cost_price >= 0),
    status VARCHAR(20),
    CONSTRAINT chk_status CHECK (status IN ('active', 'inactive','discontinued')),
    created_at TIMESTAMP NOT null DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    CONSTRAINT fk_category_id FOREIGN KEY (category_id) 
        REFERENCES categories(category_id)
);

CREATE TABLE orders_items(
    id_num INT GENERATED ALWAYS AS IDENTITY UNIQUE,
    order_id VARCHAR(20) GENERATED ALWAYS AS ('ITM' || LPAD(id_num::TEXT, 7, '0')) STORED PRIMARY KEY,
    product_id VARCHAR(20),
    quantity INT NOT NULL,
    unit_price NUMERIC(12,2) NOT NULL,
    discount NUMERIC(12,2) NOT NULL,
    CONSTRAINT chk_quantity CHECK (quantity > 0),
    CONSTRAINT chk_discount CHECK (discount <= unit_price * quantity),
    CONSTRAINT fk_order_id FOREIGN KEY (order_id) 
        REFERENCES orders(order_id),
    CONSTRAINT fk_product_id FOREIGN KEY (product_id) 
        REFERENCES products(product_id)
);

CREATE TABLE payments(
    id_num INT GENERATED ALWAYS AS IDENTITY UNIQUE,
    payment_id VARCHAR(20) GENERATED ALWAYS AS ('PAY' || LPAD(id_num::TEXT, 5, '0')) STORED PRIMARY KEY,
    order_id VARCHAR(20),
    payment_method VARCHAR(50),
    amount NUMERIC(12,2) NOT NULL,
    status VARCHAR(20),
    CONSTRAINT chk_status CHECK (status IN ('peding', 'success','failed','refunded')),
    CONSTRAINT chk_payment_method CHECK (status IN ('cash', 'bank_transfer','card','e_wallet')),
    CONSTRAINT chk_amount CHECK (amount >= 0),
    CONSTRAINT fk_order_id FOREIGN KEY (order_id) 
        REFERENCES orders(order_id)
);
