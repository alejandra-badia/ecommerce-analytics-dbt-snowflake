with source as (

    select * from {{ source('reference', 'channels') }}

),

renamed as (

    select
        trim(channel_id)::varchar as channel_id,
        trim(channel_name)::varchar as channel_name,
        trim(channel_group)::varchar as channel_group,
        trim(attribution_type)::varchar as attribution_type,
        trim(primary_platform_owner)::varchar as primary_platform_owner

    from source

)

select * from renamed