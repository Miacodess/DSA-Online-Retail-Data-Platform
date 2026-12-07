with source as(
    select * from {{source('staging', 'payments')}}
),
cleaned as (
    select 
        payment_id, order_id, payment_method, payment_status, amount, paid_at,
        nullif(trim(transaction_ref) , '') as transaction_ref,
        coalesce(trim(transaction_ref) = 'TXN-DUPLICATE-REF', false) as is_placeholder_ref,
        created_at, updated_at,
        _airbyte_extracted_at as loaded_at
    from source
)
select * from cleaned