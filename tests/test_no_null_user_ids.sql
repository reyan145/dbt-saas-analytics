select *
from {{ ref('stg_events') }}
where user_id is null
