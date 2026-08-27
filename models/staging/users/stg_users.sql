select
    user_id,
    email,
    signup_timestamp,
    cast(signup_timestamp as date) as signup_date,
    plan_type,
    company_size
from {{ source('saas', 'users') }}