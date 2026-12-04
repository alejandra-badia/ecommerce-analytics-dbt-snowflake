with source as (

    select * from {{ source('marketing', 'tiktok_ads') }}

),

renamed as (

    select
        to_date(stat_time) as full_date,
        to_number(to_char(to_date(stat_time), 'YYYYMMDD')) as date_key,
        'CHAN-03'::varchar as channel_key,
        'tiktok'::varchar as platform,
        campaign_id::varchar as campaign_id,
        trim(campaign_name)::varchar as campaign_name,
        adgroup_id::varchar as ad_group_id,
        trim(adgroup_name)::varchar as ad_group_name,
        ad_id::varchar as ad_id,
        trim(ad_name)::varchar as ad_name,
        coalesce(cost_usd, 0)::number(18, 2) as spend_usd,
        coalesce(impressions, 0)::integer as impressions,
        coalesce(clicks, 0)::integer as clicks,
        coalesce(gross_revenue_reported, 0)::number(18, 2) as platform_reported_revenue

    from source

)

select * from renamed