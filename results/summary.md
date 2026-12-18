# Verification summary

Generated on 2026-12-18 against MariaDB 10.4.32 (XAMPP). Target deployment: MySQL 8.0.16+.

## Pipeline

`01_schema.sql` → `02_seed_data.sql` → `03_queries.sql` → `04_verification.sql`: **all exit code 0**.

| Check | Result |
|---|---|
| T06 no orphan order items | PASS |
| T07 order transaction and non-negative stock | PASS |
| T08 order 1 hand total = 1,018.99 | PASS |
| T09 payment detail = monthly total | PASS |
| T10 expected row counts | PASS |
| T01 duplicate email | Rejected: 1062 |
| T02 invalid category FK | Rejected: 1452 |
| T03 zero quantity | Rejected: CHECK `chk_items_quantity` (4025 MariaDB; 3819 MySQL) |
| T04 negative price | Rejected: CHECK `chk_products_price` (4025 MariaDB; 3819 MySQL) |
| T05 delete used category | Rejected: 1451 |

## Headline query results

- Q01: order 1 = Laptop 999.00 + Wireless Mouse 19.99 = **1,018.99**.
- Q02: Electronics leads category revenue at **3,390.95**; all six categories exceed the HAVING threshold of 100.
- Q03: completed-payment revenue **5,116.20** across 2026-08 to 2026-11 (31 + 1,763.86 + 1,808.90 + 1,512.44).
- Q04: Aisha Khan leads with **2,096.99**; five customers returned.
- Q05: product **20 — Board Game** has never been ordered.
- Q06: customer **15 — Omar Farouk** is inactive relative to the dataset's last 90 days; customer 16 is the new C01 test account with no order.
- Q07: order **30** has balance **27.49**; C02's pending order 31 has balance **1,038.98** before payment.
- Q08: Board Game (2), Teddy Bear (3), Building Blocks (4) are at/below reorder level.
- C04: after cancellation, order 30 is absent and its two line items are gone.

See the individual `.txt` files and `03_queries.out` / `04_verification.out` for complete output.