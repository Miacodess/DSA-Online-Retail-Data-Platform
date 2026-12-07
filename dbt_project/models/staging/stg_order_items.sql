with source as(
    select * from {{source('staging', 'order_items')}}
),
cleaned as (
    select 
        order_item_id, 
        order_id, 
        product_id,
        quantity, 
        unit_price, 
        discount_pct,
        (quantity <= 0) as has_invalid_quantity,
        created_at, 
        updated_at,
        _airbyte_extracted_at as loaded_at
    from source
)
select * from cleaned