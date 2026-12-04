with source as (

    select * from {{ source('marketing', 'meta_ads') }}

),

renamed as (

    select
        to_date(day) as full_date,
        to_number(to_char(to_date(day), 'YYYYMMDD')) as date_key,
        'CHAN-01'::varchar as channel_key,
        'meta'::varchar as platform,
        campaign_id::varchar as campaign_id,
        trim(campaign_name)::varchar as campaign_name,
        ad_set_id::varchar as ad_group_id,
        trim(ad_set_name)::varchar as ad_group_name,
        ad_id::varchar as ad_id,
        trim(ad_name)::varchar as ad_name,
        coalesce(try_to_number(regexp_replace(amount_spent_usd::varchar, '[^0-9.-]', ''), 18, 2), 0) as spend_usd,
        coalesce(impressions, 0)::integer as impressions,
        coalesce(link_clicks, 0)::integer as clicks,
        coalesce(try_to_number(regexp_replace(purchases_conversion_value::varchar, '[^0-9.-]', ''), 18, 2), 0) as platform_reported_revenue

    from source

)

select * from renamed