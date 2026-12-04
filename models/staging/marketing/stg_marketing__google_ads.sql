with source as (

    select * from {{ source('marketing', 'google_ads') }}

),

renamed as (

    select
        to_date(date) as full_date,
        to_number(to_char(to_date(date), 'YYYYMMDD')) as date_key,
        'CHAN-02'::varchar as channel_key,
        'google'::varchar as platform,
        campaign_id::varchar as campaign_id,
        trim(campaign)::varchar as campaign_name,
        ad_group_id::varchar as ad_group_id,
        trim(ad_group)::varchar as ad_group_name,
        ad_id::varchar as ad_id,
        trim(ad_description)::varchar as ad_name,
        coalesce(cost, 0)::number(18, 2) as spend_usd,
        coalesce(impressions, 0)::integer as impressions,
        coalesce(clicks, 0)::integer as clicks,
        coalesce(total_conv_value, 0)::number(18, 2) as platform_reported_revenue

    from source

)

select * from renamed