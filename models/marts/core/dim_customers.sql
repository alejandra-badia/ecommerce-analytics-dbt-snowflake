{{ config(materialized='table') }}

select
    customer_key,
    first_observed_order_date,
    total_observed_lifetime_spend,
    total_observed_lifetime_orders
from {{ ref('int_customers__history') }}
order by customer_key