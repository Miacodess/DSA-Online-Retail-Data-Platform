with customers as (
    select * from {{ ref('stg_customers') }}
),

customer_map as (
    select * from {{ ref('int_customer_map') }}
)

select
    md5(cast(c.customer_id as text)) as customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    c.signup_date,
    c.is_active
from customers c
join customer_map m on c.customer_id = m.customer_id
where c.customer_id = m.master_customer_id