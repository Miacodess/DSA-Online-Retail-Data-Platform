with customers as (
    select customer_id, email from {{ ref('stg_customers') }}
),

keyed as (
    select
        customer_id,
        case when email is null then customer_id::text else email end as match_key
    from customers
)

select
    customer_id,
    min(customer_id) over (partition by match_key) as master_customer_id
from keyed