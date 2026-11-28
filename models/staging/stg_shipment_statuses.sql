with source as (
    select * from {{ source('courier_landing', 'shipment_statuses') }}
),

renamed as (
    select
        cast(status_id as int64) as status_id,
        trim(cast(status_name as string)) as status_name,
        trim(cast(description as string)) as description,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed