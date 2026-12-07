Retail Data Platform
Project Overview

This project builds an end-to-end data platform for an online retail company.

The source system is a PostgreSQL database hosted on Supabase. Data is extracted from the transactional database, loaded into a warehouse staging layer, and transformed using dbt into a star schema optimized for analytics and reporting.
Architecture

Source PostgreSQL Database (shop schema)
        ↓
Extract & Load Process
        ↓
Warehouse Staging Layer
        ↓
dbt Transformations
        ↓
Analytics Star Schema
        ↓
Business Reporting & Analysis

Warehouse ERD

See: docs/warehouse_erd.md
Warehouse Model
Fact Table

    fact_order_items

Dimension Tables

    dim_customer
    dim_product
    dim_date

Grain

One row in fact_order_items represents a single product sold within an order.
Design Decision

The analytics layer uses a star schema to simplify reporting and improve performance.

Customer attributes are stored in a dedicated customer dimension, while product information is maintained in a product dimension. The fact table captures order-item transactions, enabling detailed analysis of revenue, profit, customer behavior, and product performance.
Technology Stack

    PostgreSQL
    Python
    Pandas
    SQLAlchemy
    dbt
    Git/GitHub

Running the Project
1. Activate Virtual Environment

source .venv/bin/activate

2. Run the Data Pipeline

python src/main.py

3. Run dbt Models

dbt run

4. Run dbt Tests

dbt test

5. Generate dbt Documentation

dbt docs generate
dbt docs serve

Repository Structure

retail-data-platform/
├── README.md
├── docs/
│   └── warehouse_erd.md
├── sql/
│   └── analysis_queries.sql
├── src/
│   ├── extract.py
│   ├── load.py
│   └── main.py
├── dbt_project/
│   ├── models/
│   ├── seeds/
│   └── tests/
└── logs/

SQL Analysis

Business analysis queries are located in:

sql/analysis_queries.sql

The analysis covers:

    Monthly revenue trends
    Top products by category
    Customer lifetime value (CLV)
    Payment success rates
    New vs returning customers

