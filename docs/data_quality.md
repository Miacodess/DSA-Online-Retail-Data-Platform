# Data Quality Report and Project Record (facts sheet)

## 1. Findings so far

| ID    | Table       | What was found                                              | How it was found                          | Rows | Handling         |
|-------|-------------|-------------------------------------------------------------|-------------------------------------------|------|------------------|
| DQ-01 | customers   | 10 customers entered twice (IDs 301-310 copy 32-39, 41, 42) | group by lower(email), compared the pairs | 20   | [decide: A or B] |
| DQ-02 | customers   | Emails containing capital letters                           | email <> lower(email)                     | 18   | [decide]         |
| DQ-03 | customers   | First names in all capitals                                 | first_name = upper(first_name)            | 10   | [decide]         |
| DQ-04 | customers   | Missing email (all true nulls)                              | null and blank test                       | 15   | [decide]         |
| DQ-05 | customers   | Missing phone                                               | null and blank test                       | 12   | [decide]         |
| DQ-06 | addresses   | postal_code empty for every row (all null)                  | count(postal_code) = 0                    | 465  | [decide]         |
| DQ-07 | orders      | Total of 0, no items, status completed or shipped           | left join to order_items                  | 15   | [decide]         |
| DQ-08 | orders      | Negative total (-5500) on order 300, matches its -1 item    | total against sum of items                | 1    | [decide]         |
| DQ-09 | order_items | Quantity of -1 (items 742, 1491, 2224, 2961, 3689)          | quantity <= 0                             | 5    | [decide]         |
| DQ-10 | orders      | Order dates in the future, all 13 Dec 2026 04:26:23         | order_date > now()                        | 6    | [decide]         |
| DQ-11 | orders      | Status written as completed, Completed and COMPLETE         | group by status                           | 137  | [decide]         |
| DQ-12 | payments    | Pending payments with no reference and no paid_at           | null test, group by status                | 85   | [decide]         |
| DQ-13 | payments    | One reference shared by 7 payments on 7 different orders    | group by ref, having count > 1            | 7    | [decide]         |

**Patterns noticed (a judgement, not a fact):** several problems fall at regular intervals (every 250th order is future-dated, every 300th order has a -1 item, every 100th order from 13 has a zero total). Order 1500 appears in both DQ-09 and DQ-10.

## 2. Checks that found no problem

| Area                       | Result                                                             |
|----------------------------|--------------------------------------------------------------------|
| IDs unique in all 7 tables | total rows equal distinct IDs in every table                       |
| products                   | no missing or repeated SKU, no zero prices, cost never above price |
| categories                 | 8 rows, no missing or repeated names                               |
| Foreign keys               | 0 orphans across 7 relationships                                   |
| order_items.discount_pct   | range 0 to 15, stored as percentages                               |
| payments text              | payment_status and payment_method show no casing variants          |
| addresses text             | address_type, country, state, city show no casing variants         |

## 3. Load verification

| Table       | Source    | Staging after sync 1 | Staging after sync 2 | Loaded in sync 2  |
|-------------|-----------|----------------------|----------------------|-------------------|
| customers   | 310       | 310                  | 310                  | 1                 |
| addresses   | to record | 465                  | 465                  | 1                 |
| categories  | to record | 8                    | 8                    | 8 (full refresh)  |
| products    | to record | 48                   | 48                   | 48 (full refresh) |
| orders      | 1500      | 1500                 | 1500                 | 10                |
| order_items | 3651      | 3651                 | 3651                 | 15                |
| payments    | to record | 1583                 | 1583                 | 10                |

Counts did not change after sync 2, so the rows loaded were updates to existing rows, or boundary rows re-read. To confirm: check `_airbyte_extracted_at` in staging.

## 4. Process log

| Date    | Step                                                            | Result                                                 |
|---------|-----------------------------------------------------------------|--------------------------------------------------------|
| 4 Dec   | GitHub repo, .gitignore, .env.example, pinned requirements      | Done                                                   |
| 4 Dec   | Own Supabase warehouse with staging and analytics schemas       | Done                                                   |
| 4 Dec   | Airbyte source, destination and connection (manual frequency)   | Done                                                   |
| 4 Dec   | First sync                                                      | 7 tables in staging, counts match source where checked |
| 5-6 Dec | Exploration: profiling, orphan checks, text checks, drill-downs | 13 findings (section 1)                                |
| 6 Dec   | Second sync                                                     | Small loads on incremental tables, counts unchanged    |
| 6 Dec   | Fact table grain chosen                                         | One row per order line                                 |

## 5. Decisions and open items

| Item                                                                                        | Status                         |
|---------------------------------------------------------------------------------------------|--------------------------------|
| Fact grain                                                                                  | Chosen: one row per order line |
| Duplicate customers (A keep all, B merge, C delete: ruled out, 33 orders would be orphaned) | Open                           |
| Handling for each finding in section 1                                                      | Open                           |
| Airbyte failure demo and recovery                                                           | Not done                       |
| dbt: sources, staging, marts, tests, seed, incremental model                                | Not started                    |
