-- Select the project database
USE retail_analytics_lab;

-- Check the raw data for quality issues
SELECT 'raw_customers' AS table_name, COUNT(*) AS row_count FROM raw_customers
UNION ALL SELECT 'raw_products', COUNT(*) FROM raw_products
UNION ALL SELECT 'raw_orders', COUNT(*) FROM raw_orders
UNION ALL SELECT 'raw_order_items', COUNT(*) FROM raw_order_items
UNION ALL SELECT 'raw_payments', COUNT(*) FROM raw_payments
UNION ALL SELECT 'raw_shipments', COUNT(*) FROM raw_shipments
UNION ALL SELECT 'raw_returns', COUNT(*) FROM raw_returns
UNION ALL SELECT 'raw_support_tickets', COUNT(*) FROM raw_support_tickets;

-- Check the raw data for quality issues
SELECT customer_ref, COUNT(*) AS records
FROM raw_customers
WHERE NULLIF(TRIM(customer_ref), '') IS NOT NULL
GROUP BY customer_ref
HAVING COUNT(*) > 1
ORDER BY records DESC, customer_ref;

-- Check the raw data for quality issues
SELECT order_ref, COUNT(*) AS records
FROM raw_orders
WHERE NULLIF(TRIM(order_ref), '') IS NOT NULL
GROUP BY order_ref
HAVING COUNT(*) > 1
ORDER BY records DESC, order_ref;

-- Check the raw data for quality issues
SELECT product_ref, COUNT(*) AS records
FROM raw_products
WHERE NULLIF(TRIM(product_ref), '') IS NOT NULL
GROUP BY product_ref
HAVING COUNT(*) > 1
ORDER BY records DESC, product_ref;

-- Run the validation query
SELECT
    SUM(NULLIF(TRIM(customer_ref), '') IS NULL) AS missing_customer_ref,
    SUM(NULLIF(TRIM(email), '') IS NULL) AS missing_email,
    SUM(NULLIF(TRIM(state), '') IS NULL) AS missing_state,
    SUM(email IS NOT NULL AND TRIM(email) <> '' AND NOT REGEXP_LIKE(TRIM(email), '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$')) AS invalid_email,
    SUM(NULLIF(TRIM(postal_code), '') IS NOT NULL AND NOT REGEXP_LIKE(TRIM(postal_code), '^[0-9]{5}(-[0-9]{4})?$')) AS invalid_postal_code
FROM raw_customers;

-- Run the validation query
SELECT
    SUM(NULLIF(TRIM(order_ref), '') IS NULL) AS missing_order_ref,
    SUM(NULLIF(TRIM(customer_ref), '') IS NULL) AS missing_customer_ref,
    SUM(NULLIF(TRIM(order_date), '') IS NULL) AS missing_order_date,
    SUM(NULLIF(TRIM(order_total), '') IS NULL) AS missing_order_total,
    SUM(NULLIF(TRIM(order_total), '') IS NOT NULL AND NOT REGEXP_LIKE(TRIM(order_total), '^-?[0-9]+(\\.[0-9]{1,2})?$')) AS invalid_order_total
FROM raw_orders;

-- Check the raw data for quality issues
SELECT o.row_id, o.order_ref, o.customer_ref
FROM raw_orders o
LEFT JOIN raw_customers c ON TRIM(o.customer_ref) = TRIM(c.customer_ref)
WHERE NULLIF(TRIM(o.customer_ref), '') IS NOT NULL
  AND c.row_id IS NULL;

-- Check the raw data for quality issues
SELECT oi.row_id, oi.order_ref, oi.product_ref
FROM raw_order_items oi
LEFT JOIN raw_orders o ON TRIM(oi.order_ref) = TRIM(o.order_ref)
LEFT JOIN raw_products p ON TRIM(oi.product_ref) = TRIM(p.product_ref)
WHERE o.row_id IS NULL OR p.row_id IS NULL;

-- Check the raw data for quality issues
SELECT row_id, order_ref, order_date, order_total
FROM raw_orders
WHERE NULLIF(TRIM(order_date), '') IS NOT NULL
  AND (NOT REGEXP_LIKE(TRIM(order_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')
       OR STR_TO_DATE(TRIM(order_date), '%Y-%m-%d') IS NULL
       OR DATE_FORMAT(STR_TO_DATE(TRIM(order_date), '%Y-%m-%d'), '%Y-%m-%d') <> TRIM(order_date));
