-- Select the project database
USE retail_analytics_lab;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS support_tickets_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS returns_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS shipments_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS payments_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS order_items_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS orders_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS products_clean;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS customers_clean;

-- Create customers_clean with its required columns
CREATE TABLE customers_clean (
    customer_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL,
    customer_ref VARCHAR(50) NOT NULL UNIQUE,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(255),
    phone VARCHAR(50),
    city VARCHAR(100),
    state CHAR(2),
    postal_code VARCHAR(10),
    signup_date DATE,
    birth_date DATE,
    loyalty_tier ENUM('Bronze','Silver','Gold','Platinum'),
    marketing_opt_in TINYINT,
    CONSTRAINT uq_customers_source_row UNIQUE (source_row_id),
    CONSTRAINT chk_customers_marketing CHECK (marketing_opt_in IN (0,1) OR marketing_opt_in IS NULL)
) ENGINE=InnoDB;

-- Create products_clean with its required columns
CREATE TABLE products_clean (
    product_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    product_ref VARCHAR(50) NOT NULL UNIQUE,
    sku VARCHAR(50),
    product_name VARCHAR(255),
    category VARCHAR(100),
    unit_price DECIMAL(12,2) NOT NULL,
    unit_cost DECIMAL(12,2) NOT NULL,
    active_flag TINYINT,
    created_at DATE,
    CONSTRAINT chk_products_price CHECK (unit_price >= 0 OR unit_price IS NULL),
    CONSTRAINT chk_products_cost CHECK (unit_cost >= 0 OR unit_cost IS NULL),
    CONSTRAINT chk_products_active CHECK (active_flag IN (0,1) OR active_flag IS NULL)
) ENGINE=InnoDB;

-- Create orders_clean with its required columns
CREATE TABLE orders_clean (
    order_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    order_ref VARCHAR(50) NOT NULL UNIQUE,
    customer_id BIGINT NOT NULL,
    order_date DATE NOT NULL,
    order_status VARCHAR(30),
    sales_channel VARCHAR(50),
    currency CHAR(3),
    subtotal DECIMAL(12,2) NOT NULL,
    discount_amount DECIMAL(12,2) NOT NULL,
    tax_amount DECIMAL(12,2) NOT NULL,
    shipping_amount DECIMAL(12,2) NOT NULL,
    order_total DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customers_clean(customer_id),
    CONSTRAINT chk_orders_amounts CHECK (subtotal >= 0 AND discount_amount >= 0 AND tax_amount >= 0 AND shipping_amount >= 0 AND order_total >= 0)
) ENGINE=InnoDB;

-- Create order_items_clean with its required columns
CREATE TABLE order_items_clean (
    order_item_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    line_discount DECIMAL(12,2) NOT NULL,
    line_total DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders_clean(order_id),
    CONSTRAINT fk_items_product FOREIGN KEY (product_id) REFERENCES products_clean(product_id),
    CONSTRAINT chk_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_items_amounts CHECK (unit_price >= 0 AND line_discount >= 0 AND line_total >= 0)
) ENGINE=InnoDB;

-- Create payments_clean with its required columns
CREATE TABLE payments_clean (
    payment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    payment_ref VARCHAR(50) NOT NULL UNIQUE,
    order_id BIGINT NOT NULL,
    payment_date DATE,
    payment_method VARCHAR(50),
    payment_status VARCHAR(30),
    amount DECIMAL(12,2) NOT NULL,
    currency CHAR(3),
    transaction_code VARCHAR(100),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES orders_clean(order_id),
    CONSTRAINT chk_payments_amount CHECK (amount >= 0)
) ENGINE=InnoDB;

-- Create shipments_clean with its required columns
CREATE TABLE shipments_clean (
    shipment_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    shipment_ref VARCHAR(50) NOT NULL UNIQUE,
    order_id BIGINT NOT NULL,
    carrier VARCHAR(100),
    ship_date DATE,
    delivery_date DATE,
    shipping_status VARCHAR(30),
    shipping_cost DECIMAL(12,2),
    tracking_number VARCHAR(100),
    CONSTRAINT fk_shipments_order FOREIGN KEY (order_id) REFERENCES orders_clean(order_id),
    CONSTRAINT chk_shipments_cost CHECK (shipping_cost >= 0 OR shipping_cost IS NULL),
    CONSTRAINT chk_shipments_dates CHECK (delivery_date >= ship_date OR delivery_date IS NULL OR ship_date IS NULL)
) ENGINE=InnoDB;

-- Create returns_clean with its required columns
CREATE TABLE returns_clean (
    return_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    return_ref VARCHAR(50) NOT NULL UNIQUE,
    order_id BIGINT NOT NULL,
    product_id BIGINT NOT NULL,
    return_date DATE,
    return_reason VARCHAR(100),
    quantity INT NOT NULL,
    refund_amount DECIMAL(12,2),
    return_status VARCHAR(30),
    CONSTRAINT fk_returns_order FOREIGN KEY (order_id) REFERENCES orders_clean(order_id),
    CONSTRAINT fk_returns_product FOREIGN KEY (product_id) REFERENCES products_clean(product_id),
    CONSTRAINT chk_returns_quantity CHECK (quantity > 0),
    CONSTRAINT chk_returns_refund CHECK (refund_amount >= 0 OR refund_amount IS NULL)
) ENGINE=InnoDB;

-- Create support_tickets_clean with its required columns
CREATE TABLE support_tickets_clean (
    ticket_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    source_row_id BIGINT NOT NULL UNIQUE,
    ticket_ref VARCHAR(50) NOT NULL UNIQUE,
    customer_id BIGINT NOT NULL,
    order_id BIGINT,
    created_at DATE,
    resolved_at DATE,
    channel VARCHAR(50),
    issue_type VARCHAR(100),
    priority VARCHAR(30),
    ticket_status VARCHAR(30),
    satisfaction_score TINYINT,
    CONSTRAINT fk_tickets_customer FOREIGN KEY (customer_id) REFERENCES customers_clean(customer_id),
    CONSTRAINT fk_tickets_order FOREIGN KEY (order_id) REFERENCES orders_clean(order_id),
    CONSTRAINT chk_tickets_score CHECK (satisfaction_score BETWEEN 1 AND 5 OR satisfaction_score IS NULL),
    CONSTRAINT chk_tickets_dates CHECK (resolved_at >= created_at OR resolved_at IS NULL OR created_at IS NULL)
) ENGINE=InnoDB;

-- Load valid records into customers_clean
INSERT INTO customers_clean (source_row_id, customer_ref, first_name, last_name, email, phone, city, state, postal_code, signup_date, birth_date, loyalty_tier, marketing_opt_in)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY customer_ref ORDER BY source_row_id) AS rn
    FROM stg_customers s
    WHERE customer_ref IS NOT NULL
)
SELECT source_row_id, customer_ref, first_name, last_name, email, phone, city, state, postal_code, signup_date, birth_date, loyalty_tier, marketing_opt_in
FROM ranked
WHERE rn = 1;

-- Load valid records into products_clean
INSERT INTO products_clean (source_row_id, product_ref, sku, product_name, category, unit_price, unit_cost, active_flag, created_at)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY product_ref ORDER BY source_row_id) AS rn
    FROM stg_products s
    WHERE product_ref IS NOT NULL
)
SELECT source_row_id, product_ref, sku, product_name, category, unit_price, unit_cost, active_flag, created_at
FROM ranked
WHERE rn = 1 AND unit_price IS NOT NULL AND unit_cost IS NOT NULL;

-- Load valid records into orders_clean
INSERT INTO orders_clean (source_row_id, order_ref, customer_id, order_date, order_status, sales_channel, currency, subtotal, discount_amount, tax_amount, shipping_amount, order_total)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY order_ref ORDER BY source_row_id) AS rn
    FROM stg_orders s
    WHERE order_ref IS NOT NULL
)
SELECT r.source_row_id, r.order_ref, c.customer_id, r.order_date, r.order_status, r.sales_channel, r.currency, r.subtotal, r.discount_amount, r.tax_amount, r.shipping_amount, r.order_total
FROM ranked r
JOIN customers_clean c ON c.customer_ref = r.customer_ref
WHERE r.rn = 1 AND r.order_date IS NOT NULL AND r.order_total IS NOT NULL
  AND r.subtotal IS NOT NULL AND r.discount_amount IS NOT NULL AND r.tax_amount IS NOT NULL AND r.shipping_amount IS NOT NULL;

-- Load valid records into order_items_clean
INSERT INTO order_items_clean (source_row_id, order_id, product_id, quantity, unit_price, line_discount, line_total)
SELECT i.source_row_id, o.order_id, p.product_id, i.quantity, i.unit_price, COALESCE(i.line_discount,0), i.line_total
FROM stg_order_items i
JOIN orders_clean o ON o.order_ref = i.order_ref
JOIN products_clean p ON p.product_ref = i.product_ref
WHERE i.quantity > 0 AND i.unit_price IS NOT NULL AND i.line_total IS NOT NULL
  AND i.unit_price >= 0 AND COALESCE(i.line_discount,0) >= 0 AND i.line_total >= 0;

-- Load valid records into payments_clean
INSERT INTO payments_clean (source_row_id, payment_ref, order_id, payment_date, payment_method, payment_status, amount, currency, transaction_code)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY payment_ref ORDER BY source_row_id) AS rn
    FROM stg_payments s
    WHERE payment_ref IS NOT NULL
)
SELECT r.source_row_id, r.payment_ref, o.order_id, r.payment_date, r.payment_method, r.payment_status, r.amount, r.currency, r.transaction_code
FROM ranked r
JOIN orders_clean o ON o.order_ref = r.order_ref
WHERE r.rn = 1 AND r.amount IS NOT NULL AND r.amount >= 0;

-- Load valid records into shipments_clean
INSERT INTO shipments_clean (source_row_id, shipment_ref, order_id, carrier, ship_date, delivery_date, shipping_status, shipping_cost, tracking_number)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY shipment_ref ORDER BY source_row_id) AS rn
    FROM stg_shipments s
    WHERE shipment_ref IS NOT NULL
)
SELECT r.source_row_id, r.shipment_ref, o.order_id, r.carrier, r.ship_date, r.delivery_date, r.shipping_status, r.shipping_cost, r.tracking_number
FROM ranked r
JOIN orders_clean o ON o.order_ref = r.order_ref
WHERE r.rn = 1 AND (r.delivery_date IS NULL OR r.ship_date IS NULL OR r.delivery_date >= r.ship_date)
  AND (r.shipping_cost IS NULL OR r.shipping_cost >= 0);

-- Load valid records into returns_clean
INSERT INTO returns_clean (source_row_id, return_ref, order_id, product_id, return_date, return_reason, quantity, refund_amount, return_status)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY return_ref ORDER BY source_row_id) AS rn
    FROM stg_returns s
    WHERE return_ref IS NOT NULL
)
SELECT r.source_row_id, r.return_ref, o.order_id, p.product_id, r.return_date, r.return_reason, r.quantity, r.refund_amount, r.return_status
FROM ranked r
JOIN orders_clean o ON o.order_ref = r.order_ref
JOIN products_clean p ON p.product_ref = r.product_ref
WHERE r.rn = 1 AND r.quantity > 0 AND (r.refund_amount IS NULL OR r.refund_amount >= 0);

-- Load valid records into support_tickets_clean
INSERT INTO support_tickets_clean (source_row_id, ticket_ref, customer_id, order_id, created_at, resolved_at, channel, issue_type, priority, ticket_status, satisfaction_score)
WITH ranked AS (
    SELECT s.*, ROW_NUMBER() OVER (PARTITION BY ticket_ref ORDER BY source_row_id) AS rn
    FROM stg_support_tickets s
    WHERE ticket_ref IS NOT NULL
)
SELECT r.source_row_id, r.ticket_ref, c.customer_id, o.order_id, r.created_at, r.resolved_at, r.channel, r.issue_type, r.priority, r.ticket_status, r.satisfaction_score
FROM ranked r
JOIN customers_clean c ON c.customer_ref = r.customer_ref
LEFT JOIN orders_clean o ON o.order_ref = r.order_ref
WHERE r.rn = 1 AND (r.resolved_at IS NULL OR r.created_at IS NULL OR r.resolved_at >= r.created_at);
