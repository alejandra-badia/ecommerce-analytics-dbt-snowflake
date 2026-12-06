-- Cross-mart KPI reconciliation query verifying 1:1 parity between the dbt-Snowflake warehouse and Power BI DAX measures.
select
    (select count(*) from {{ ref('fact_sales_line_items') }}) as sales_line_items,
    (select count(distinct order_id) from {{ ref('fact_sales_line_items') }}) as distinct_orders,
    (select round(sum(gross_amount), 2) from {{ ref('fact_sales_line_items') }}) as gross_sales_usd,
    (select round(sum(net_amount), 2) from {{ ref('fact_sales_line_items') }}) as net_sales_usd,
    (select round(sum(spend_usd), 2) from {{ ref('fact_marketing_performance') }}) as total_ad_spend_usd,
    (select sum(sessions) from {{ ref('fact_web_traffic') }}) as total_ga4_sessions,
    (select count(*) from {{ ref('dim_customers') }}) as total_customers