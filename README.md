# Apex Gear — E-Commerce & Marketing Analytics Engineering Pipeline (dbt + Snowflake)

End-to-end migration of an executive Power BI e-commerce and paid-media reporting engine into a governed, modular **Kimball dimensional warehouse** built with **dbt Core (v1.13)** and **Snowflake**, and connected in **Import Mode** to the existing **Power BI** executive reporting suite with zero visual or DAX regressions.

---

## Architecture & Data Lineage

The pipeline ingests raw Shopify orders, multi-platform paid ad performance (Meta Ads, Google Ads, TikTok Ads), Google Analytics 4 (GA4) funnel telemetry, and reference dimensions from `APEX_RAW` into layered schemas in `APEX_ANALYTICS`:

1. **Raw Layer (`APEX_RAW`):** Source-declared tables (`shopify`, `marketing`, `ga4`, `reference`) governed by explicit source freshness and schema contracts (`_src_*.yml`).
2. **Staging Layer (`DEV` — Views):** 8 source-aligned models (`stg_*`) enforcing clean naming, currency parsing (`regexp_replace` + `try_to_number(..., 18, 2)`), date-key casting (`YYYYMMDD`), deterministic channel mapping (`CHAN-01`–`CHAN-06`), and SHA-256 email hashing.
3. **Seed & Intermediate Layer (`DEV` — Views):**
   * `additional_channels` (dbt Seed): Version-controlled lookup for non-paid channels (`CHAN-04` Google Organic, `CHAN-05` Direct, `CHAN-06` Other/Referral).
   * `int_channels__combined`: Conformed 6-channel master lookup unioning paid and organic/direct channels.
   * `int_marketing__all_channels`: Unified daily ad spend, impressions, clicks, and platform-reported revenue across Meta, Google, and TikTok.
   * `int_customers__history`: Customer-grain lifetime spend, order frequency, first-order cohort date, and deterministic `CUST-00001` surrogate keys.
4. **Kimball Marts Layer (`DEV_MARTS` — Materialized Tables):**
   * **Dimensions:** `dim_calendar`, `dim_channels`, `dim_products`, `dim_customers` (PII email hashes dropped at the mart boundary).
   * **Facts:** `fact_sales_line_items` (13,075 line items), `fact_marketing_performance` (2,920 ad-day records), `fact_web_traffic` (1,825 channel-device-day records).

---

## Data Quality & Testing Suite (95 Automated Checks)

Every `dbt build` executes **90 generic schema tests** (`unique`, `not_null`, `accepted_values`, and cross-table `relationships` foreign keys) plus **5 custom business-logic singular tests** (`tests/`):

| Test File | Business Invariant Enforced |
| :--- | :--- |
| `assert_fact_sales_net_amount_math.sql` | Verifies `net_amount = round(gross_amount - discount_amount, 2)`, `net_amount >= 0`, and `quantity > 0`. |
| `assert_no_negative_marketing_metrics.sql` | Enforces non-negative ad spend, impressions, and clicks, plus `clicks <= impressions`. |
| `assert_ga4_funnel_consistency.sql` | Enforces non-negative sessions/users and `atc <= sessions`. |
| `assert_dim_customers_pii_isolated.sql` | Queries `INFORMATION_SCHEMA.COLUMNS` to verify `email` and `encoded_customer_email` never leak into `dim_customers`. |
| `assert_customer_ltv_reconciles.sql` | Reconciles `dim_customers` lifetime spend and order counts 1:1 against `fact_sales_line_items`. |

---

## Warehouse-to-BI KPI Reconciliation

Cross-mart reconciliation (`analyses/reconcile_powerbi_kpis.sql`) verified exact numeric parity between the migrated Snowflake warehouse and legacy Power BI DAX KPIs—and uncovered an upstream schema-inference bug in Power Query (`{"Discount Amount", Int64.Type}`) that had rounded fractional discounts to whole dollars (`$36,004.00` vs. true `$35,995.21`):

| KPI Metric | Snowflake (`DEV_MARTS`) | Legacy Power BI | Reconciliation Notes |
| :--- | :---: | :---: | :--- |
| **Sales Line Items** | `13,075` | `13,075` | Exact row-grain parity (`(order_id, line_item_seq)`). |
| **Distinct Orders** | `9,359` | `9,359` | Exact order count parity. |
| **Gross Sales** | `$2,094,514.00` | `$2,094,514.00` | Exact parity. |
| **Total Discounts** | `$35,995.21` | `$36,004.00` | Resolved `$8.79` Power Query `Int64.Type` rounding drift via explicit `number(18, 2)` casting. |
| **Net Sales** | `$2,058,518.79` | `$2,058,510.00` | Reconciles 1:1 once Power Query staging uses `Currency.Type`. |
| **Total Ad Spend** | `$902,768.26` | `$902,768.26` | Exact parity across Meta, Google, and TikTok. |
| **Total GA4 Sessions** | `1,764,813` | `1,764,813` | Exact parity across all 6 channels. |
| **Active Customers** | `900` | `900` | Exact parity (`CUST-00001`–`CUST-00900`). |

---

## Power BI Migration & Zero-Regression Report Parity

Rather than rebuilding the reporting layer from scratch, the existing .pbix semantic model was re-pointed directly to APEX_ANALYTICS.DEV_MARTS via the native Snowflake connector in Import Mode (using Table.TransformColumnNames(..., Text.Lower) at the Power Query boundary to preserve lowercase schema contracts).

Zero Visual or DAX Rework: Swapping the Power Query source layer retired all legacy CSV ingestion and Power Query transformation steps while keeping 100% of existing star/galaxy relationships, DAX measures, slicers, and executive report pages intact.

Offline Snapshot Resilience: Loading DEV_MARTS in Import Mode caches the complete dimensional model inside the .pbix VertiPaq engine, keeping all interactive pages fully functional offline.

---

## How to Run

```bash
# Install dbt packages (dbt_utils)
dbt deps

# Build seeds, staging views, intermediate views, mart tables, and run all 95 tests
dbt build

# Execute the cross-mart KPI reconciliation query
dbt show --select reconcile_powerbi_kpis

# Generate and view interactive lineage documentation
dbt docs generate && dbt docs serve
