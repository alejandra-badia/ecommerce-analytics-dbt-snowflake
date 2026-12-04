with fact_totals as (
    select
        customer_key,
        round(sum(gross_amount), 2) as fact_gross_spend,
        count(distinct order_id) as fact_orders
    from {{ ref('fact_sales_line_items') }}
    group by customer_key
)

select
    d.customer_key,
    d.total_observed_lifetime_spend,
    f.fact_gross_spend,
    d.total_observed_lifetime_orders,
    f.fact_orders
from {{ ref('dim_customers') }} as d
inner join fact_totals as f
    on d.customer_key = f.customer_key
where d.total_observed_lifetime_spend != f.fact_gross_spend
   or d.total_observed_lifetime_orders != f.fact_orders