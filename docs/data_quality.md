Data Quality Report

Project: Online Retail Data Platform (Data Engineering Capstone, Group 23)
Status: Draft in progress, last updated 4 December 2026
Scope so far: customers explored. The other six tables are still to do.

1. How the data was examined

The seven shop tables were copied from the source database into the staging schema of the warehouse with Airbyte (first sync completed 4 December 2026). All checks below were run on the staging copy, so the source database was only read, never changed.

Load verification (source row count against staging row count):

Table	Source rows	Staging rows	Match
customers	310	310	Yes
orders	1,500	1,500	Yes
order_items	3,651	3,651	Yes
addresses, categories, payments, products	to be recorded	to be recorded	
2. Exploration progress
Table	Status
customers	Done
addresses	Not started
categories	Not started
products	Not started
orders	Not started
order_items	Not started
payments	Not started
3. Findings
3.1 customers
ID	Problem	How it was found	Rows affected	Why it matters	Proposed handling	Status
DQ-01	Duplicate customers. 10 people appear twice. The copies (IDs 301 to 310) match the originals (IDs 32 to 39, 41 and 42) on email, phone and last name. The copy has its first name in capitals and a signup date 3 days later.	Grouped by lower(email), then compared each pair side by side	20 rows (10 pairs)	Orders are split across the two IDs: originals own 46 orders and copies own 33, so 79 orders belong to 10 real people. This distorts customer lifetime value and new versus returning counts. The copies cannot simply be deleted, because their orders would become orphaned.	Merge each copy into its original, matched on lowercased email, and repoint the copy's orders to the original ID (Option B)	Decision pending (Option A or B)
DQ-02	Inconsistent email casing. Some emails contain capital letters.	email <> lower(email)	18	Exact matching treats A@x.com and a@x.com as different, which can hide duplicates.	Apply lower(trim(email)) in stg_customers, before the duplicate matching	Proposed
DQ-03	First names in all capitals.	first_name = upper(first_name)	10	Inconsistent formatting. These appear to coincide with the 10 duplicate copies (to be verified).	Standardise capitalisation in stg_customers	Proposed
DQ-04	Missing email. The values are true nulls, with no blank strings.	email is null or trim(email) = ''	15 of 310	Email cannot be used as a matching key for these customers. A not_null test on email would fail.	Keep the rows and do not add a not_null test on email. Handle them explicitly when matching duplicates.	Proposed
DQ-05	Missing phone number.	phone is null or trim(phone) = ''	12 of 310	Incomplete contact data, not incorrect data.	Keep the rows and document the gap	Proposed

Checks that found no problem (customers):

Check	Result
customer_id is unique	310 rows and 310 distinct IDs
first_name is complete	0 missing
last_name is complete	0 missing or blank
3.2 Remaining tables

To be added as each table is explored: addresses, categories, products, orders, order_items, payments.

4. Summary of decisions
Decision	Options	Chosen	Date
How to treat duplicate customers	A: keep all rows and only fix casing. B: merge copies into the original. C: delete the copies (ruled out because 33 orders would be orphaned).	Pending	
5. Notes
The exploration queries are saved separately in sql/exploration_queries.sql. The five business-question queries stay in sql/analysis_queries.sql.
The "Proposed handling" entries become final once the dbt staging models are written. At that point each one should reference the model and test that implements it.