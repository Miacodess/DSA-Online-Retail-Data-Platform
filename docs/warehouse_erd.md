Warehouse ERD
Grain

One row in fact_order_items represents one product sold in one order line.

One row in FCT_PAYMENTS represents a single payment transaction for an order.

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
Design Decision

The transaction database is highly normalized for operational processing. A star schema was designed to simplify reporting and improve query performance.

Customer location information is stored in the customer dimension to reduce the number of joins required for business analysis.
The fact table operates at the order-item level because it allows detailed revenue, product performance, and customer analytics.