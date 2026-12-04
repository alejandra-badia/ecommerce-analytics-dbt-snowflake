with meta_ads as (

    select * from {{ ref('stg_marketing__meta_ads') }}

),

google_ads as (

    select * from {{ ref('stg_marketing__google_ads') }}

),

tiktok_ads as (

    select * from {{ ref('stg_marketing__tiktok_ads') }}

),

unioned as (

    select * from meta_ads
    union all
    select * from google_ads
    union all
    select * from tiktok_ads

)

select * from unioned