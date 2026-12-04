{{ config(materialized='table') }}

select
    {{ dbt_utils.generate_surrogate_key(['date_key', 'channel_key', 'campaign_id', 'ad_group_id', 'ad_id']) }} as marketing_performance_key,
    date_key,
    full_date,
    channel_key,
    platform,
    campaign_id,
    campaign_name,
    ad_group_id,
    ad_group_name,
    ad_id,
    ad_name,
    spend_usd,
    impressions,
    clicks,
    platform_reported_revenue
from {{ ref('int_marketing__all_channels') }}