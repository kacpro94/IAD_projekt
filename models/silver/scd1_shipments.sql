with scd1 as (select
    shipment_id,
    tracking_number,
    sender_id,
    receiver_id,
    courier_id,
    branch_id,
    status_id,
    region_code,
    weight_kg,
    shipping_cost,
    expected_delivery_at,
    delivered_at,
    created_at,
    updated_at,
    row_number() OVER (
    partition by shipment_id
    order by updated_at desc) as rn
from {{ ref('stg_shipments') }})

select 
    shipment_id,
    tracking_number,
    sender_id,
    receiver_id,
    courier_id,
    branch_id,
    status_id,
    region_code,
    weight_kg,
    shipping_cost,
    expected_delivery_at,
    delivered_at,
    created_at,
    updated_at
from scd1
where rn=1