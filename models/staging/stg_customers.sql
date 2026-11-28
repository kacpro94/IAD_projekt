with source as (
    select * from {{ source('courier_landing', 'customers') }}
),

renamed as (
    select
        cast(customer_id as int64) as customer_id,
        trim(cast(full_name as string)) as full_name,
        lower(trim(cast(email as string))) as email,
        trim(cast(phone as string)) as phone,
        trim(cast(city as string)) as city,
        trim(cast(address as string)) as address,
        upper(trim(cast(region_code as string))) as region_code,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed