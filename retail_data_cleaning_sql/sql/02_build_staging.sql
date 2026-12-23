-- Select the project database
USE retail_analytics_lab;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_support_tickets;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_returns;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_shipments;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_payments;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_order_items;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_orders;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_products;

-- Clear the previous staging or clean output
DROP TABLE IF EXISTS stg_customers;

-- Create stg_customers with its required columns
CREATE TABLE stg_customers AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(customer_ref), '') AS customer_ref,
       NULLIF(TRIM(first_name), '') AS first_name,
       NULLIF(TRIM(last_name), '') AS last_name,
       CASE WHEN REGEXP_LIKE(TRIM(email), '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$') THEN LOWER(TRIM(email)) END AS email,
       NULLIF(TRIM(phone), '') AS phone,
       NULLIF(TRIM(city), '') AS city,
       CASE WHEN REGEXP_LIKE(TRIM(state), '^[A-Za-z]{2}$') THEN UPPER(TRIM(state)) END AS state,
       CASE WHEN REGEXP_LIKE(TRIM(postal_code), '^[0-9]{5}(-[0-9]{4})?$') THEN TRIM(postal_code) END AS postal_code,
       CASE WHEN REGEXP_LIKE(TRIM(signup_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(signup_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(signup_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(signup_date) THEN STR_TO_DATE(TRIM(signup_date), '%Y-%m-%d') END AS signup_date,
       CASE WHEN REGEXP_LIKE(TRIM(birth_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(birth_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(birth_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(birth_date) THEN STR_TO_DATE(TRIM(birth_date), '%Y-%m-%d') END AS birth_date,
       CASE WHEN LOWER(TRIM(loyalty_tier)) IN ('bronze','silver','gold','platinum') THEN CONCAT(UPPER(LEFT(TRIM(loyalty_tier), 1)), LOWER(SUBSTRING(TRIM(loyalty_tier), 2))) END AS loyalty_tier,
       CASE WHEN LOWER(TRIM(marketing_opt_in)) IN ('1','y','yes','true') THEN 1 WHEN LOWER(TRIM(marketing_opt_in)) IN ('0','n','no','false') THEN 0 END AS marketing_opt_in
FROM raw_customers;

-- Standardize the staged values
UPDATE stg_customers SET city = CONCAT(UPPER(LEFT(LOWER(city), 1)), SUBSTRING(LOWER(city), 2)) WHERE city IS NOT NULL;

-- Create stg_products with its required columns
CREATE TABLE stg_products AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(product_ref), '') AS product_ref,
       NULLIF(TRIM(sku), '') AS sku,
       NULLIF(TRIM(product_name), '') AS product_name,
       NULLIF(TRIM(category), '') AS category,
       CASE WHEN REGEXP_LIKE(TRIM(unit_price), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(unit_price) AS DECIMAL(12,2)) END AS unit_price,
       CASE WHEN REGEXP_LIKE(TRIM(unit_cost), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(unit_cost) AS DECIMAL(12,2)) END AS unit_cost,
       CASE WHEN LOWER(TRIM(active_flag)) IN ('1','y','yes','true') THEN 1 WHEN LOWER(TRIM(active_flag)) IN ('0','n','no','false') THEN 0 END AS active_flag,
       CASE WHEN REGEXP_LIKE(TRIM(created_at), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(created_at), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(created_at), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(created_at) THEN STR_TO_DATE(TRIM(created_at), '%Y-%m-%d') END AS created_at
FROM raw_products;

-- Create stg_orders with its required columns
CREATE TABLE stg_orders AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(order_ref), '') AS order_ref,
       NULLIF(TRIM(customer_ref), '') AS customer_ref,
       CASE WHEN REGEXP_LIKE(TRIM(order_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(order_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(order_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(order_date) THEN STR_TO_DATE(TRIM(order_date), '%Y-%m-%d') END AS order_date,
       CASE WHEN LOWER(TRIM(order_status)) IN ('pending','processing','shipped','delivered','cancelled','returned','refunded') THEN CONCAT(UPPER(LEFT(TRIM(order_status),1)),LOWER(SUBSTRING(TRIM(order_status),2))) END AS order_status,
       NULLIF(LOWER(TRIM(sales_channel)), '') AS sales_channel,
       UPPER(NULLIF(TRIM(currency), '')) AS currency,
       CASE WHEN REGEXP_LIKE(TRIM(subtotal), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(subtotal) AS DECIMAL(12,2)) END AS subtotal,
       CASE WHEN REGEXP_LIKE(TRIM(discount_amount), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(discount_amount) AS DECIMAL(12,2)) END AS discount_amount,
       CASE WHEN REGEXP_LIKE(TRIM(tax_amount), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(tax_amount) AS DECIMAL(12,2)) END AS tax_amount,
       CASE WHEN REGEXP_LIKE(TRIM(shipping_amount), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(shipping_amount) AS DECIMAL(12,2)) END AS shipping_amount,
       CASE WHEN REGEXP_LIKE(TRIM(order_total), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(order_total) AS DECIMAL(12,2)) END AS order_total
FROM raw_orders;

-- Create stg_order_items with its required columns
CREATE TABLE stg_order_items AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(order_ref), '') AS order_ref,
       NULLIF(TRIM(product_ref), '') AS product_ref,
       CASE WHEN REGEXP_LIKE(TRIM(quantity), '^[0-9]+$') THEN CAST(TRIM(quantity) AS UNSIGNED) END AS quantity,
       CASE WHEN REGEXP_LIKE(TRIM(unit_price), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(unit_price) AS DECIMAL(12,2)) END AS unit_price,
       CASE WHEN REGEXP_LIKE(TRIM(line_discount), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(line_discount) AS DECIMAL(12,2)) END AS line_discount,
       CASE WHEN REGEXP_LIKE(TRIM(line_total), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(line_total) AS DECIMAL(12,2)) END AS line_total
FROM raw_order_items;

-- Create stg_payments with its required columns
CREATE TABLE stg_payments AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(payment_ref), '') AS payment_ref,
       NULLIF(TRIM(order_ref), '') AS order_ref,
       CASE WHEN REGEXP_LIKE(TRIM(payment_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(payment_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(payment_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(payment_date) THEN STR_TO_DATE(TRIM(payment_date), '%Y-%m-%d') END AS payment_date,
       NULLIF(LOWER(TRIM(payment_method)), '') AS payment_method,
       NULLIF(LOWER(TRIM(payment_status)), '') AS payment_status,
       CASE WHEN REGEXP_LIKE(TRIM(amount), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(amount) AS DECIMAL(12,2)) END AS amount,
       UPPER(NULLIF(TRIM(currency), '')) AS currency,
       NULLIF(TRIM(transaction_code), '') AS transaction_code
FROM raw_payments;

-- Create stg_shipments with its required columns
CREATE TABLE stg_shipments AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(shipment_ref), '') AS shipment_ref,
       NULLIF(TRIM(order_ref), '') AS order_ref,
       NULLIF(TRIM(carrier), '') AS carrier,
       CASE WHEN REGEXP_LIKE(TRIM(ship_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(ship_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(ship_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(ship_date) THEN STR_TO_DATE(TRIM(ship_date), '%Y-%m-%d') END AS ship_date,
       CASE WHEN REGEXP_LIKE(TRIM(delivery_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(delivery_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(delivery_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(delivery_date) THEN STR_TO_DATE(TRIM(delivery_date), '%Y-%m-%d') END AS delivery_date,
       NULLIF(LOWER(TRIM(shipping_status)), '') AS shipping_status,
       CASE WHEN REGEXP_LIKE(TRIM(shipping_cost), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(shipping_cost) AS DECIMAL(12,2)) END AS shipping_cost,
       NULLIF(TRIM(tracking_number), '') AS tracking_number
FROM raw_shipments;

-- Create stg_returns with its required columns
CREATE TABLE stg_returns AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(return_ref), '') AS return_ref,
       NULLIF(TRIM(order_ref), '') AS order_ref,
       NULLIF(TRIM(product_ref), '') AS product_ref,
       CASE WHEN REGEXP_LIKE(TRIM(return_date), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(return_date), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(return_date), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(return_date) THEN STR_TO_DATE(TRIM(return_date), '%Y-%m-%d') END AS return_date,
       NULLIF(LOWER(TRIM(return_reason)), '') AS return_reason,
       CASE WHEN REGEXP_LIKE(TRIM(quantity), '^[0-9]+$') THEN CAST(TRIM(quantity) AS UNSIGNED) END AS quantity,
       CASE WHEN REGEXP_LIKE(TRIM(refund_amount), '^[0-9]+(\\.[0-9]{1,2})?$') THEN CAST(TRIM(refund_amount) AS DECIMAL(12,2)) END AS refund_amount,
       NULLIF(LOWER(TRIM(return_status)), '') AS return_status
FROM raw_returns;

-- Create stg_support_tickets with its required columns
CREATE TABLE stg_support_tickets AS
SELECT row_id AS source_row_id,
       NULLIF(TRIM(ticket_ref), '') AS ticket_ref,
       NULLIF(TRIM(customer_ref), '') AS customer_ref,
       NULLIF(TRIM(order_ref), '') AS order_ref,
       CASE WHEN REGEXP_LIKE(TRIM(created_at), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(created_at), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(created_at), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(created_at) THEN STR_TO_DATE(TRIM(created_at), '%Y-%m-%d') END AS created_at,
       CASE WHEN REGEXP_LIKE(TRIM(resolved_at), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') AND STR_TO_DATE(TRIM(resolved_at), '%Y-%m-%d') IS NOT NULL AND DATE_FORMAT(STR_TO_DATE(TRIM(resolved_at), '%Y-%m-%d'), '%Y-%m-%d') = TRIM(resolved_at) THEN STR_TO_DATE(TRIM(resolved_at), '%Y-%m-%d') END AS resolved_at,
       NULLIF(LOWER(TRIM(channel)), '') AS channel,
       NULLIF(LOWER(TRIM(issue_type)), '') AS issue_type,
       NULLIF(LOWER(TRIM(priority)), '') AS priority,
       NULLIF(LOWER(TRIM(ticket_status)), '') AS ticket_status,
       CASE WHEN REGEXP_LIKE(TRIM(satisfaction_score), '^[0-9]+$') AND CAST(TRIM(satisfaction_score) AS UNSIGNED) BETWEEN 1 AND 5 THEN CAST(TRIM(satisfaction_score) AS UNSIGNED) END AS satisfaction_score
FROM raw_support_tickets;
