with scd1 as (select
    branch_id,
    branch_name,
    city,
    address,
    region_code,
    created_at,
    updated_at,
    row_number() over (
    partition by branch_id
    order by updated_at desc) as rn
from {{ ref('stg_branches') }})

select
    branch_id,
    branch_name,
    city,
    address,
    region_code,
    created_at,
    updated_at
from scd1
where rn=1