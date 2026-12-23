-- Select the project database
USE retail_analytics_lab;

-- Check the raw data for quality issues
SELECT 'customers' AS entity, (SELECT COUNT(*) FROM raw_customers) AS raw_rows, (SELECT COUNT(*) FROM customers_clean) AS clean_rows, (SELECT COUNT(*) FROM raw_customers) - (SELECT COUNT(*) FROM customers_clean) AS not_loaded
UNION ALL SELECT 'products', (SELECT COUNT(*) FROM raw_products), (SELECT COUNT(*) FROM products_clean), (SELECT COUNT(*) FROM raw_products) - (SELECT COUNT(*) FROM products_clean)
UNION ALL SELECT 'orders', (SELECT COUNT(*) FROM raw_orders), (SELECT COUNT(*) FROM orders_clean), (SELECT COUNT(*) FROM raw_orders) - (SELECT COUNT(*) FROM orders_clean)
UNION ALL SELECT 'order_items', (SELECT COUNT(*) FROM raw_order_items), (SELECT COUNT(*) FROM order_items_clean), (SELECT COUNT(*) FROM raw_order_items) - (SELECT COUNT(*) FROM order_items_clean)
UNION ALL SELECT 'payments', (SELECT COUNT(*) FROM raw_payments), (SELECT COUNT(*) FROM payments_clean), (SELECT COUNT(*) FROM raw_payments) - (SELECT COUNT(*) FROM payments_clean)
UNION ALL SELECT 'shipments', (SELECT COUNT(*) FROM raw_shipments), (SELECT COUNT(*) FROM shipments_clean), (SELECT COUNT(*) FROM raw_shipments) - (SELECT COUNT(*) FROM shipments_clean)
UNION ALL SELECT 'returns', (SELECT COUNT(*) FROM raw_returns), (SELECT COUNT(*) FROM returns_clean), (SELECT COUNT(*) FROM raw_returns) - (SELECT COUNT(*) FROM returns_clean)
UNION ALL SELECT 'support_tickets', (SELECT COUNT(*) FROM raw_support_tickets), (SELECT COUNT(*) FROM support_tickets_clean), (SELECT COUNT(*) FROM raw_support_tickets) - (SELECT COUNT(*) FROM support_tickets_clean);

-- Run the validation query
SELECT customer_ref, COUNT(*) AS duplicate_count
FROM customers_clean
GROUP BY customer_ref
HAVING COUNT(*) > 1;

-- Run the validation query
SELECT order_ref, COUNT(*) AS duplicate_count
FROM orders_clean
GROUP BY order_ref
HAVING COUNT(*) > 1;

-- Run the validation query
SELECT COUNT(*) AS orders_without_customer
FROM orders_clean o
LEFT JOIN customers_clean c ON c.customer_id = o.customer_id
WHERE c.customer_id IS NULL;

-- Run the validation query
SELECT COUNT(*) AS order_items_without_order_or_product
FROM order_items_clean i
LEFT JOIN orders_clean o ON o.order_id = i.order_id
LEFT JOIN products_clean p ON p.product_id = i.product_id
WHERE o.order_id IS NULL OR p.product_id IS NULL;

-- Run the validation query
SELECT o.order_ref, o.order_total, SUM(i.line_total) AS item_total, o.order_total - SUM(i.line_total) AS difference
FROM orders_clean o
JOIN order_items_clean i ON i.order_id = o.order_id
GROUP BY o.order_id, o.order_ref, o.order_total
HAVING ABS(o.order_total - SUM(i.line_total)) > 0.01
ORDER BY ABS(o.order_total - SUM(i.line_total)) DESC;

-- Run the validation query
SELECT o.order_ref, o.order_total, SUM(p.amount) AS payment_total, o.order_total - SUM(p.amount) AS unpaid_or_overpaid
FROM orders_clean o
JOIN payments_clean p ON p.order_id = o.order_id
GROUP BY o.order_id, o.order_ref, o.order_total
HAVING ABS(o.order_total - SUM(p.amount)) > 0.01
ORDER BY ABS(o.order_total - SUM(p.amount)) DESC;

-- Run the validation query
SELECT shipment_ref, ship_date, delivery_date
FROM shipments_clean
WHERE delivery_date < ship_date;

-- Run the validation query
SELECT ticket_ref, created_at, resolved_at
FROM support_tickets_clean
WHERE resolved_at < created_at;

-- Run the validation query
SELECT COUNT(*) AS customers_missing_email FROM customers_clean WHERE email IS NULL;

-- Run the validation query
SELECT COUNT(*) AS customers_missing_state FROM customers_clean WHERE state IS NULL;

-- Run the validation query
SELECT COUNT(*) AS products_missing_price_or_cost FROM products_clean WHERE unit_price IS NULL OR unit_cost IS NULL;

-- Run the validation query
SELECT COUNT(*) AS orders_missing_financial_components
FROM orders_clean
WHERE subtotal IS NULL OR discount_amount IS NULL OR tax_amount IS NULL OR shipping_amount IS NULL OR order_total IS NULL;

-- Run the validation query
SELECT 'customers' AS table_name, COUNT(*) AS source_rows, COUNT(DISTINCT source_row_id) AS distinct_source_rows FROM customers_clean
UNION ALL SELECT 'products', COUNT(*), COUNT(DISTINCT source_row_id) FROM products_clean
UNION ALL SELECT 'orders', COUNT(*), COUNT(DISTINCT source_row_id) FROM orders_clean
UNION ALL SELECT 'order_items', COUNT(*), COUNT(DISTINCT source_row_id) FROM order_items_clean
UNION ALL SELECT 'payments', COUNT(*), COUNT(DISTINCT source_row_id) FROM payments_clean
UNION ALL SELECT 'shipments', COUNT(*), COUNT(DISTINCT source_row_id) FROM shipments_clean
UNION ALL SELECT 'returns', COUNT(*), COUNT(DISTINCT source_row_id) FROM returns_clean
UNION ALL SELECT 'support_tickets', COUNT(*), COUNT(DISTINCT source_row_id) FROM support_tickets_clean;
