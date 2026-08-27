with users as (
    select * from {{ ref('stg_users') }}
),
events as (
    select * from {{ ref('stg_events') }}
),
subscriptions as (
    select * from {{ ref('stg_subscriptions') }}
)

select
    users.user_id,
    users.signup_date,
    users.plan_type,
    users.company_size,
    count(distinct events.event_id) as total_events,
    count(distinct events.event_date) as active_days,
    min(events.event_date) as first_active_date,
    max(events.event_date) as last_active_date,
    date_diff(max(events.event_date), users.signup_date, day) as days_active
from users
left join events using (user_id)
group by 1,2,3,4