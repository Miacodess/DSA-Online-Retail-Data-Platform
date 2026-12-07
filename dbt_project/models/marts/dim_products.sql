with products as (
    select * from {{ ref('stg_products') }}
),

categories as (
    select * from {{ ref('stg_categories') }}
)

select
    md5(cast(p.product_id as text)) as product_key,
    p.product_id,
    p.sku,
    p.product_name,
    c.category_name,
    p.unit_price,
    p.cost_price,
    p.is_active
from products p
left join categories c on p.category_id = c.category_id