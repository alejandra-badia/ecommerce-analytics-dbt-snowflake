select
    column_name
from {{ target.database }}.information_schema.columns
where lower(table_schema) = lower('{{ ref("dim_customers").schema }}')
  and lower(table_name) = lower('{{ ref("dim_customers").identifier }}')
  and lower(column_name) in ('email', 'encoded_customer_email', 'customer_email')