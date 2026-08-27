# dbt SaaS Analytics Pipeline

## Overview
This project builds a SaaS user retention and feature adoption analytics pipeline using dbt + BigQuery.

## Project Structure
models/
├── staging/ # Clean, renamed raw data (views)
├── intermediate/ # Aggregated user activity (views)
└── marts/ # Final business tables (dim_users, fct_daily_active_users, fct_dashboard_metrics)


## Key Features
- **Incremental models** for daily active users
- **Data quality tests** (unique, not_null)
- **Macros** for cohort analysis
- **Date dimension** for time-based filtering
- **Looker Studio dashboard** connected to BigQuery

## Tech Stack
- **dbt Core** (transformations)
- **BigQuery** (data warehouse, free tier)
- **Looker Studio** (visualization)
- **Git** (version control)

## How to Run
```bash
dbt deps
dbt seed
dbt run
dbt test
dbt docs generate && dbt docs serve

Data Sources
Synthetic SaaS data with 1,000 users, ~50,000 events, and realistic plan distributions.

Author
Quazi Aritra Reyan

License
MIT
