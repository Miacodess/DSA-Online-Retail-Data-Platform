with source as(
    select * from {{source('staging', 'customers')}}
),
cleaned as (
    select 
        customer_id,
        initcap(trim(first_name)) as first_name,
        initcap(trim(last_name)) as last_name,
        lower(trim(email)) as email,
        nullif (trim(phone), '') as phone,
        signup_date, is_active, created_at, updated_at,
        _airbyte_extracted_at as loaded_at
    from source
)
select * from cleaned