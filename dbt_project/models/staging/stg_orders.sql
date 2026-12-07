with source as(
    select * from {{source('staging', 'orders')}} 
),
cleaned as (
    select 
        o.order_id,o.customer_id, o.shipping_address_id,o.order_date,
        sm.clean_status as status,
        o.total_amount,
        (o.order_date > now()) as is_future_dated,
        (o.total_amount <= 0) as has_invalid_total,
        o.created_at, o.updated_at,
        o._airbyte_extracted_at as loaded_at
    from source o left join {{ref('status_mapping')}} as sm on o.status = sm.raw_status
)
select * from cleaned