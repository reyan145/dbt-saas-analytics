select 1
from (
    select count(*) as row_count
    from {{ ref('fct_daily_active_users') }}
)
where row_count = 0
