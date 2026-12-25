select
    subscription_id,
    user_id,
    plan,
    cast(start_date as timestamp) as start_date,
    safe_cast(end_date as timestamp) as end_date,
    status
from {{ source('saas', 'subscriptions') }}
