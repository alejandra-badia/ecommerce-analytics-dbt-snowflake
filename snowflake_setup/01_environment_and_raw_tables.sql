-- 1. reuse existing warehouse (ensures it exists and auto-suspends after 60s)
create warehouse if not exists transforming
  warehouse_size = 'xsmall'
  auto_suspend = 60
  auto_resume = true
  initially_suspended = true;

-- 2. create project-isolated databases for apex gear co.
create database if not exists apex_raw;
create database if not exists apex_analytics;

-- 3. create source schemas inside apex_raw
create schema if not exists apex_raw.shopify;
create schema if not exists apex_raw.marketing;
create schema if not exists apex_raw.ga4;
create schema if not exists apex_raw.reference;

-- 4. create target schemas inside apex_analytics
create schema if not exists apex_analytics.dev;
create schema if not exists apex_analytics.marts;

-- 5. create dedicated transformer role and grant permissions
create role if not exists transformer_role;

grant usage on warehouse transforming to role transformer_role;

-- read-only access to apex_raw
grant usage on database apex_raw to role transformer_role;
grant usage on all schemas in database apex_raw to role transformer_role;
grant select on all tables in database apex_raw to role transformer_role;
grant select on future tables in database apex_raw to role transformer_role;

-- full build privileges on apex_analytics
grant all privileges on database apex_analytics to role transformer_role;
grant all privileges on all schemas in database apex_analytics to role transformer_role;
grant all privileges on future schemas in database apex_analytics to role transformer_role;
grant all privileges on future tables in database apex_analytics to role transformer_role;
grant all privileges on future views in database apex_analytics to role transformer_role;

-- 6. grant transformer_role to snowflake user
grant role transformer_role to user USERNAME;"@

[System.IO.File]::WriteAllText("C:\Users\aleja\OneDrive\Desktop\portfolio_projects_git\ecommerce-analytics-dbt-snowflake\snowflake_setup\01_environment_and_raw_tables.sql", , (New-Object System.Text.UTF8Encoding False))
New-Item -ItemType Directory -Path snowflake_setup -Force

 = @"
-- 1. reuse existing warehouse (ensures it exists and auto-suspends after 60s)
create warehouse if not exists transforming
  warehouse_size = 'xsmall'
  auto_suspend = 60
  auto_resume = true
  initially_suspended = true;

-- 2. create project-isolated databases for apex gear co.
create database if not exists apex_raw;
create database if not exists apex_analytics;

-- 3. create source schemas inside apex_raw
create schema if not exists apex_raw.shopify;
create schema if not exists apex_raw.marketing;
create schema if not exists apex_raw.ga4;
create schema if not exists apex_raw.reference;

-- 4. create target schemas inside apex_analytics
create schema if not exists apex_analytics.dev;
create schema if not exists apex_analytics.marts;

-- 5. create dedicated transformer role and grant permissions
create role if not exists transformer_role;

grant usage on warehouse transforming to role transformer_role;

-- read-only access to apex_raw
grant usage on database apex_raw to role transformer_role;
grant usage on all schemas in database apex_raw to role transformer_role;
grant select on all tables in database apex_raw to role transformer_role;
grant select on future tables in database apex_raw to role transformer_role;

-- full build privileges on apex_analytics
grant all privileges on database apex_analytics to role transformer_role;
grant all privileges on all schemas in database apex_analytics to role transformer_role;
grant all privileges on future schemas in database apex_analytics to role transformer_role;
grant all privileges on future tables in database apex_analytics to role transformer_role;
grant all privileges on future views in database apex_analytics to role transformer_role;

-- 6. grant transformer_role to snowflake user
grant role transformer_role to user USERNAME;