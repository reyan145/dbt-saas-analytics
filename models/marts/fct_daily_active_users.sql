-- Materialized as an unpartitioned table so the project runs cleanly on
-- BigQuery Sandbox / free tier, which:
--   1. Disallows DML required by incremental merge / dynamic insert_overwrite.
--   2. Applies a 60-day default_partition_expiration_ms, which silently drops
--      historical partitions older than 60 days on date-partitioned tables.
-- On a billing-enabled project, you can switch to:
--   materialized='incremental', unique_key='event_id', incremental_strategy='merge',
--   partition_by={'field': 'event_date', 'data_type': 'date', 'granularity': 'day'}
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
