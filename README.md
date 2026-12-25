# dbt SaaS Analytics Pipeline

An end-to-end SaaS product analytics pipeline built with **dbt Core**, **Google BigQuery**, and **Looker Studio** for tracking user acquisition, daily active usage, feature adoption, and subscription activity.

## Dashboard Preview

[![SaaS Product Analytics Dashboard](dashboard_preview.png)](https://datastudio.google.com/reporting/91ae7fc7-3a0e-441d-b632-ef6a7f577e73)

Click the image or [open the live Looker Studio dashboard](https://datastudio.google.com/reporting/91ae7fc7-3a0e-441d-b632-ef6a7f577e73).

## Architecture

```mermaid
flowchart LR
    subgraph Seeds["Raw Data (dbt seed)"]
        U["users.csv (1,000)"]
        E["events.csv (94,158)"]
        S["subscriptions.csv (1,258)"]
    end

    subgraph Staging["Staging (views)"]
        SU["stg_users"]
        SE["stg_events"]
        SS["stg_subscriptions"]
    end

    subgraph Intermediate["Intermediate (view)"]
        IUA["int_user_activity"]
    end

    subgraph Marts["Marts (tables)"]
        DD["dim_date"]
        FDAU["fct_daily_active_users"]
        DU["dim_users"]
        FDNU["fct_daily_new_users"]
        FDM["fct_dashboard_metrics"]
    end

    BI["Looker Studio"]

    U --> SU
    E --> SE
    S --> SS
    SU --> IUA
    SE --> IUA
    SE --> FDAU
    SU --> DU
    FDAU --> DU
    IUA --> DU
    DD --> FDNU
    DU --> FDNU
    DD --> FDM
    SE --> FDM
    DU --> BI
    FDAU --> BI
    FDNU --> BI
    FDM --> BI
```

## Project Structure

```text
dbt-saas-analytics/
├── macros/
│   └── cohort.sql                  # Reusable cohort_month Jinja macro
├── models/
│   ├── staging/                    # Cleaned & typed raw data (views)
│   │   ├── users/
│   │   │   ├── _src_users.yml      # Source definitions (env-var overridable)
│   │   │   ├── stg_users.sql
│   │   │   └── stg_subscriptions.sql
│   │   └── events/
│   │       └── stg_events.sql
│   ├── intermediate/               # User-level activity aggregations (view)
│   │   └── int_user_activity.sql
│   ├── marts/                      # Analytics-ready dimensions & facts (tables)
│   │   ├── dim_date.sql
│   │   ├── dim_users.sql
│   │   ├── fct_daily_active_users.sql
│   │   ├── fct_daily_new_users.sql
│   │   └── fct_dashboard_metrics.sql
│   └── schema.yml                  # Model docs & 46 generic data quality tests
├── seeds/                          # Synthetic SaaS CSV datasets
│   ├── users.csv
│   ├── events.csv
│   └── subscriptions.csv
├── tests/
│   ├── test_no_null_user_ids.sql               # Ensures no null user_ids in stg_events
│   └── test_fct_daily_active_users_not_empty.sql # Guards against empty fact table
├── dashboard_preview.png
├── dbt_project.yml
├── generate_saas_data.py           # Synthetic dataset generator script
├── profiles.yml.example            # Template BigQuery profile config
├── requirements.txt
└── README.md
```

## Data Models

| Layer | Model | Materialization | Description |
| :--- | :--- | :--- | :--- |
| Staging | `stg_users` | `view` | Casts `signup_timestamp` to `TIMESTAMP` and derives `signup_date`. |
| Staging | `stg_events` | `view` | Casts `event_timestamp` to `TIMESTAMP` and derives `event_date`. |
| Staging | `stg_subscriptions` | `view` | Casts subscription `start_date` and `end_date` (`SAFE_CAST`) to `TIMESTAMP`. |
| Intermediate | `int_user_activity` | `view` | User-level totals: `total_events`, `active_days`, first/last active dates, and tenure span. |
| Marts | `dim_date` | `table` | Daily calendar table from `2020-01-01` through `current_date`. |
| Marts | `dim_users` | `table` | User dimension enriched with `is_active_last_30_days` and distinct active days. |
| Marts | `fct_daily_active_users` | `table` | Event-level activity fact table powering DAU and feature usage charts. |
| Marts | `fct_daily_new_users` | `table` | Daily new user signups joined to `dim_date`. |
| Marts | `fct_dashboard_metrics` | `table` | Daily distinct active users joined to `dim_date` for dashboard reporting. |

> **BigQuery Free Tier / Sandbox Note:** `fct_daily_active_users` is materialized as an unpartitioned `table` so the pipeline runs reliably on BigQuery Sandbox without billing (which blocks DML required by `merge` / dynamic `insert_overwrite`, and applies a 60-day `default_partition_expiration_ms` that silently expires older date partitions). On a billing-enabled project, it can be switched to `materialized='incremental'` with `unique_key='event_id'`, `incremental_strategy='merge'`, and `partition_by` on `event_date`.

## Data Quality & Testing

The project includes **48 dbt data tests** (46 generic + 2 singular):
- **`unique` & `not_null`** on primary keys and critical columns across all staging, intermediate, and mart models
- **`relationships`** validating referential integrity from `stg_events` and `stg_subscriptions` to `stg_users`, and from `fct_daily_active_users` to `dim_users`
- **`accepted_values`** on `plan_type`, `plan`, `company_size`, and subscription `status`
- **Singular tests:** `tests/test_no_null_user_ids.sql` (verifies no null `user_id` values in `stg_events`) and `tests/test_fct_daily_active_users_not_empty.sql` (guards against silent empty loads / partition expiration)

## Tech Stack

- **dbt Core** (`dbt-bigquery`) — SQL transformations, macros, seeds, testing, and docs
- **Google BigQuery** — Cloud data warehouse (runs on Sandbox / free tier)
- **Python & pandas** — Synthetic SaaS dataset generation
- **Looker Studio** — Interactive BI dashboard

## Setup & Usage

### 1. Prerequisites
- Python 3.10+
- A Google Cloud project with BigQuery enabled
- [Google Cloud CLI](https://cloud.google.com/sdk/docs/install) authenticated via Application Default Credentials:
  ```bash
  gcloud auth application-default login
  ```

### 2. Install Dependencies
```bash
git clone https://github.com/reyan145/dbt-saas-analytics.git
cd dbt-saas-analytics

python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

### 3. Configure dbt Profile
Copy the profile block from [`profiles.yml.example`](profiles.yml.example) into `~/.dbt/profiles.yml` and replace `your-gcp-project-id` with your GCP project ID:

```yaml
dbt_saas_analytics:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: oauth
      project: your-gcp-project-id
      dataset: saas_analytics
      location: US
      priority: interactive
      threads: 4
```

By default, staging sources read from the same `project` and `dataset` where `dbt seed` loads the CSVs. If your raw tables live elsewhere, override them with environment variables:
```bash
export DBT_BIGQUERY_PROJECT="your-source-project"
export DBT_SOURCE_DATASET="your-source-dataset"
```

### 4. Run the Pipeline
```bash
dbt debug
dbt seed
dbt run
dbt test
```

### 5. View Documentation & Lineage
```bash
dbt docs generate
dbt docs serve
```

## Synthetic Data Generation

The CSV files in `seeds/` are pre-generated with [`generate_saas_data.py`](generate_saas_data.py):
- **1,000 users** across `free` (70%), `pro` (20%), and `enterprise` (10%) tiers
- **94,158 product events** guaranteed to occur after each user's signup timestamp (including 20% power users)
- **1,258 subscription records** with realistic multi-period histories, renewals, gaps, and cancellations

To regenerate fresh synthetic data:
```bash
python generate_saas_data.py
dbt seed --full-refresh && dbt run && dbt test
```

## Author

**Quazi Aritra Reyan** — [GitHub](https://github.com/reyan145)

## License

MIT
