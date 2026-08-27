select
    subscription_id,
    user_id,
    plan,
    start_date,
    end_date,
    status
from {{ source('saas', 'subscriptions') }}
