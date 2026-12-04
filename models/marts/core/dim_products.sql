{{ config(materialized='table') }}

select
    product_id,
    sku,
    product_name,
    category,
    subcategory,
    unit_cost,
    retail_price,
    is_active
from {{ ref('stg_reference__products') }}