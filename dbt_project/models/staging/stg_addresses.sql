with source as(
    select * from {{source('staging', 'addresses')}}
),
cleaned as (
    select 
        address_id, customer_id, address_type,
        trim(address_line) as address_line,
        trim(city) as city,
        trim(state) as state,
        trim(country) as country,
        is_default, created_at, updated_at,
        _airbyte_extracted_at as loaded_at
    from source
)
select * from cleaned