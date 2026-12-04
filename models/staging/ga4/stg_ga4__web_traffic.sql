with source as (

    select * from {{ source('ga4', 'ga4_web_traffic') }}

),

cleaned as (

    select
        event_date::integer as date_key,
        to_date(event_date::varchar, 'YYYYMMDD') as full_date,
        lower(trim(sessionsourcemedium))::varchar as session_source_medium,
        trim(sessiondefaultchannelgroup)::varchar as channel_group,
        lower(trim(devicecategory))::varchar as device_category,
        coalesce(sessions, 0)::integer as sessions,
        coalesce(totalusers, 0)::integer as total_users,
        coalesce(addtocarts, 0)::integer as atc

    from source

),

renamed as (

    select
        date_key,
        full_date,
        case
            when contains(session_source_medium, 'cpc') and contains(session_source_medium, 'google') then 'CHAN-02'
            when contains(session_source_medium, 'organic') and contains(session_source_medium, 'google') then 'CHAN-04'
            when contains(session_source_medium, 'facebook') then 'CHAN-01'
            when contains(session_source_medium, 'tiktok') then 'CHAN-03'
            when contains(session_source_medium, 'direct') or contains(session_source_medium, 'none') then 'CHAN-05'
            else 'CHAN-06'
        end::varchar as channel_key,
        session_source_medium,
        channel_group,
        device_category,
        sessions,
        total_users,
        atc

    from cleaned

)

select * from renamed