with orders as (

    select * from {{ ref('stg_shopify__orders') }}

),

customer_metrics as (

    select
        encoded_customer_email,
        min(full_date) as first_observed_order_date,
        sum(gross_amount)::number(18, 2) as total_observed_lifetime_spend,
        count(distinct order_id)::integer as total_observed_lifetime_orders
    from orders
    group by encoded_customer_email

),

final as (

    select
        'CUST-' || lpad(
            row_number() over (
                order by first_observed_order_date asc, encoded_customer_email asc
            )::varchar,
            5,
            '0'
        ) as customer_key,
        encoded_customer_email,
        first_observed_order_date,
        total_observed_lifetime_spend,
        total_observed_lifetime_orders
    from customer_metrics

)

select * from final