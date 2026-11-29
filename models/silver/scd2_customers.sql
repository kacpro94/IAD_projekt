with numbered as (
    select
        *,
        row_number() over (partition by customer_id, updated_at order by updated_at) as rn
    from {{ ref('stg_customers') }}
),

filtered as (
    select * except(rn)
    from numbered
    where rn = 1
)

select
    concat(cast(customer_id as string), '_', cast(updated_at as string)) as customer_sk,
    *,
    updated_at as valid_from,
    lead(updated_at) over (partition by customer_id order by updated_at) as valid_to,
    lead(updated_at) over (partition by customer_id order by updated_at) is null as is_current
from filtered