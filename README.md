# B103 E-commerce Database

A MySQL database for an e-commerce platform, covering customers, products, categories, orders, order items and payments. It demonstrates normalization, declarative integrity, workload-based indexing, CRUD operations, transactions and advanced analytical queries. This is a database-only project; no application UI is required by the assessment.

## Repository contents

```text
├── sql/
│   ├── 01_schema.sql          # database, tables, constraints, indexes
│   ├── 02_seed_data.sql       # deterministic synthetic sample data
│   ├── 03_queries.sql         # C01-C04, R01, Q01-Q08
│   └── 04_verification.sql    # positive checks + negative test scripts
├── diagrams/                  # ER PNG, SVG, DBML and Mermaid sources
├── results/                   # captured query output and verification evidence
├── screenshots/               # report-ready query/constraint images
├── B103_Report.docx           # project report
└── video description.mp4      # screen-recorded demonstration
```

## Requirements

- **Target:** MySQL 8.0.16 or later. Earlier 8.0 releases do not enforce `CHECK` constraints.
- **Also tested:** MariaDB 10.4.32 supplied with XAMPP on Windows.
- No application dependencies. Run the scripts in order.

## Run from scratch

Generic MySQL client (from the repository root):

```bash
mysql -u <user> -p < sql/01_schema.sql
mysql -u <user> -p < sql/02_seed_data.sql
mysql -u <user> -p < sql/03_queries.sql
mysql -u <user> -p < sql/04_verification.sql
```

Windows XAMPP (default local `root` with no password) — run in **PowerShell**:

```powershell
Get-Content sql\01_schema.sql | & "C:\xampp\mysql\bin\mysql.exe" -u root
Get-Content sql\02_seed_data.sql | & "C:\xampp\mysql\bin\mysql.exe" -u root
Get-Content sql\03_queries.sql | & "C:\xampp\mysql\bin\mysql.exe" -u root
Get-Content sql\04_verification.sql | & "C:\xampp\mysql\bin\mysql.exe" -u root
```

(Use `<` redirection only in Command Prompt or bash, not PowerShell.)

`01_schema.sql` drops and recreates the six tables, so rerunning it resets the database. Run `02_seed_data.sql` before rerunning `03_queries.sql`; the sample data uses explicit IDs.

## Query catalogue

| ID | Business purpose |
|---|---|
| C01 | Register a customer |
| C02 | Place a two-item order and decrement stock in one transaction |
| C03 | Update a product price and restock |
| C04 | Cancel an unpaid order and remove its line items |
| R01 | Retrieve an order by primary key |
| Q01 | Produce a full invoice with customer and product details |
| Q02 | Compare category revenue for paid/shipped orders |
| Q03 | Report monthly revenue from completed payments |
| Q04 | Find the top five customers by completed payments |
| Q05 | Find products that have never been ordered |
| Q06 | Find customers inactive for the dataset's last 90 days |
| Q07 | Identify non-cancelled orders with an outstanding balance |
| Q08 | List products at or below their reorder level |

## Verification evidence

- `results/04_verification.out` — T06-T10 all report `PASS`.
- `results/negative_tests.out` — duplicate email (1062), invalid FK (1452), failed CHECK constraints (3819 MySQL / 4025 MariaDB), restricted parent delete (1451).
- `results/explain.out` — Q06 uses `idx_orders_customer_date`; ignoring it changes the plan to a full table scan.
- `results/Q01_invoice_order_1.txt` … `Q08_low_stock.txt` — captured result sets.

## Report and video

**Report:** [B103_Report.docx](B103_Report.docx)  
**Video:** [OneDrive recording](https://gismauniversity-my.sharepoint.com/:v:/g/personal/shaurya_malik_gisma-student_com/IQA7iDjy7Ec_Q61Yp5en-Zq8Ado3BKbNpOyv5Rv4EuiZlMc?nav=eyJyZWZlcnJhbEluZm8iOnsicmVmZXJyYWxBcHAiOiJPbmVEcml2ZUZvckJ1c2luZXNzIiwicmVmZXJyYWxBcHBQbGF0Zm9ybSI6IldlYiIsInJlZmVycmFsTW9kZSI6InZpZXciLCJyZWZlcnJhbFZpZXciOiJNeUZpbGVzTGlua0NvcHkifX0**Video:** [video description.mp4](video%20description.mp4)e=TpkRFP) (a copy is also in the repo: [video description.mp4](video%20description.mp4))

## Academic integrity and AI disclosure

AI assistance was used within the limits of written tutor permission for planning, drafting and verification. The submitted design and code have been reviewed and are understood by the author.