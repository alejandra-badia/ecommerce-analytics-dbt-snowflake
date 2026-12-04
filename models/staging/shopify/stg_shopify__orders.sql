with source as (

    select * from {{ source('shopify', 'shopify_orders') }}

),

renamed as (

    select
        trim(name)::varchar as order_id,
        to_date(created_at) as full_date,
        to_number(to_char(to_date(created_at), 'YYYYMMDD')) as date_key,
        sha2(lower(trim(email)), 256)::varchar as encoded_customer_email,
        lower(trim(financial_status))::varchar as financial_status,
        lower(trim(fulfillment_status))::varchar as fulfillment_status,
        coalesce(nullif(trim(discount_code), ''), 'No Discount')::varchar as discount_code,
        subtotal::number(18, 2) as gross_amount,
        coalesce(discount_amount, 0)::number(18, 2) as discount_amount,
        lineitem_quantity::integer as quantity,
        trim(lineitem_name)::varchar as lineitem_name,
        lineitem_price::number(18, 2) as unit_price,
        trim(lineitem_sku)::varchar as sku,
        trim(billing_country)::varchar as country

    from source

)

select * from renamed