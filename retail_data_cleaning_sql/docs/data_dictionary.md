# Data dictionary

## Source tables

| Table | Grain | Key fields |
|---|---|---|
| `raw_customers` | One imported customer row | `row_id`, `customer_ref` |
| `raw_products` | One imported product row | `row_id`, `product_ref` |
| `raw_orders` | One imported order row | `row_id`, `order_ref`, `customer_ref` |
| `raw_order_items` | One product line on an order | `row_id`, `order_ref`, `product_ref` |
| `raw_payments` | One payment record | `row_id`, `payment_ref`, `order_ref` |
| `raw_shipments` | One shipment record | `row_id`, `shipment_ref`, `order_ref` |
| `raw_returns` | One return record | `row_id`, `return_ref`, `order_ref`, `product_ref` |
| `raw_support_tickets` | One support ticket | `row_id`, `ticket_ref`, `customer_ref`, `order_ref` |

## Clean tables

| Table | Primary key | Foreign keys | Grain |
|---|---|---|---|
| `customers_clean` | `customer_id` | — | One customer business reference |
| `products_clean` | `product_id` | — | One product business reference |
| `orders_clean` | `order_id` | `customer_id` → customers | One order |
| `order_items_clean` | `order_item_id` | `order_id` → orders; `product_id` → products | One order-product line |
| `payments_clean` | `payment_id` | `order_id` → orders | One payment |
| `shipments_clean` | `shipment_id` | `order_id` → orders | One shipment |
| `returns_clean` | `return_id` | `order_id` → orders; `product_id` → products | One returned product record |
| `support_tickets_clean` | `ticket_id` | `customer_id` → customers; nullable `order_id` → orders | One support ticket |

Every clean table also includes `source_row_id`, which identifies the originating row in the corresponding raw table. Business references are retained for traceability and are unique in their clean table.

## Relationship cardinality

- One customer can place many orders.
- One customer can submit many support tickets.
- One order can contain many order items, payments, shipments, returns and support tickets.
- One product can appear in many order items and returns.
- Orders and products have a many-to-many business relationship resolved by `order_items_clean`.

## Reporting views

| View | Purpose |
|---|---|
| `vw_customer_summary` | Customer-level order, revenue and support metrics |
| `vw_product_performance` | Units sold, sales, returns and unit return rate |
| `vw_monthly_sales` | Monthly order revenue and order counts |
| `vw_order_reconciliation` | Order totals compared with item and payment totals |
| `vw_rejected_*` | Raw records not loaded into the matching clean table |
