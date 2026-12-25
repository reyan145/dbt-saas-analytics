select
    event_id,
    user_id,
    cast(event_timestamp as timestamp) as event_timestamp,
    cast(cast(event_timestamp as timestamp) as date) as event_date,
    event_type,
    feature_name
from {{ source('saas', 'events') }}
