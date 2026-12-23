# Cleaning rules

| Area | Rule | Treatment |
|---|---|---|
| Business identifiers | Empty strings and whitespace-only values | Convert to `NULL`; rows missing required identifiers are not loaded |
| Duplicates | Repeated customer, product, order, payment, shipment, return or ticket references | Keep the lowest `source_row_id` using `ROW_NUMBER` |
| Text | Leading/trailing whitespace | Trim values |
| Email | Basic email pattern | Lowercase valid values; invalid values become `NULL` |
| State | State abbreviation | Uppercase trimmed value |
| City | Inconsistent capitalization | Trim and capitalize the first character |
| Postal code | US ZIP or ZIP+4 pattern | Keep valid format; otherwise `NULL` |
| Dates | ISO `YYYY-MM-DD` | Convert valid dates to `DATE`; invalid values become `NULL` |
| Amounts | Non-negative numeric string with up to two decimals | Convert to `DECIMAL(12,2)`; invalid values become `NULL` |
| Quantity | Whole-number string | Convert to integer; non-positive values fail clean-table checks |
| Boolean flags | `1/0`, `Y/N`, `yes/no`, `true/false` | Convert to `1/0`; unknown values become `NULL` |
| Loyalty tier | Bronze, Silver, Gold, Platinum | Normalize capitalization; unknown values become `NULL` |
| Relationships | Child reference has no matching clean parent | Do not load the child record |
| Shipment dates | Delivery cannot precede ship date | Exclude invalid shipment from clean table |
| Ticket dates | Resolution cannot precede creation | Exclude invalid ticket from clean table |
| Financial totals | Order, line-item and payment totals disagree | Retain valid values and report the difference; do not silently overwrite |

## Deduplication note

The earliest raw row is retained to make the process deterministic and repeatable. In an actual business pipeline, the survivor rule should be agreed with data owners and should consider record recency, completeness, authoritative source and downstream dependencies.

## Rejected records

Rows not loaded into clean tables are still present in raw tables. The `vw_rejected_*` views identify them by comparing each raw `row_id` with `source_row_id` in the corresponding clean table. A rejected row may have failed more than one rule; inspect the raw and staging records before deciding how to resolve it.
