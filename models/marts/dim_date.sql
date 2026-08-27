{{
    config(
        materialized='table'
    )
}}

select
    date_day,
    extract(year from date_day) as year,
    extract(month from date_day) as month,
    extract(quarter from date_day) as quarter,
    date_trunc(date_day, month) as month_start,
    date_day = current_date as is_today,
    date_day >= date_trunc(current_date, month) as is_this_month
from unnest(
    generate_date_array(
        '2020-01-01',
        current_date,
        interval 1 day
    )
) as date_day
