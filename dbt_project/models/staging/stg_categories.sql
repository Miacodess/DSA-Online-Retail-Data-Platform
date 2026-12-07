with source as(
    select * from {{source('staging', 'categories')}}
),
cleaned as (
    select 
        category_id,
        trim(category_name) as category_name,
        trim(description) as description,
        updated_at, 
        _airbyte_extracted_at as loaded_at
    from source
)
select * from cleaned