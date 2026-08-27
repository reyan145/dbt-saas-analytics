{{
    config(
        materialized='table'
    )
}}

select
    event_id,
    user_id,
    event_date,
    event_type,
    feature_name
from {{ ref('stg_events') }}

{% if is_incremental() %}
    where event_date >= (
        select max(event_date) from {{ this }}
    )
{% endif %}
