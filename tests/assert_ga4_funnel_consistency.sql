select
    web_traffic_key,
    sessions,
    total_users,
    atc
from {{ ref('fact_web_traffic') }}
where sessions < 0
   or total_users < 0
   or atc < 0
   or atc > sessions