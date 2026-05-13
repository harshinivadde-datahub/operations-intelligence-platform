# Operations Intelligence Platform

## Overview
An end-to-end operations analytics platform built to analyze 50,000+ transactional records using SQL and Tableau. Tracks revenue growth, cost variance, and operational efficiency KPIs through a structured star schema data model and interactive drill-down dashboards.

## Tech Stack
- **SQL (MySQL)** — star schema design, joins, aggregations, window functions, CTEs
- **Tableau** — KPI dashboards, drill-down visualizations, performance gap analysis
- **Python (Pandas)** — data generation, preprocessing, and CSV export for Tableau ingestion

## Key Features
- Star schema with fact and dimension tables for scalable, structured KPI reporting
- Revenue trend analysis, product rankings, and cost variance tracking
- Drill-down visualizations to surface performance gaps and operational trends
- Modular SQL views for reusable KPI calculations

## Project Structure
```
operations-intelligence-platform/
├── sql/
│   ├── schema/
│   │   └── star_schema.sql          # Fact & dimension table definitions
│   ├── queries/
│   │   ├── revenue_trends.sql       # Revenue growth & MoM analysis
│   │   ├── cost_variance.sql        # Budget vs actual cost variance
│   │   ├── product_rankings.sql     # Product performance rankings
│   │   └── efficiency_kpis.sql      # Operational efficiency metrics
│   └── views/
│       └── kpi_views.sql            # Reusable KPI view definitions
├── data/
│   ├── generate_data.py             # Generates 50K synthetic records
│   ├── fact_transactions.csv        # Sample transaction fact data
│   ├── dim_product.csv              # Product dimension table
│   ├── dim_region.csv               # Region dimension table
│   ├── dim_date.csv                 # Date dimension table
│   └── dim_cost_center.csv          # Cost center dimension table
├── tableau/
│   └── dashboard_guide.md           # Tableau connection & dashboard setup guide
├── docs/
│   └── data_model.md                # Star schema design documentation
├── requirements.txt
└── README.md
```

## How to Run

### 1. Generate the dataset
```bash
pip install -r requirements.txt
python data/generate_data.py
```

### 2. Load into MySQL
```bash
mysql -u your_user -p ops_intelligence < sql/schema/star_schema.sql
```
Then import the generated CSVs using MySQL Workbench or:
```bash
mysqlimport --local --fields-terminated-by=',' --lines-terminated-by='\n' \
  -u your_user -p ops_intelligence data/fact_transactions.csv
```

### 3. Run KPI queries
```bash
mysql -u your_user -p ops_intelligence < sql/views/kpi_views.sql
mysql -u your_user -p ops_intelligence < sql/queries/revenue_trends.sql
```

### 4. Connect Tableau
See `tableau/dashboard_guide.md` for step-by-step Tableau connection and dashboard setup.

## KPIs Tracked

| KPI | Definition |
|-----|-----------|
| Revenue Growth Rate | MoM and YoY % change in total revenue |
| Cost Variance | Actual cost vs budgeted cost by cost center |
| Gross Margin % | (Revenue − COGS) / Revenue × 100 |
| Operational Efficiency Ratio | Revenue per unit cost |
| Product Revenue Rank | Ranked revenue contribution by product |
| Regional Performance Index | Revenue vs target by region |

## Star Schema Design
```
              dim_date
                 │
dim_region ──── fact_transactions ──── dim_product
                 │
           dim_cost_center
```

## Skills Demonstrated
- Dimensional data modeling (star schema, fact/dimension table design)
- Advanced SQL (multi-table joins, window functions, CTEs, aggregations)
- KPI standardization and reusable SQL view architecture
- Tableau dashboard design with drill-down interactivity
- End-to-end analytics pipeline from raw data to executive reporting
