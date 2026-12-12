# Online Retail Data Platform

Data Engineering capstone project, Cohort 1, Group 23.

This project builds a small data platform for an online shop. Data is copied from a read-only operational database into a warehouse with Airbyte Cloud, cleaned and reshaped into a star schema with dbt, and then used to answer five business questions in SQL.

## 1. Architecture

```mermaid
flowchart LR
    A["Source Postgres (Supabase, read-only)"] --> B["Airbyte Cloud"]
    B --> C["Warehouse: staging schema (raw copies)"]
    C --> D["dbt (clean, model, test)"]
    D --> E["Warehouse: analytics schema (star schema)"]
    E --> F["SQL analysis queries"]
```

| Stage | What happens |
|---|---|
| Source | The shop database (schema `shop`, 7 tables) on the instructor's Supabase project. Access is read-only through the session pooler. |
| Extract and load | Airbyte Cloud copies the 7 tables into the `staging` schema of my own Supabase warehouse. |
| Transform | dbt builds staging views, a customer map, a star schema, one seed and an incremental model in the `analytics` schema. |
| Analysis | Five queries in `sql/analysis_queries.sql` run on the `analytics` tables. |

## 2. Tools and versions

| Tool | Version or detail |
|---|---|
| OS | Ubuntu Linux |
| Python | 3.12.3 |
| dbt-core | 1.12.8 |
| dbt-postgres adapter | 1.11.0 |
| Extract and load | Airbyte Cloud (Postgres source and destination connectors) |
| Warehouse | Supabase Postgres (session pooler, SSL required) |
| Version control | Git and GitHub |

Exact Python package versions are pinned in `requirements.txt`.

## 3. Repository layout

| Path | Contents |
|---|---|
| `airbyte/` | Screenshots of the Airbyte connection settings, sync history and the failure demo |
| `dbt_project/` | The dbt project: `models/staging`, `models/intermediate`, `models/marts`, `seeds`, and `profiles.yml` |
| `docs/` | `data_quality.md`, `warehouse_erd.md` and the lineage graph screenshot |
| `sql/` | Exploration queries, drill-downs and `analysis_queries.sql` |
| `requirements.txt` | Pinned Python packages |
| `.env.example` | Template of the environment variables (no real values) |

`.env`, the virtual environment folder (`dsavenv/`) and dbt's `target/` and `logs/` folders are not committed.

## 4. Setup on a new machine

**Prerequisites:** Python 3.12 with `venv`, Git, and a Postgres client (`psql`) for checking connections. The `staging` schema must already be populated by the Airbyte connection (see section 5), because dbt reads from it.

```bash
git clone https://github.com/Miacodess/DSA-Online-Retail-Data-Platform.git
cd DSA-Online-Retail-Data-Platform
python3 -m venv dsavenv
source dsavenv/bin/activate
pip install -r requirements.txt
cp .env.example .env
```

Open `.env` and fill in the values. Keep each value in quotes, with no spaces around `=`:

| Variable | Meaning |
|---|---|
| `SOURCE_DB_HOST`, `SOURCE_DB_PORT`, `SOURCE_DB_NAME`, `SOURCE_DB_USER`, `SOURCE_DB_PASSWORD` | Read-only source database (session pooler host, port 5432) |
| `WAREHOUSE_DB_HOST`, `WAREHOUSE_DB_PORT`, `WAREHOUSE_DB_NAME`, `WAREHOUSE_DB_USER`, `WAREHOUSE_DB_PASSWORD` | The warehouse (session pooler host, port 5432, user `postgres.<project-ref>`) |

Then run dbt from the project folder:

```bash
cd dbt_project
set -a; source ../.env; set +a
dbt debug --profiles-dir .
dbt seed --profiles-dir .
dbt run --profiles-dir .
dbt test --profiles-dir .
```

| Command | Expected result |
|---|---|
| `dbt debug` | `All checks passed!` |
| `dbt seed` | `status_mapping` loaded (8 rows) |
| `dbt run` | All models built, `ERROR=0` |
| `dbt test` | All tests pass |

`profiles.yml` contains no secrets. It reads the `WAREHOUSE_DB_*` variables from the environment, which is why `.env` is loaded first.

## 5. Extract and load with Airbyte

| Setting | Value |
|---|---|
| Connection | `Postgres_shop_source` to `Staging_warehouse` |
| Destination schema | `staging` (Airbyte's default destination namespace) |
| Connection security | Session pooler host, SSL mode `require` |
| Replication frequency | Manual |
| Full refresh, overwrite | `categories`, `products` (small tables) |
| Incremental, append + deduped | `customers`, `addresses`, `orders`, `order_items`, `payments` |
| Cursor field | `updated_at` |
| Primary keys | The table's ID column (`customer_id`, `address_id`, `order_id`, `order_item_id`, `payment_id`) |

**How duplicates are avoided.** Incremental tables only fetch rows whose `updated_at` is newer than the last sync. In deduped mode, a row that already exists (matched on its primary key) is replaced instead of added again, so re-running a sync never creates duplicate rows.

**Airbyte columns.** In dbt, the staging models drop Airbyte's internal columns and keep only `_airbyte_extracted_at`, renamed to `loaded_at`, so each row records when it was last pulled.

**Results of the two syncs.**

| Table | Rows after sync 1 | Rows after sync 2 | Records loaded in sync 2 |
|---|---|---|---|
| customers | 310 | 310 | 1 |
| addresses | 465 | 465 | 1 |
| categories | 8 | 8 | 8 (full refresh) |
| products | 48 | 48 | 48 (full refresh) |
| orders | 1500 | 1500 | 10 |
| order_items | 3651 | 3651 | 15 |
| payments | 1583 | 1583 | 10 |

The second sync moved only a handful of rows in the incremental tables, and the row counts did not change, so the loaded rows were updates to existing rows (or boundary rows re-read), not new duplicates. Counts after sync 1 matched the source for the tables I checked (customers 310, orders 1500, order_items 3651).

**Where to look if a sync fails.** Open the connection in Airbyte Cloud, go to the Timeline tab, and open the failed job to read its logs. The log names the attempt (for example "Attempt 2 of 2") and says whether the failure was in the source or the destination. The Status tab shows the state of each stream. Airbyte retries a failed attempt with a growing delay (the log in my demo showed a backoff starting at 10 seconds and capped at 30 minutes) and marks the job failed once the attempt limit is reached. Repeated attempts with a wrong password can also trigger Supabase's pooler circuit breaker, so wait before retrying after fixing credentials.

**Failure demo.** After the warehouse password was changed without updating Airbyte, a sync failed with "Checking destination connection failed". The log showed Supabase's pooler blocking new connections after repeated authentication failures (a circuit breaker), and Airbyte's retry policy backed off between attempts before marking the job failed. Recovery: update the password in the Airbyte destination (and in `.env`), wait for the block to clear, then run the sync again. Enabled **Drop view with cascade** in the Airbyte destination settings so dependent views would not block object replacement during syncs. [Screenshots are in `airbyte/`.]

## 6. dbt project

| Layer | Models | Rows |
|---|---|---|
| Staging (views) | `stg_addresses`, `stg_categories`, `stg_customers`, `stg_order_items`, `stg_orders`, `stg_payments`, `stg_products` | 465, 8, 310, 3651, 1500, 1583, 48 |
| Seed | `status_mapping` (raw status to clean status) | 8 |
| Intermediate (view) | `int_customer_map` | 310 |
| Marts (tables) | `dim_customers`, `dim_products`, `dim_dates`, `fct_order_items` | 300, 48, 365, 3651 |
| Incremental table | `fct_payments` | 1583 |

**Incremental model.** `fct_payments` is incremental with `payment_id` as its unique key. A full refresh built all 1583 rows, and a following normal run inserted 0 rows because nothing was newer.

**Tests.** Defined in `models/marts/_marts.yml` and `models/staging/_staging.yml`: `unique` and `not_null` on dimension keys, `unique` on fact IDs, `relationships` from the fact table to each dimension, and `accepted_values` on the cleaned order status. Run `dbt test` to execute them. Tests that would fail on data I deliberately kept (for example `not_null` on `email` or `transaction_ref`) are not used.

**Lineage.** A screenshot of the lineage graph is in `docs/`.

## 7. Data model

**Grain of the fact table:** one row per order line, meaning one product bought in one order, identified by `order_item_id`.

| Table | Role |
|---|---|
| `fct_order_items` | Fact: quantity, unit price, discount and the computed `line_amount` |
| `dim_customers` | Dimension: one row per real customer (300) |
| `dim_products` | Dimension: products with their category name (48) |
| `dim_dates` | Dimension: one row per day of 2026 (365) |
| `fct_payments` | Second fact: one row per payment |

Warehouse ERD (also saved in `docs/warehouse_erd.md`):

```mermaid
erDiagram
    dim_customers ||--o{ fct_order_items : "customer_key"
    dim_products ||--o{ fct_order_items : "product_key"
    dim_dates ||--o{ fct_order_items : "order_date_key"
    fct_order_items }o..o{ fct_payments : "shares order_id"

    dim_customers {
        string customer_key PK
        int customer_id
        string first_name
        string last_name
        string email
        string phone
        date signup_date
        boolean is_active
    }

    dim_products {
        string product_key PK
        int product_id
        string sku
        string product_name
        string category_name
        numeric unit_price
        numeric cost_price
        boolean is_active
    }

    dim_dates {
        int date_key PK
        date full_date
        int year
        int month
        string month_name
        int day
        string day_of_week
        boolean is_weekend
    }

    fct_order_items {
        int order_item_id PK
        int order_id
        string customer_key FK
        string product_key FK
        int order_date_key FK
        string order_status
        int quantity
        numeric unit_price
        numeric discount_pct
        numeric line_amount
        boolean has_invalid_quantity
        boolean is_future_dated
    }

    fct_payments {
        int payment_id PK
        int order_id
        string payment_method
        string payment_status
        numeric amount
        timestamp paid_at
        string transaction_ref
        boolean is_placeholder_ref
        timestamp created_at
        timestamp updated_at
    }
```

`fct_order_items` and `fct_payments` are linked through `order_id` only, so that relationship is logical and no key is enforced. Order-level totals are deliberately not stored on order lines, because summing them would count each order once per line.

## 8. Data quality

A full report is in `docs/data_quality.md`. The main findings:

| Finding | Handling |
|---|---|
| 10 customers entered twice (20 rows), splitting 79 orders across two IDs each | Copies are mapped to the original by lowercased email, so `dim_customers` has 300 people and the copies' orders point to the originals |
| 137 orders with the status written as `Completed` or `COMPLETE` | A `status_mapping` seed maps every spelling to one of six clean statuses |
| 15 orders with a total of 0 and no items, 1 negative total, 5 items with quantity -1, 6 orders dated in the future | Rows kept and flagged, and excluded from the analysis queries where relevant |
| 85 pending payments with no reference, and one placeholder reference shared by 7 payments | Kept; the placeholder is flagged |
| `postal_code` empty in all 465 addresses | Column dropped in `stg_addresses` |

## 9. Analysis queries

`sql/analysis_queries.sql` answers five questions on the `analytics` tables:

1. Monthly revenue and the change from the previous month
2. Top 5 products by revenue in each category
3. Customer lifetime value and tier (thirds)
4. Payment success rate by payment method
5. New versus returning customers each month

Definitions used: revenue excludes cancelled and refunded orders, future-dated orders and lines with an invalid quantity. The payment success rate is successful payments divided by successful plus failed (pending excluded). Customer tiers are the top, middle and bottom third by lifetime value.

## 10. Assumptions and limitations

- The database session time zone is UTC, so order dates are cast to dates in UTC.
- The future-dated flag is evaluated when dbt runs, so it changes after the dates pass.
- Duplicate customers are detected by matching email, so duplicates with a different or missing email would not be merged.
- `fct_payments` is linked to `fct_order_items` by `order_id` only, with no enforced key.
- Replication is manual, and the Airbyte trial is time-limited.
