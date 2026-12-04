{{ config(materialized='table') }}

select
    {{ dbt_utils.generate_surrogate_key(['date_key', 'channel_key', 'session_source_medium', 'device_category']) }} as web_traffic_key,
    date_key,
    full_date,
    channel_key,
    session_source_medium,
    channel_group,
    device_category,
    sessions,
    total_users,
    atc
from {{ ref('stg_ga4__web_traffic') }}