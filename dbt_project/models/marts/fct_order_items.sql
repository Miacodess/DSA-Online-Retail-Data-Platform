with items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

customer_map as (
    select * from {{ ref('int_customer_map') }}
)

select
    i.order_item_id,
    i.order_id,
    md5(cast(m.master_customer_id as text)) as customer_key,
    md5(cast(i.product_id as text)) as product_key,
    to_char(o.order_date::date, 'YYYYMMDD')::int as order_date_key,
    o.status as order_status,
    i.quantity,
    i.unit_price,
    i.discount_pct,
    i.quantity * i.unit_price * (1 - i.discount_pct/100) as line_amount,
    i.has_invalid_quantity,
    o.is_future_dated
from items i
join orders o on i.order_id = o.order_id
join customer_map m on o.customer_id = m.customer_id