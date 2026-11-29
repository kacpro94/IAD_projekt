with scd1 as (select
    event_id,
    shipment_id,
    status_id,
    courier_id,
    branch_id,
    event_type,
    event_description,
    event_time,
    region_code,
    created_at,
    updated_at,
    row_number() over(partition by event_id order by updated_at DESC) as rn
from {{ ref('stg_shipment_events') }})

select
    event_id,
    shipment_id,
    status_id,
    courier_id,
    branch_id,
    event_type,
    event_description,
    event_time,
    region_code,
    created_at,
    updated_at
from scd1
where rn=1
