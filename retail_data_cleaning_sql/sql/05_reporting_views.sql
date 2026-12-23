-- Select the project database
USE retail_analytics_lab;

-- Create the vw_customer_summary view
CREATE OR REPLACE VIEW vw_customer_summary AS
WITH order_totals AS (
    SELECT customer_id, COUNT(*) AS order_count, SUM(order_total) AS lifetime_revenue, AVG(order_total) AS average_order_value, MAX(order_date) AS most_recent_order
    FROM orders_clean
    GROUP BY customer_id
), ticket_totals AS (
    SELECT customer_id, COUNT(*) AS ticket_count, AVG(satisfaction_score) AS average_satisfaction
    FROM support_tickets_clean
    GROUP BY customer_id
)
SELECT c.customer_id, c.customer_ref, CONCAT_WS(' ', c.first_name, c.last_name) AS customer_name, c.email, c.city, c.state, c.loyalty_tier,
       COALESCE(o.order_count,0) AS order_count, COALESCE(o.lifetime_revenue,0) AS lifetime_revenue, o.average_order_value, o.most_recent_order,
       COALESCE(t.ticket_count,0) AS ticket_count, t.average_satisfaction
FROM customers_clean c
LEFT JOIN order_totals o ON o.customer_id = c.customer_id
LEFT JOIN ticket_totals t ON t.customer_id = c.customer_id;

-- Create the vw_product_performance view
CREATE OR REPLACE VIEW vw_product_performance AS
WITH item_totals AS (
    SELECT product_id, SUM(quantity) AS units_sold, SUM(line_total) AS sales_revenue, COUNT(DISTINCT order_id) AS orders_with_product
    FROM order_items_clean
    GROUP BY product_id
), return_totals AS (
    SELECT product_id, SUM(quantity) AS units_returned, SUM(refund_amount) AS refunds
    FROM returns_clean
    GROUP BY product_id
)
SELECT p.product_id, p.product_ref, p.product_name, p.category, p.unit_price, p.unit_cost,
       COALESCE(i.units_sold,0) AS units_sold, COALESCE(i.sales_revenue,0) AS sales_revenue,
       COALESCE(i.orders_with_product,0) AS orders_with_product, COALESCE(r.units_returned,0) AS units_returned,
       COALESCE(r.refunds,0) AS refunds,
       CASE WHEN COALESCE(i.units_sold,0) = 0 THEN 0 ELSE ROUND(COALESCE(r.units_returned,0) / i.units_sold,4) END AS unit_return_rate
FROM products_clean p
LEFT JOIN item_totals i ON i.product_id = p.product_id
LEFT JOIN return_totals r ON r.product_id = p.product_id;

-- Create the vw_monthly_sales view
CREATE OR REPLACE VIEW vw_monthly_sales AS
SELECT DATE_FORMAT(order_date, '%Y-%m-01') AS sales_month, COUNT(*) AS order_count,
       SUM(order_total) AS gross_order_revenue, AVG(order_total) AS average_order_value
FROM orders_clean
GROUP BY DATE_FORMAT(order_date, '%Y-%m-01');

-- Create the vw_order_reconciliation view
CREATE OR REPLACE VIEW vw_order_reconciliation AS
WITH item_totals AS (
    SELECT order_id, SUM(line_total) AS item_total
    FROM order_items_clean
    GROUP BY order_id
), payment_totals AS (
    SELECT order_id, SUM(amount) AS payment_total
    FROM payments_clean
    GROUP BY order_id
)
SELECT o.order_ref, o.order_total, i.item_total, p.payment_total,
       o.order_total - COALESCE(i.item_total,0) AS order_to_items_difference,
       o.order_total - COALESCE(p.payment_total,0) AS order_to_payments_difference
FROM orders_clean o
LEFT JOIN item_totals i ON i.order_id = o.order_id
LEFT JOIN payment_totals p ON p.order_id = o.order_id;

-- Calculate the requested ranking or comparison
WITH ranked_customers AS (
    SELECT customer_id, customer_ref, lifetime_revenue,
           DENSE_RANK() OVER (ORDER BY lifetime_revenue DESC) AS revenue_rank,
           NTILE(4) OVER (ORDER BY lifetime_revenue DESC) AS revenue_quartile
    FROM vw_customer_summary
)
SELECT *
FROM ranked_customers
ORDER BY revenue_rank, customer_ref;

-- Calculate the requested ranking or comparison
WITH monthly AS (
    SELECT STR_TO_DATE(sales_month, '%Y-%m-%d') AS sales_month, gross_order_revenue
    FROM vw_monthly_sales
)
SELECT sales_month, gross_order_revenue,
       LAG(gross_order_revenue) OVER (ORDER BY sales_month) AS prior_month_revenue,
       gross_order_revenue - LAG(gross_order_revenue) OVER (ORDER BY sales_month) AS month_over_month_change,
       SUM(gross_order_revenue) OVER (ORDER BY sales_month ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_revenue
FROM monthly
ORDER BY sales_month;

-- Run the validation query
SELECT c.customer_ref, c.customer_name, c.order_count, c.lifetime_revenue,
       RANK() OVER (PARTITION BY c.loyalty_tier ORDER BY c.lifetime_revenue DESC) AS tier_revenue_rank
FROM vw_customer_summary c
ORDER BY c.loyalty_tier, tier_revenue_rank;

-- Remove the previous procedure definition
DROP PROCEDURE IF EXISTS sp_customer_order_history;

-- Look up a customer's order history
DELIMITER $$
CREATE PROCEDURE sp_customer_order_history(IN p_customer_ref VARCHAR(50))
BEGIN
    SELECT c.customer_ref, CONCAT_WS(' ',c.first_name,c.last_name) AS customer_name,
           o.order_ref, o.order_date, o.order_status, o.order_total
    FROM customers_clean c
    LEFT JOIN orders_clean o ON o.customer_id = c.customer_id
    WHERE c.customer_ref = p_customer_ref
    ORDER BY o.order_date DESC, o.order_ref;
END$$

DELIMITER ;
