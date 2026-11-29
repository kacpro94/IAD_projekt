with numbered as (
    select
        c.report_date,
        s.*,
        row_number() over (partition by s.customer_id, c.report_date order by s.valid_from desc) as rn
    from {{ ref('scd2_customers') }} s
    join {{ ref('util_calendar') }} c
        on c.report_date between date(s.valid_from) and coalesce(date(s.valid_to), current_date())
),

filtered as (
    select * except(rn)
    from numbered
    where rn = 1
)

select * from filtered