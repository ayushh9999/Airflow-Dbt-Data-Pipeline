# 📚 CODE WALKTHROUGH - Understanding Your Data Pipeline

This document explains what each piece of code does in your complete data engineering project.

---

## 🏗️ PROJECT STRUCTURE OVERVIEW

```
custom-elt-project/
│
├── docker-compose.yaml          ← Orchestrates ALL services (databases, Airflow, etc.)
├── elt_script/
│   ├── Dockerfile              ← Builds Python environment for ELT
│   └── elt_script.py           ← Extracts & Loads data (E & L in ELT)
├── airflow/
│   └── dags/
│       ├── elt_pipeline_dag.py     ← Complete pipeline orchestration
│       └── daily_elt_cron.py       ← CRON scheduled daily job
├── custom_postgres/             ← dbt project (T in ELT)
│   ├── dbt_project.yml         ← dbt configuration
│   ├── profiles.yml            ← Database connections
│   └── models/
│       ├── staging/            ← Clean raw data
│       └── marts/              ← Business analytics
└── source_db_init/
    └── init.sql                ← Sample data (movies database)
```

---

## 🔍 DETAILED CODE EXPLANATIONS

### 1. `docker-compose.yaml` - The Orchestrator

**Purpose**: Defines and runs ALL services as Docker containers

```yaml
services:
  source_postgres:      # Original database with raw data
  destination_postgres: # Target database for transformed data
  airflow_postgres:     # Stores Airflow's metadata
  airflow_webserver:    # Airflow UI (port 8080)
  airflow_scheduler:    # Runs scheduled tasks
```

**Key Concepts**:
- `ports: '5433:5432'` means: 
  - 5433 = port on YOUR computer (localhost)
  - 5432 = port INSIDE container
- `depends_on:` ensures services start in correct order
- `healthcheck:` verifies service is ready before depending services start
- `volumes:` shares files between your computer and containers
- `networks:` lets containers talk to each other using service names

---

### 2. `elt_script.py` - Extract & Load

**Purpose**: Copy data from source DB to destination DB

**Flow**:
```
1. wait_for_postgres()   → Wait until database is ready
2. pg_dump               → Export source DB to SQL file
3. psql                  → Import SQL file into destination DB
```

**Key Functions**:

```python
wait_for_postgres(host="source_postgres")
```
- Checks if database is ready (important because containers start asynchronously)
- Retries 5 times with 5-second delays
- Uses `pg_isready` command

```python
subprocess.run(dump_command, env=subprocess_env, check=True)
```
- `subprocess.run()` = runs shell commands from Python
- `env=subprocess_env` = sets environment variables (like password)
- `check=True` = raises error if command fails

---

### 3. `dbt_project.yml` - dbt Configuration

**Purpose**: Tells dbt how to build your transformations

```yaml
name: 'custom_postgres'       # Project name
profile: 'custom_postgres'    # Which connection to use

models:
  custom_postgres:
    staging:
      +materialized: view     # Build as VIEWs (lightweight)
      +schema: staging        # Put in 'staging' schema
    marts:
      +materialized: table    # Build as TABLEs (faster queries)
      +schema: analytics      # Put in 'analytics' schema
```

**Key Decisions**:
- **Staging = VIEWS**: Always shows current data, fast to rebuild
- **Marts = TABLES**: Pre-computed for speed, can be slightly stale

---

### 4. `profiles.yml` - Database Connections

**Purpose**: Tells dbt HOW to connect to your database

```yaml
custom_postgres:
  target: dev              # Which output to use by default
  outputs:
    dev:                   # For Docker/production
      host: destination_postgres    # Docker service name
      port: 5432                    # INTERNAL container port
    local:                 # For local development
      host: localhost               # Your machine
      port: 5434                    # EXTERNAL mapped port
```

**Why Two Outputs?**
- `dev`: Used inside Docker (containers talk to each other)
- `local`: Used from your machine (connect via localhost)

---

### 5. dbt Models - SQL Transformations

#### **Staging Models** (`stg_*.sql`)

**Purpose**: Clean and standardize raw data

```sql
-- Example: stg_films.sql
SELECT
    film_id,
    title,
    EXTRACT(YEAR FROM release_date) as release_year,  -- Calculated field
    CASE 
        WHEN rating IN ('G', 'PG', 'PG-13') THEN 'Family Friendly'
        WHEN rating = 'R' THEN 'Mature'
        ELSE 'Not Rated'
    END as content_category                           -- Derived field
FROM {{ source('public', 'films') }}                  -- Reference source table
```

**Key Concepts**:
- `{{ source() }}` = references raw tables (defined in sources.yml)
- `EXTRACT()` = pulls specific parts from dates
- `CASE WHEN` = SQL's if/else statement
- Materialized as VIEW = lightweight, always current

#### **Mart Models** (`marts/*.sql`)

**Purpose**: Create business-ready analytics datasets

```sql
-- Example: film_analytics.sql
{{ config(materialized='table') }}           -- Build as table for speed

WITH film_base AS (
    SELECT * FROM {{ ref('stg_films') }}     -- Reference another dbt model
),
categories AS (
    SELECT 
        film_id,
        STRING_AGG(category_name, ', ') as genres,  -- Combine rows into list
        COUNT(*) as category_count
    FROM {{ ref('stg_film_category') }}
    GROUP BY film_id
)
SELECT 
    f.film_id,
    f.title,
    c.genres,
    CASE 
        WHEN f.user_rating >= 4.5 THEN 'Excellent'  -- Business logic
        WHEN f.user_rating >= 4.0 THEN 'Very Good'
        ELSE 'Good'
    END as quality_tier
FROM film_base f
LEFT JOIN categories c ON f.film_id = c.film_id
```

**Key Concepts**:
- `{{ ref() }}` = references other dbt models (creates dependencies)
- `WITH` (CTE) = organize complex queries into logical chunks
- `STRING_AGG()` = combines multiple rows into one comma-separated string
- `LEFT JOIN` = keeps all films even if no matching categories
- Materialized as TABLE = pre-computed for fast queries

---

### 6. Airflow DAGs - Orchestration

#### **Complete Pipeline DAG** (`elt_pipeline_dag.py`)

**Purpose**: Automate the entire ELT process

```python
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.operators.bash import BashOperator

with DAG(
    'elt_pipeline_with_dbt',
    schedule_interval='@daily',    # Run every day
    catchup=False,                 # Don't run for past dates
) as dag:
    
    # Task 1: Wait for database
    wait_for_db = PythonOperator(
        task_id='wait_for_postgres',
        python_callable=wait_for_postgres,  # Function to call
    )
    
    # Task 2: Run ELT script
    run_elt = PythonOperator(
        task_id='run_elt_script',
        python_callable=run_elt_script,     # Function to call
    )
    
    # Task 3: Run dbt transformations
    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command='cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt',
    )
    
    # Define order: wait → elt → dbt
    wait_for_db >> run_elt >> dbt_run
```

**Key Concepts**:
- `DAG` = Directed Acyclic Graph (workflow definition)
- `PythonOperator` = runs Python functions
- `BashOperator` = runs shell commands
- `>>` = defines task order (dependency)
- `schedule_interval` = when to run (CRON expression or preset)

#### **CRON Schedules Explained**:

```python
'@daily'         = Midnight every day
'@hourly'        = Every hour
'0 2 * * *'      = 2 AM every day
'*/15 * * * *'   = Every 15 minutes
'0 9 * * 1'      = 9 AM every Monday
```

CRON format: `minute hour day month day_of_week`

---

## 🔄 DATA FLOW SUMMARY

```
1. EXTRACT (elt_script.py)
   └─> pg_dump: source_db → data_dump.sql

2. LOAD (elt_script.py)
   └─> psql: data_dump.sql → destination_db (public schema)

3. TRANSFORM (dbt)
   ├─> Staging models: Clean raw data → views in staging schema
   └─> Mart models: Business logic → tables in analytics schema

4. ORCHESTRATE (Airflow)
   └─> Schedule and monitor entire pipeline
```

---

## 🎯 KEY SQL CONCEPTS USED

### CTEs (Common Table Expressions)
```sql
WITH cte_name AS (
    SELECT ...
)
SELECT * FROM cte_name;
```
**Purpose**: Break complex queries into readable chunks

### Aggregations
```sql
STRING_AGG(column, ', ')    -- Combine rows: "A, B, C"
COUNT(*)                    -- Count rows
AVG(column)                 -- Average
```

### Window Functions
```sql
EXTRACT(YEAR FROM date)     -- Get year from date
COALESCE(val, 'default')    -- Use default if NULL
```

### Joins
```sql
LEFT JOIN                    -- Keep all left rows
INNER JOIN                   -- Only matching rows
```

---

## 📊 DATABASE SCHEMAS

After running the pipeline:

```
destination_db
├── public                  (Raw data from source)
│   ├── users
│   ├── films
│   ├── film_category
│   ├── actors
│   └── film_actors
│
├── staging                 (Cleaned data - VIEWs)
│   ├── stg_users
│   ├── stg_films
│   ├── stg_film_category
│   ├── stg_actors
│   └── stg_film_actors
│
└── analytics               (Business data - TABLEs)
    ├── film_analytics
    ├── category_performance
    └── user_demographics
```

---

## 🚀 RUNNING THE PIPELINE

### Automatic (via Airflow)
1. Start services: `docker-compose up -d`
2. Open http://localhost:8080
3. Enable DAG and it runs on schedule

### Manual (testing)
```bash
# Run ELT script
python elt_script/elt_script.py

# Run dbt
cd custom_postgres
dbt run --profiles-dir .

# Run specific model
dbt run --select film_analytics
```

---

## 💡 TROUBLESHOOTING TIPS

### Check if services are running
```bash
docker ps
```

### View logs
```bash
docker-compose logs -f airflow_scheduler
docker-compose logs -f airflow_webserver
```

### Connect to database
```bash
# From your machine
psql -h localhost -p 5434 -U postgres -d destination_db

# List all tables
\dt analytics.*
```

### Debug dbt
```bash
dbt debug --profiles-dir custom_postgres
```

---

## 📖 FURTHER LEARNING

- **PostgreSQL**: Learn SQL queries and database concepts
- **dbt**: Master data transformations and testing
- **Airflow**: Understand DAGs, operators, and scheduling
- **Docker**: Learn containerization and networking

**Recommended Next Steps**:
1. Modify existing models
2. Add new transformations
3. Create custom tests
4. Add more data sources
5. Build dashboards with your analytics tables

---

Good luck with your data engineering journey! 🎉
