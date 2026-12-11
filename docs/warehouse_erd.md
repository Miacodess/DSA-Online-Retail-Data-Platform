Warehouse ERD
Grain

One row in fact_order_items represents one product sold in one order line.
One row in FCT_PAYMENTS represents a single payment transaction for an order. 


```mermaid
erDiagram

    DIM_CUSTOMER ||--o{ FCT_ORDER_ITEMS : purchases
    DIM_PRODUCTS ||--o{ FCT_ORDER_ITEMS : sold
    DIM_DATES ||--o{ FCT_ORDER_ITEMS : ordered_on

    FCT_ORDER_ITEMS ||--o{ FCT_PAYMENTS : order_id

    DIM_CUSTOMER {
        string customer_key PK
        bigint customer_id
        string first_name
        string last_name
        string email
        string phone
        date signup_date
        boolean is_active
    }

    DIM_PRODUCTS {
        string product_key PK
        bigint product_id
        string sku
        string product_name
        string category_name
        numeric unit_price
        numeric cost_price
        boolean is_active
    }

    DIM_DATES {
        int date_key PK
        date full_date
        int year
        int month
        string month_name
        int day
        string day_of_week
        boolean is_weekend
    }

    FCT_ORDER_ITEMS {
        bigint order_item_id PK
        bigint order_id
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

    FCT_PAYMENTS {
        bigint payment_id PK
        bigint order_id
        string payment_method
        string payment_status
        numeric amount
        timestamptz paid_at
        string transaction_ref
        boolean is_placeholder_ref
        timestamptz updated_at
    }
```
Design Decision

The transaction database is highly normalized for operational processing. A star schema was designed to simplify reporting and improve query performance.

Customer location information is stored in the customer dimension to reduce the number of joins required for business analysis.
The fact table operates at the order-item level because it allows detailed revenue, product performance, and customer analytics.