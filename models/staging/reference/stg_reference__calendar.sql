with source as (

    select * from {{ source('reference', 'calendar') }}

),

renamed as (

    select
        date_key::integer as date_key,
        to_date(full_date) as full_date,
        day_of_week::integer as day_of_week,
        trim(day_name)::varchar as day_name,
        week_of_year::integer as week_of_year,
        month_number::integer as month_number,
        trim(month_name)::varchar as month_name,
        trim(quarter)::varchar as quarter,
        fiscal_year::integer as fiscal_year,
        is_weekend::boolean as is_weekend

    from source

)

select * from renamed