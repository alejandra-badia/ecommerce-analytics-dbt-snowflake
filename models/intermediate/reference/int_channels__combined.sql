with paid_channels as (

    select
        channel_id,
        channel_name,
        channel_group,
        attribution_type,
        primary_platform_owner
    from {{ ref('stg_reference__channels') }}

),

additional_channels as (

    select
        trim(channel_id)::varchar as channel_id,
        trim(channel_name)::varchar as channel_name,
        trim(channel_group)::varchar as channel_group,
        trim(attribution_type)::varchar as attribution_type,
        trim(primary_platform_owner)::varchar as primary_platform_owner
    from {{ ref('additional_channels') }}

),

unioned as (

    select * from paid_channels
    union all
    select * from additional_channels

)

select * from unioned
order by channel_id