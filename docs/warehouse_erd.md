Warehouse ERD
Grain

One row in fact_order_items represents one product sold in one order line.

erDiagram

    DIM_CUSTOMER ||--o{ FACT_ORDER_ITEMS : purchases
    DIM_PRODUCT ||--o{ FACT_ORDER_ITEMS : sold
    DIM_DATE ||--o{ FACT_ORDER_ITEMS : ordered_on

    DIM_CUSTOMER {
        int customer_key PK
        bigint customer_id NK
        string first_name
        string last_name
        string email
        string city
        string state
        string country
        boolean is_active
        date signup_date
    }

    DIM_PRODUCT {
        int product_key PK
        bigint product_id NK
        string sku
        string product_name
        string category_name
        numeric unit_price
        numeric cost_price
        boolean is_active
    }

    DIM_DATE {
        int date_key PK
        date full_date
        int day
        int month
        int year
        string month_name
        int quarter
    }

    FACT_ORDER_ITEMS {
        bigint order_item_id PK
        bigint order_id
        int customer_key FK
        int product_key FK
        int date_key FK
        int quantity
        numeric unit_price
        numeric discount_pct
        numeric gross_revenue
        numeric net_revenue
        numeric profit
    }

Design Decision

The transaction database is highly normalized for operational processing. A star schema was designed to simplify reporting and improve query performance.

Customer location information is stored in the customer dimension to reduce the number of joins required for business analysis.
The fact table operates at the order-item level because it allows detailed revenue, product performance, and customer analytics.