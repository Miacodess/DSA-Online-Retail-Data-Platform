with source as(
    select * from {{source('staging', 'products')}}
),
cleaned as (
    select 
        product_id, category_id,
        trim(sku) as sku,
        trim(product_name) as product_name,
        unit_price, cost_price, is_active, created_at, updated_at,
        _airbyte_extracted_at as loaded_at
    from source
)
select * from cleaned