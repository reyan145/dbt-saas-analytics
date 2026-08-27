{{
    config(
        materialized='table'
    )
}}

with dates as (
    select * from {{ ref('dim_date') }}
),

daily_signups as (
    select
        signup_date as date_day,
        count(distinct user_id) as new_users
    from {{ ref('dim_users') }}
    group by 1
)

select
    dates.date_day,
    coalesce(daily_signups.new_users, 0) as new_users
from dates
left join daily_signups on dates.date_day = daily_signups.date_day