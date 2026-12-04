select
    sales_line_item_key,
    gross_amount,
    discount_amount,
    net_amount
from {{ ref('fact_sales_line_items') }}
where round(gross_amount - discount_amount, 2) != net_amount
   or net_amount < 0
   or quantity <= 0