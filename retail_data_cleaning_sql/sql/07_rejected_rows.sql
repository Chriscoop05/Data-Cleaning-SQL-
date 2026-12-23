-- Select the project database
USE retail_analytics_lab;

-- Create the vw_rejected_customers view
CREATE OR REPLACE VIEW vw_rejected_customers AS
SELECT r.*
FROM raw_customers r
LEFT JOIN customers_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_products view
CREATE OR REPLACE VIEW vw_rejected_products AS
SELECT r.*
FROM raw_products r
LEFT JOIN products_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_orders view
CREATE OR REPLACE VIEW vw_rejected_orders AS
SELECT r.*
FROM raw_orders r
LEFT JOIN orders_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_order_items view
CREATE OR REPLACE VIEW vw_rejected_order_items AS
SELECT r.*
FROM raw_order_items r
LEFT JOIN order_items_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_payments view
CREATE OR REPLACE VIEW vw_rejected_payments AS
SELECT r.*
FROM raw_payments r
LEFT JOIN payments_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_shipments view
CREATE OR REPLACE VIEW vw_rejected_shipments AS
SELECT r.*
FROM raw_shipments r
LEFT JOIN shipments_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_returns view
CREATE OR REPLACE VIEW vw_rejected_returns AS
SELECT r.*
FROM raw_returns r
LEFT JOIN returns_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Create the vw_rejected_support_tickets view
CREATE OR REPLACE VIEW vw_rejected_support_tickets AS
SELECT r.*
FROM raw_support_tickets r
LEFT JOIN support_tickets_clean c ON c.source_row_id = r.row_id
WHERE c.source_row_id IS NULL;

-- Review the reporting output
SELECT 'customers' AS entity, COUNT(*) AS rejected_rows FROM vw_rejected_customers
UNION ALL SELECT 'products', COUNT(*) FROM vw_rejected_products
UNION ALL SELECT 'orders', COUNT(*) FROM vw_rejected_orders
UNION ALL SELECT 'order_items', COUNT(*) FROM vw_rejected_order_items
UNION ALL SELECT 'payments', COUNT(*) FROM vw_rejected_payments
UNION ALL SELECT 'shipments', COUNT(*) FROM vw_rejected_shipments
UNION ALL SELECT 'returns', COUNT(*) FROM vw_rejected_returns
UNION ALL SELECT 'support_tickets', COUNT(*) FROM vw_rejected_support_tickets;
