{{ config(materialized='view') }}


with bounds as (
    select
        least(
            coalesce((select min(date(valid_from)) from {{ ref('scd2_customers') }}), current_date()),
            coalesce((select min(date(valid_from)) from {{ ref('scd2_couriers') }}), current_date())
        ) as start_date,
        current_date() as end_date
),

dates as (
    select report_date
    from bounds,
    unnest(generate_date_array(start_date, end_date)) as report_date
)

select report_date
from dates