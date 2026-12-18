-- Buổi 4

-- TODO: Xác định grain trước khi viết DDL.

-- GRAIN: one row per order_item (1 dòng fact = 1 sản phẩm trong 1 đơn hàng).
-- Vì sao: để tính revenue theo product/category/ngày mà không double-count khi JOIN.

-- TODO: Tạo dim_date, dim_customer, dim_product, dim_payment_method, dim_order_status.
CREATE TABLE IF NOT EXISTS core.dim_date (
  date_key INTEGER PRIMARY KEY,  -- YYYYMMDD
  full_date DATE NOT NULL,
  day_of_week INTEGER, 
  day_name VARCHAR(10),
  month INTEGER,
  month_name VARCHAR(10),
  quarter INTEGER,
  year INTEGER,
  week_of_year INTEGER
);
-- dim_customer: lấy từ OLTP customers; SCD Type 1 ở task chính (Type 2 là bonus 2.1)
CREATE TABLE IF NOT EXISTS core.dim_customer (
  customer_key SERIAL PRIMARY KEY,
  customer_id VARCHAR(12) UNIQUE NOT NULL,
  full_name VARCHAR(150),
  email VARCHAR(100),
  start_date DATE,
  end_date DATE,
  is_current BOOLEAN DEFAULT TRUE
);
-- dim_product: lấy từ OLTP products + categories (giữ category_name ngay trong dim để khỏi JOIN thêm)
CREATE TABLE IF NOT EXISTS core.dim_product (
  product_key SERIAL PRIMARY KEY,
  product_id VARCHAR(12) UNIQUE NOT NULL,
  product_name VARCHAR(200),
  category_name VARCHAR(100),
  price NUMERIC(12,2),
  start_date DATE,
  end_date DATE,
  is_current BOOLEAN DEFAULT TRUE
);
-- dim_payment_method (skeleton yêu cầu — solution cũ thiếu)
CREATE TABLE IF NOT EXISTS core.dim_payment_method (
  payment_method_key SERIAL PRIMARY KEY,
  payment_method VARCHAR(50) UNIQUE NOT NULL
);
-- dim_order_status (skeleton yêu cầu — solution cũ ghi nhầm dim_status)
CREATE TABLE IF NOT EXISTS core.dim_order_status (
  order_status_key SERIAL PRIMARY KEY,
  order_status VARCHAR(20) UNIQUE NOT NULL
);
CREATE TABLE IF NOT EXISTS core.fact_sales (
  sale_key SERIAL PRIMARY KEY,
  order_id VARCHAR(12) NOT NULL,  -- degenerate dimension
  date_key INTEGER NOT NULL REFERENCES dim_date(date_key),
  customer_key INTEGER REFERENCES dim_customer(customer_key),
  product_key INTEGER REFERENCES dim_product(product_key),
  payment_method_key INTEGER REFERENCES dim_payment_method(payment_method_key),
  order_status_key INTEGER REFERENCES dim_order_status(order_status_key),
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  unit_price NUMERIC(12,2) NOT NULL,
  revenue NUMERIC(12,2) NOT NULL,
  discount NUMERIC(12,2) DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW()
);

-- TODO: Tạo fact_sales và script load.
INSERT INTO core.dim_date (date_key, full_date, day_of_week, day_name, month, month_name, quarter, year, week_of_year)
SELECT 
  EXTRACT(YEAR FROM d)::INT * 10000 + EXTRACT(MONTH FROM d)::INT * 100 + EXTRACT(DAY FROM d)::INT as date_key,
  d,
  EXTRACT(DOW FROM d),
  TO_CHAR(d, 'Day'),
  EXTRACT(MONTH FROM d),
  TO_CHAR(d, 'Month'),
  EXTRACT(QUARTER FROM d),
  EXTRACT(YEAR FROM d),
  EXTRACT(WEEK FROM d)
FROM generate_series('2024-01-01'::DATE, '2028-12-31'::DATE, '1 day'::INTERVAL) d;

INSERT INTO core.dim_customer (customer_id, full_name, email, start_date)
SELECT customer_id, full_name, email, CURRENT_DATE
FROM core.customers;

INSERT INTO core.dim_product (product_id, product_name, category_name, price, start_date)
SELECT p.product_id, p.product_name , c.category_name , p.unit_price, CURRENT_DATE
FROM core.products p LEFT JOIN core.categories c ON p.category_id = c.category_id
ON CONFLICT (product_id) DO NOTHING;

INSERT INTO core.dim_payment_method (payment_method)
SELECT DISTINCT payment_method FROM core.payments WHERE payment_method IS NOT NULL
ON CONFLICT (payment_method) DO NOTHING;

INSERT INTO core.dim_order_status (order_status)
SELECT DISTINCT status FROM core.orders WHERE status IS NOT NULL
ON CONFLICT (order_status) DO NOTHING;

INSERT INTO core.fact_sales (order_id, date_key, customer_key, product_key, payment_method_key, order_status_key, quantity, unit_price, revenue, discount)
SELECT
  o.order_id,
  EXTRACT(YEAR FROM o.order_date)::INT * 10000 + EXTRACT(MONTH FROM o.order_date)::INT * 100 + EXTRACT(DAY FROM o.order_date)::INT as date_key,
  dc.customer_key,
  dp.product_key,
  dpm.payment_method_key,
  dos.order_status_key,
  oi.quantity,
  oi.unit_price,
  oi.quantity * oi.unit_price as revenue,
  oi.discount_amount as discount
FROM core.order_items oi
JOIN core.orders o ON oi.order_id = o.order_id
JOIN core.dim_customer dc ON o.customer_id = dc.customer_id AND dc.is_current = TRUE
JOIN core.dim_product dp ON oi.product_id = dp.product_id AND dp.is_current = TRUE
LEFT JOIN core.payments pay ON pay.order_id = o.order_id
LEFT JOIN core.dim_payment_method dpm ON dpm.payment_method = pay.payment_method
LEFT JOIN core.dim_order_status dos ON dos.order_status = o.status;

-- TODO: Viết 5 query đối soát OLTP ↔ Data Mart.

-- KPI1 (mart only)
SELECT
  d.year,
  d.month_name,
  SUM(f.revenue) as monthly_revenue
FROM core.fact_sales f
JOIN core.dim_date d ON f.date_key = d.date_key
GROUP BY d.year, d.month, d.month_name
ORDER BY d.year, d.month;
-- KPI2
SELECT
  p.category_name,
  SUM(f.revenue) as category_revenue
FROM core.fact_sales f
JOIN core.dim_product p ON f.product_key = p.product_key
GROUP BY p.category_name;
-- KPI3
SELECT
  p.product_name,
  SUM(f.quantity) as total_quantity,
  SUM(f.revenue) as total_revenue
FROM core.fact_sales f
JOIN core.dim_product p ON f.product_key = p.product_key
GROUP BY p.product_name
ORDER BY total_revenue DESC
LIMIT 10;
-- KPI4
SELECT SUM(revenue) / COUNT(DISTINCT order_id) as avg_order_value FROM fact_sales;
-- KPI5
SELECT s.order_status, COUNT(DISTINCT f.customer_key) as customers
FROM core.fact_sales f JOIN core.dim_order_status s ON f.order_status_key = s.order_status_key
GROUP BY s.order_status;
-- Ghi chú answers_04.md: mart hiện không có region nên thay bằng count by status.

