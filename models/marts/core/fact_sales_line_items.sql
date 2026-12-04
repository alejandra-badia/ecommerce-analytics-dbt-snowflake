{{ config(materialized='table') }}

with orders as (

    select
        *,
        row_number() over (
            partition by order_id
            order by sku, lineitem_name, gross_amount desc, discount_amount desc
        ) as line_item_seq
    from {{ ref('stg_shopify__orders') }}

),

customers as (

    select
        customer_key,
        encoded_customer_email
    from {{ ref('int_customers__history') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['o.order_id', 'o.line_item_seq']) }} as sales_line_item_key,
        o.order_id,
        o.line_item_seq,
        o.date_key,
        o.full_date,
        c.customer_key,
        o.sku,
        o.financial_status,
        o.fulfillment_status,
        o.discount_code,
        o.country,
        o.lineitem_name,
        o.quantity,
        o.unit_price,
        o.gross_amount,
        o.discount_amount,
        (o.gross_amount - o.discount_amount)::number(18, 2) as net_amount
    from orders as o
    left join customers as c
        on o.encoded_customer_email = c.encoded_customer_email

)

select * from final