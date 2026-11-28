with source as (
    select * from {{ source('courier_landing', 'shipment_events') }}
),

renamed as (
    select
        cast(event_id as int64) as event_id,
        cast(shipment_id as int64) as shipment_id,
        cast(status_id as int64) as status_id,
        cast(courier_id as int64) as courier_id,
        cast(branch_id as int64) as branch_id,
        trim(cast(event_type as string)) as event_type,
        trim(cast(event_description as string)) as event_description,
        cast(event_time as timestamp) as event_time,
        upper(trim(cast(region_code as string))) as region_code,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed