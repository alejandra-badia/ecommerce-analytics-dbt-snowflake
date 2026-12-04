select
    marketing_performance_key,
    platform,
    spend_usd,
    impressions,
    clicks
from {{ ref('fact_marketing_performance') }}
where spend_usd < 0
   or impressions < 0
   or clicks < 0
   or clicks > impressions