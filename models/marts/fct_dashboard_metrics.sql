{{
    config(
        materialized='table'
    )
}}

with dates as (
    select * from {{ ref('dim_date') }}
),

daily_events as (
    select
        event_date as date_day,
        count(distinct user_id) as active_users
    from {{ ref('stg_events') }}
    group by 1
)

select
    dates.date_day,
    coalesce(daily_events.active_users, 0) as active_users
from dates
left join daily_events on dates.date_day = daily_events.date_day