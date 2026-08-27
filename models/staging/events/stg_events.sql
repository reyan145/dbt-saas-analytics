select
    event_id,
    user_id,
    event_timestamp,
    cast(event_timestamp as date) as event_date,
    event_type,
    feature_name
from {{ source('saas', 'events') }}
