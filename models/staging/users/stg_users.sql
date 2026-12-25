select
    user_id,
    email,
    cast(signup_timestamp as timestamp) as signup_timestamp,
    cast(cast(signup_timestamp as timestamp) as date) as signup_date,
    plan_type,
    company_size
from {{ source('saas', 'users') }}
