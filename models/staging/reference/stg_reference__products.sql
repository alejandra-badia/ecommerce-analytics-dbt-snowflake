with source as (

    select * from {{ source('reference', 'products') }}

),

renamed as (

    select
        trim(product_id)::varchar as product_id,
        trim(sku)::varchar as sku,
        trim(product_name)::varchar as product_name,
        trim(category)::varchar as category,
        trim(subcategory)::varchar as subcategory,
        unit_cost::number(18, 2) as unit_cost,
        retail_price::number(18, 2) as retail_price,
        is_active::boolean as is_active

    from source

)

select * from renamed