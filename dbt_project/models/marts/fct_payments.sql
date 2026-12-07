{{ config(materialized='incremental', unique_key='payment_id') }}

select
    payment_id, 
    order_id, 
    payment_method, 
    payment_status, 
    amount, 
    paid_at,
    transaction_ref,
    is_placeholder_ref,
    updated_at
from {{ ref('stg_payments') }}

{% if is_incremental() %}
where updated_at > (select max(updated_at) from {{ this }})
{% endif %}