-- Select the project database
USE retail_analytics_lab;

-- Add an index for common lookups
CREATE INDEX ix_orders_customer_date ON orders_clean (customer_id, order_date);

-- Add an index for common lookups
CREATE INDEX ix_orders_status_date ON orders_clean (order_status, order_date);

-- Add an index for common lookups
CREATE INDEX ix_items_product_order ON order_items_clean (product_id, order_id);

-- Add an index for common lookups
CREATE INDEX ix_payments_order_date ON payments_clean (order_id, payment_date);

-- Add an index for common lookups
CREATE INDEX ix_tickets_customer_created ON support_tickets_clean (customer_id, created_at);

-- Check the query execution plan
EXPLAIN FORMAT=TREE
SELECT o.order_ref, o.order_date, o.order_total
FROM orders_clean o
JOIN customers_clean c ON c.customer_id = o.customer_id
WHERE c.customer_ref = 'C00025'
ORDER BY o.order_date DESC;

-- Check the query execution plan
EXPLAIN FORMAT=TREE
SELECT product_id, SUM(line_total) AS sales_revenue
FROM order_items_clean
GROUP BY product_id;

-- Review the available indexes
SHOW INDEX FROM orders_clean;

-- Review the available indexes
SHOW INDEX FROM order_items_clean;
