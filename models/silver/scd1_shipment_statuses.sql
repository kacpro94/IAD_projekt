with scd1 as (select
    status_id,
    status_name,
    description,
    created_at,
    updated_at,
    row_number() over (partition by status_id order by updated_at DESC) as rn
from {{ ref('stg_shipment_statuses') }})

select 
    status_id,
    status_name,
    description,
    created_at,
    updated_at,
from scd1
where rn=1