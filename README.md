# dbt SaaS Analytics Pipeline

## Overview
This project builds a SaaS user retention and feature adoption analytics pipeline using dbt + BigQuery.

## Project Structure

```text
dbt-saas-analytics/
├── models/
│   ├── staging/              # Clean, renamed raw data (views)
│   │   ├── users/
│   │   │   ├── _src_users.yml
│   │   │   ├── stg_users.sql
│   │   │   └── stg_subscriptions.sql
│   │   └── events/
│   │       ├── _src_events.yml
│   │       └── stg_events.sql
│   ├── intermediate/         # Aggregated user activity (views)
│   │   └── int_user_activity.sql
│   └── marts/                # Final business tables (tables)
│       ├── dim_users.sql
│       ├── dim_date.sql
│       ├── fct_daily_active_users.sql
│       ├── fct_daily_new_users.sql
│       └── fct_dashboard_metrics.sql
├── macros/                   # Reusable Jinja macros
│   └── cohort.sql
├── seeds/                    # CSV data files
│   ├── users.csv
│   ├── events.csv
│   └── subscriptions.csv
├── tests/                    # Singular data tests
│   └── test_no_null_user_ids.sql
├── dbt_project.yml
└── README.md
```

## Key Features
- **Incremental models** for daily active users
- **Data quality tests** (unique, not_null)
- **Macros** for cohort analysis
- **Date dimension** for time-based filtering
- **Looker Studio dashboard** connected to BigQuery

## 📊 Dashboard Preview

[![SaaS Product Analytics Dashboard](dashboard_preview.png)](https://datastudio.google.com/reporting/91ae7fc7-3a0e-441d-b632-ef6a7f577e73)

Click the image or [here](https://datastudio.google.com/reporting/91ae7fc7-3a0e-441d-b632-ef6a7f577e73) to view the live dashboard.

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
```

## Data Sources
Synthetic SaaS data with 1,000 users, ~50,000 events, and realistic plan distributions.

## Author
Quazi Aritra Reyan

## License
MIT