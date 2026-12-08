with source as (
    select * from {{ source('courier_landing', 'couriers') }}
),

renamed as (
    select
        cast(courier_id as int64) as courier_id,
        trim(cast(full_name as string)) as full_name,
        lower(trim(cast(email as string))) as email,
        trim(cast(phone as string)) as phone,
        cast(branch_id as int64) as branch_id,
        trim(cast(employment_status as string)) as employment_status,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed