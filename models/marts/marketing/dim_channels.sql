{{ config(materialized='table') }}

select
    channel_id,
    channel_name,
    channel_group,
    attribution_type,
    primary_platform_owner
from {{ ref('int_channels__combined') }}
order by channel_id