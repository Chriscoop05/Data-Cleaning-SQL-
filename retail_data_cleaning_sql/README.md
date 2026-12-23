# Retail Data Cleaning Pipeline | MySQL

A SQL portfolio project that takes deliberately inconsistent retail source data through profiling, standardization, validation, deduplication, relational modeling and reporting. The project uses MySQL 8.0+ and a synthetic e-commerce dataset with eight source tables.

## Project goals

- Profile raw data and identify quality issues before changing it.
- Standardize text, dates, numeric values and Boolean fields.
- Resolve duplicate business identifiers with a documented, repeatable rule.
- Build typed staging tables and validated relational tables.
- Enforce primary keys, unique constraints, foreign keys and CHECK constraints.
- Preserve source records and make excluded rows available for review.
- Build reusable reporting views and demonstrate analytical SQL.
- Review indexes and query execution plans.

## Database structure

The source database is `retail_analytics_lab`.

| Source table | Main subject |
|---|---|
| `raw_customers` | Customer profile and contact details |
| `raw_products` | Product catalogue and pricing |
| `raw_orders` | Order headers and financial totals |
| `raw_order_items` | Products and quantities on each order |
| `raw_payments` | Payment transactions |
| `raw_shipments` | Shipment and delivery details |
| `raw_returns` | Returned products and refunds |
| `raw_support_tickets` | Customer support cases |

The raw tables intentionally store source values as `VARCHAR` and include missing values, inconsistent formatting, duplicate references, malformed dates and amounts, invalid flags, and broken references. The `row_id` column is a source-row primary key; business identifiers such as `customer_ref` and `order_ref` are not assumed to be unique in raw data.

## Repository layout

```text
retail_data_cleaning_sql/
|-- 00_source_setup.sql
|-- README.md
|-- LICENSE
|-- .gitignore
|-- sql/
|   |-- 01_profile_raw.sql
|   |-- 02_build_staging.sql
|   |-- 03_build_clean_tables.sql
|   |-- 04_validation_and_audit.sql
|   |-- 05_reporting_views.sql
|   |-- 06_indexes_and_query_plans.sql
|   |-- 07_rejected_rows.sql
|-- docs/
    |-- data_dictionary.md
    |-- data_model.mmd
    |-- cleaning_rules.md
```

## Run the project

Use MySQL Workbench or the MySQL command-line client. Run the scripts in this order:

1. `00_source_setup.sql`
2. `sql/01_profile_raw.sql`
3. `sql/02_build_staging.sql`
4. `sql/03_build_clean_tables.sql`
5. `sql/04_validation_and_audit.sql`
6. `sql/05_reporting_views.sql`
7. `sql/06_indexes_and_query_plans.sql`
8. `sql/07_rejected_rows.sql`

Select the `retail_analytics_lab` schema before running the numbered scripts; each script also includes `USE retail_analytics_lab`.

**Important:** `00_source_setup.sql` drops and recreates the eight `raw_` tables before loading the sample records. Run it only when you intend to reset the source dataset. The staging and clean-table scripts also rebuild their own output tables. This is a learning project, so run it in a local development schema rather than a production database.

## Pipeline design

### 1. Raw profiling

`01_profile_raw.sql` returns source row counts, duplicate business identifiers, missing and invalid customer attributes, invalid order amounts, orphaned references and malformed dates. These queries establish a baseline before cleaning.

### 2. Staging and standardization

`02_build_staging.sql` creates one staging table per source table. It trims text, standardizes case, converts valid dates and numeric strings to typed values, normalizes common Boolean representations, and converts invalid or unrecognized values to `NULL`. The raw tables are not updated.

### 3. Clean relational model

`03_build_clean_tables.sql` creates eight typed tables. Each clean table has a surrogate primary key and a `source_row_id` to trace records back to the raw source. Business references are unique in parent and transaction tables where appropriate. Foreign keys connect customers, orders, products and their child records.

Duplicate business references are resolved by retaining the earliest `source_row_id`. This is a deterministic training rule, not a claim that the earliest source record is always the correct business record. A production process should compare record completeness, source-system timestamps and business ownership before choosing a surviving record.

Records that fail required-field, conversion or relationship checks are not inserted into the clean tables. They remain in the raw tables and can be reviewed through the rejected-row views created by `07_rejected_rows.sql`.

### 4. Validation and audit

`04_validation_and_audit.sql` compares raw and clean row counts, checks uniqueness and referential integrity, checks shipment and ticket date order, and reconciles order totals against item and payment totals. Financial mismatches are reported rather than automatically overwritten. Order totals and item totals may legitimately differ because of discounts, tax, shipping or source-system business rules.

### 5. Reporting and analytical SQL

`05_reporting_views.sql` creates customer, product, monthly sales and order-reconciliation views. It also demonstrates CTEs, multi-table joins, conditional aggregation patterns, `DENSE_RANK`, `RANK`, `NTILE`, `LAG` and cumulative window calculations, plus a stored procedure for customer order history.

### 6. Query performance

`06_indexes_and_query_plans.sql` adds workload-oriented indexes and runs `EXPLAIN FORMAT=TREE` examples. Review the plan before and after adding indexes if you want to compare optimizer choices.

### 7. Rejected source rows

`07_rejected_rows.sql` creates views that expose raw rows not loaded into their matching clean tables. These are review queues, not permanent deletion or a fully classified quarantine system. Use the raw `row_id` to investigate a rejected row and decide whether to correct, map or exclude it.

## SQL skills demonstrated

- Data profiling with `COUNT`, `COUNT DISTINCT`, `GROUP BY`, `HAVING`, conditional aggregation and regular expressions.
- Data cleaning with `TRIM`, `LOWER`, `UPPER`, `CASE`, `NULLIF`, `COALESCE`, `REGEXP_LIKE`, `CAST` and `STR_TO_DATE`.
- Deduplication with `ROW_NUMBER`.
- Joins: `INNER JOIN`, `LEFT JOIN`, multi-table joins and anti-join patterns.
- CTEs and reusable views.
- Aggregations and financial reconciliation.
- Window functions: `ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`, `LAG` and running totals.
- Database design: primary keys, unique constraints, foreign keys, CHECK constraints and appropriate data types.
- Stored procedures, indexes and `EXPLAIN`.

## Important assumptions

- The sample data is synthetic and intended for SQL practice, not business reporting.
- Date parsing expects ISO `YYYY-MM-DD` strings. Invalid or non-ISO values become `NULL` in staging.
- Email and postal-code checks are basic format checks, not proof that an address or postal code exists.
- Customer and product duplicate resolution uses the earliest source row. Review this rule before applying it to real data.
- Clean orders require a valid customer, order date, order total and all four financial components. Product records require valid price and cost. Those requirements are explicit project rules and can be adjusted for a different business context.
- Support tickets require a valid customer; the order link is optional.
- The scripts are designed for a fresh run in MySQL 8.0+. MySQL CHECK constraints are enforced in modern MySQL 8.0 releases (8.0.16+).

## Example questions to answer after the pipeline

1. Which customer loyalty tier has the highest lifetime revenue?
2. Which products have the highest unit return rate?
3. Which orders have a difference between order total and payments received?
4. How does monthly revenue change compared with the prior month?
5. Which customers have the highest average order value?
6. Which source tables have the largest proportion of rows excluded from the clean model?
7. Which categories have the largest gap between unit price and unit cost?

## Author notes

This repository is structured as a reproducible SQL portfolio exercise. The source data is synthetic, all transformations are visible in SQL, and source-row identifiers are retained to support traceability. Add screenshots of the Workbench EER diagram, validation outputs and query plans after running the scripts locally.
