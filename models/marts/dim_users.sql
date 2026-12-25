with users as (
    select * from {{ ref('stg_users') }}
),

active_users as (
    select distinct user_id
    from {{ ref('fct_daily_active_users') }}
    where event_date >= date_sub(current_date(), interval 30 day)
),

user_activity as (
    select
        user_id,
        active_days as days_active
    from {{ ref('int_user_activity') }}
)

select
    users.user_id,
    users.email,
    users.signup_date,
    users.plan_type,
    users.company_size,
    case
        when active_users.user_id is not null then true
        else false
    end as is_active_last_30_days,
    user_activity.days_active
from users
left join active_users on users.user_id = active_users.user_id
left join user_activity on users.user_id = user_activity.user_id
