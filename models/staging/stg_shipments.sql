with source as (
    select * from {{ source('courier_landing', 'shipments') }}
),

renamed as (
    select
        cast(shipment_id as int64) as shipment_id,
        trim(cast(tracking_number as string)) as tracking_number,
        cast(sender_id as int64) as sender_id,
        cast(receiver_id as int64) as receiver_id,
        cast(courier_id as int64) as courier_id,
        cast(branch_id as int64) as branch_id,
        cast(status_id as int64) as status_id,
        upper(trim(cast(region_code as string))) as region_code,
        cast(weight_kg as numeric) as weight_kg,
        cast(shipping_cost as numeric) as shipping_cost,
        cast(expected_delivery_at as timestamp) as expected_delivery_at,
        cast(delivered_at as timestamp) as delivered_at,
        cast(created_at as timestamp) as created_at,
        cast(updated_at as timestamp) as updated_at
    from source
)

select * from renamed