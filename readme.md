# NYC Citywide Payroll Data — ETL Pipeline

---

## What the Code Does

This project builds an ETL (Extract, Transform, Load) pipeline that takes the NYC Citywide Payroll CSV file and loads it into a PostgreSQL database structured for analytical reporting.

The pipeline moves data through three layers:

- The raw layer ingests the CSV exactly as it is with no changes
- The staging layer cleans, types, and standardizes the data
- The production layer loads the cleaned data into a star schema built for querying and analysis

By the end of the pipeline, 2,194,488 payroll records spanning fiscal years 2014 to 2017 are stored in a structured, queryable format across fact and dimension tables.

---

## How the Code Works

### Entry Point — main.py

Everything starts from `main.py`. It connects to the database, runs each layer in order, commits the transaction, and closes the connection.

```python
def exe():
    conn = get_postgresql_connction()
    cur = conn.cursor()

    init_raw_layer(cur)
    load_raw_layer(cur)

    init_staging_layer(cur)
    load_staging_layer(cur)

    init_production_layer(cur)
    load_production_layer(cur)

    conn.commit()
    conn.close()

if __name__ == "__main__":
    try:
        exe()
    except Exception as e:
        print(f"Error: {e}")
        raise
```

Each layer has two functions — one that runs the DDL (creates the schema and table) and one that runs the DML (loads the data). SQL is kept in separate files and read into Python using a helper function called `read_sql_files`.

---

### Layer 1 — Raw

The raw layer creates a table where every column is `VARCHAR NULL` and streams the CSV directly into it using PostgreSQL `COPY`. No transformations are applied. The table is truncated before each load so reruns do not create duplicate data.

```python
def load_raw_layer(cur):
    with open("Citywide_Payroll_Data__Fiscal_Year_.csv", "r") as file:
        next(file)  # skip header row
        cur.copy_expert(
            "COPY raw.nyc_payroll (...) FROM STDIN WITH (FORMAT CSV, NULL '', ENCODING 'UTF8')",
            file
        )
```

`COPY` is used here instead of `INSERT` because it streams the file directly into PostgreSQL and is significantly faster for large files.

---

### Layer 2 — Staging

The staging layer reads from the raw table and applies transformations before inserting into a typed staging table. The DML runs as a single `INSERT INTO ... SELECT` statement.

Key transformations applied:

- `TRIM()` removes leading and trailing whitespace from all columns
- `NULLIF(TRIM(col), '')` converts empty strings to NULL
- `REPLACE(col, '$', '')` and `REPLACE(col, ',', '')` strip dollar signs and commas from monetary columns before casting to `NUMERIC`
- `INITCAP()` standardizes name and description columns to title case
- `UPPER()` normalizes categorical columns like pay basis, leave status, and borough
- `COALESCE(work_location_borough, 'UNKNOWN')` defaults the 29 null borough values

The staging layer retains all rows. No deduplication is done here so the data remains fully traceable back to the source.

---

### Layer 3 — Production

The production layer loads data from staging into a star schema. This is where deduplication, validation, and business logic are applied.

Because the fact table load involves a `DISTINCT ON` deduplication and four JOIN operations across 2.1 million rows, it uses a temporary table strategy to avoid performance issues:

**Step 1** — Deduplicated staging rows are materialized into a temp table

```sql
CREATE TEMP TABLE temp_validated AS
SELECT DISTINCT ON (fiscal_year, last_name, first_name, agency_start_date)
    *
FROM stg.nyc_payroll
WHERE fiscal_year BETWEEN 2014 AND 2017
  AND COALESCE(base_salary, 0) >= 0
ORDER BY fiscal_year, last_name, first_name, agency_start_date, fiscal_year DESC;
```

**Step 2** — Indexes are created on the temp table before JOINs run

**Step 3** — The fact table is populated from the temp table via JOINs to each dimension

**Step 4** — The temp table is dropped

Dimensions are always loaded before the fact table because the fact table foreign keys depend on the surrogate keys generated during dimension inserts.

The load order is:

```
1. dim_employee
2. dim_agency
3. dim_location
4. dim_title
5. fact_payroll
```

---

### SQL File Structure

Each layer has its own DDL and DML files. The production layer has one SQL file per table to avoid the `cur.execute()` limitation of running only one statement at a time.

```
sql/
├── ddl/
│   ├── 01_init_raw_tables.sql
│   ├── 02_init_staging_tables.sql
│   └── 03_init_production_tables.sql
└── dml/
    ├── 01_load_raw_tables.sql
    ├── 02_load_staging_tables.sql
    └── 03_load_production/
        ├── 01_load_dim_employee.sql
        ├── 02_load_dim_agency.sql
        ├── 03_load_dim_location.sql
        ├── 04_load_dim_title.sql
        └── 05_load_fact_payroll.sql
```

---

## Why the Star Schema

The production layer is designed as a star schema — one central fact table surrounded by dimension tables. This design was chosen for three reasons.

**Analytical performance.** Grouping, filtering, and aggregating across millions of rows is faster when measures (salary, hours, pay) are separated from descriptive attributes (employee name, agency, borough, title). Queries only join what they need.

**Clarity.** Each dimension table answers a specific question — who the employee is, which agency they belong to, where they work, and what role they hold. The fact table contains only measurable values and foreign keys. This makes queries readable and maintainable.

**Avoidance of redundancy.** Without a star schema, agency names, borough names, and title descriptions would repeat across millions of fact rows. Dimension tables store each unique value once and the fact table references it by surrogate key.

The schema has four dimension tables and one fact table:

```
                 dim_employee  (who)
                      |
dim_title (role) — fact_payroll — dim_agency (which agency)
                      |
                 dim_location  (where)
```

The fact table stores one row per employee per fiscal year and contains financial measures, time measures, and derived columns including total compensation and an overtime flag.

---

## How to Run the Code

### Prerequisites

- Python 3.8 or higher
- PostgreSQL 13 or higher
- psycopg2 library

### Step 1 — Install the dependency

```bash
pip install psycopg2-binary
```

### Step 2 — Configure the database connection

Open `database.py` and update with your PostgreSQL credentials:

```python
import psycopg2

def get_postgresql_connction():
    return psycopg2.connect(
        host="localhost",
        port=5432,
        dbname="your_database",
        user="your_user",
        password="your_password"
    )
```

### Step 3 — Place the CSV file

Put the source file in the project root directory with this exact filename:
https://www.kaggle.com/datasets/new-york-city/nyc-citywide-payroll-data 

```
Citywide_Payroll_Data__Fiscal_Year_.csv
```

### Step 4 — Run the pipeline

```bash
python main.py
```

The pipeline will print progress as each layer completes:

```
Raw layer loaded successfully
Staging layer loaded successfully
dim_employee loaded successfully
dim_agency loaded successfully
dim_location loaded successfully
dim_title loaded successfully
fact_payroll loaded successfully
Production layer loaded successfully
```

### Step 5 — Run the analytical queries (optional)

Open `analysis/04_analysis_queries.sql` in pgAdmin or run it via psql:

---

### Notes

- The pipeline is safe to rerun. Raw and staging tables are truncated before each load. Production tables should also be truncated manually before rerunning to avoid duplicate surrogate key assignments.
- Do not commit `__pycache__/` to version control. Add it to `.gitignore`:

```
__pycache__/
*.pyc
```
