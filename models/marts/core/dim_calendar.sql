{{ config(materialized='table') }}

select
    date_key,
    full_date,
    day_of_week,
    day_name,
    week_of_year,
    month_number,
    month_name,
    quarter,
    fiscal_year,
    is_weekend
from {{ ref('stg_reference__calendar') }}