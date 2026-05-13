# Data Model Documentation — Star Schema Design

## Overview
The Operations Intelligence Platform uses a **star schema** with one central fact table and four dimension tables. This structure enables fast aggregations, simple joins, and scalable KPI reporting.

---

## Schema Diagram

```
                    ┌─────────────┐
                    │  dim_date   │
                    │─────────────│
                    │ date_key PK │
                    │ full_date   │
                    │ year        │
                    │ quarter     │
                    │ month_name  │
                    │ is_weekend  │
                    └──────┬──────┘
                           │
┌──────────────┐    ┌──────┴──────────────┐    ┌──────────────┐
│ dim_product  │    │  fact_transactions  │    │  dim_region  │
│──────────────│    │─────────────────────│    │──────────────│
│ product_key  ├────┤ transaction_key PK  ├────┤ region_key   │
│ product_name │    │ date_key FK         │    │ region_name  │
│ category     │    │ product_key FK      │    │ territory    │
│ sub_category │    │ region_key FK       │    │ country      │
│ unit_cost    │    │ cost_center_key FK  │    │ sales_manager│
│ list_price   │    │ units_sold          │    └──────────────┘
└──────────────┘    │ unit_price          │
                    │ revenue             │    ┌──────────────────┐
                    │ cogs                │    │ dim_cost_center  │
                    │ gross_profit        ├────│──────────────────│
                    │ actual_cost         │    │ cost_center_key  │
                    │ budgeted_cost       │    │ cost_center_name │
                    │ discount_pct        │    │ department       │
                    │ channel             │    │ budget_annual    │
                    └─────────────────────┘    │ cost_type        │
                                               └──────────────────┘
```

---

## Table Definitions

### fact_transactions (50,000 rows)
The central fact table. Each row represents one transaction line item.

| Column | Type | Description |
|--------|------|-------------|
| transaction_key | BIGINT PK | Surrogate key |
| transaction_id | VARCHAR | Business transaction ID |
| date_key | INT FK | Links to dim_date |
| product_key | INT FK | Links to dim_product |
| region_key | INT FK | Links to dim_region |
| cost_center_key | INT FK | Links to dim_cost_center |
| units_sold | INT | Quantity sold |
| unit_price | DECIMAL | Actual selling price after discount |
| revenue | DECIMAL | units_sold × unit_price |
| cogs | DECIMAL | Cost of goods sold |
| gross_profit | DECIMAL | revenue − cogs |
| actual_cost | DECIMAL | Actual operational cost incurred |
| budgeted_cost | DECIMAL | Planned/budgeted cost |
| discount_pct | DECIMAL | Discount applied (%) |
| channel | VARCHAR | Sales channel: Online / Retail / Partner |

### dim_date (730 rows — 2 years)
| Column | Description |
|--------|-------------|
| date_key | YYYYMMDD integer (PK) |
| full_date | Actual date |
| year, quarter, month_number, month_name | Time hierarchy |
| is_weekend, is_month_end | Boolean flags for analysis |

### dim_product (20 products)
| Column | Description |
|--------|-------------|
| product_key | Surrogate key (PK) |
| product_id | Business product code |
| category, sub_category | Product hierarchy |
| unit_cost, list_price | Pricing reference |

### dim_region (8 regions)
| Column | Description |
|--------|-------------|
| region_key | Surrogate key (PK) |
| region_name | Full region label |
| territory | Geographic grouping (EMEA, APAC, etc.) |
| sales_manager | Accountable manager |

### dim_cost_center (8 cost centers)
| Column | Description |
|--------|-------------|
| cost_center_key | Surrogate key (PK) |
| department | Business department |
| budget_annual | Annual budget allocation |
| cost_type | Fixed / Variable / Semi-Variable |

---

## Design Decisions

**Why star schema over 3NF?**
Star schema denormalizes dimensions to avoid complex multi-hop joins, making aggregate queries faster and Tableau connections simpler.

**Surrogate keys vs natural keys**
All dimension tables use integer surrogate keys as PKs. Natural business IDs (product_id, region_id) are kept as separate columns for business reference and filtering.

**Date dimension**
A dedicated date dimension is standard in dimensional modeling. It pre-calculates all time attributes (quarter, is_weekend, etc.) so Tableau and SQL queries don't need to compute them at runtime.

**Additive facts**
All numeric measures in fact_transactions (revenue, cogs, gross_profit, units_sold) are fully additive — they can be summed across any dimension without distortion.
