with source as (
    select * from {{ source('courier_landing', 'branches') }}
),

renamed as (
    select
        cast(branch_id as int64) as branch_id,
        trim(cast(branch_name as string)) as branch_name,
        trim(cast(city as string)) as city,
        trim(cast(address as string)) as address,
        upper(trim(cast(region_code as string))) as region_code,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed