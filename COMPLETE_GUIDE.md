# Complete Data Engineering Pipeline
## ELT + dbt + Airflow + CRON Jobs

This project demonstrates a complete modern data engineering pipeline with:
- **Extract & Load**: PostgreSQL → PostgreSQL data migration
- **Transform**: dbt for SQL-based transformations
- **Orchestration**: Apache Airflow with CRON scheduling
- **Monitoring**: Airflow UI for pipeline visibility

---

## 🏗️ Architecture

```
┌─────────────────┐
│  Source DB      │ (Port 5433)
│  PostgreSQL     │
└────────┬────────┘
         │
         │ Extract & Load (pg_dump/psql)
         │
         ↓
┌─────────────────┐
│ Destination DB  │ (Port 5434)
│  PostgreSQL     │
└────────┬────────┘
         │
         │ dbt Transformations
         │
         ↓
┌─────────────────┐
│  Analytics      │
│  Schema         │
│  - film_analytics
│  - category_performance
│  - user_demographics
└─────────────────┘

         ↑
         │ Orchestrated by
         │
┌─────────────────┐
│  Airflow        │ (Port 8080)
│  - Daily CRON   │
│  - Monitoring   │
│  - Retries      │
└─────────────────┘
```

---

## 🚀 Quick Start

### 1. Start All Services

```bash
docker-compose up -d
```

This starts:
- ✅ Source PostgreSQL (port 5433)
- ✅ Destination PostgreSQL (port 5434)
- ✅ Airflow PostgreSQL (port 5435)
- ✅ Airflow Webserver (port 8080)
- ✅ Airflow Scheduler

### 2. Access Airflow UI

```
URL: http://localhost:8080
Username: airflow
Password: airflow
```

### 3. Trigger the Pipeline

In Airflow UI:
1. Navigate to **DAGs**
2. Find `elt_pipeline_with_dbt` or `daily_elt_job`
3. Click **Play button** to trigger manually
4. Or wait for scheduled run (daily at 2 AM)

---

## 📊 Services & Ports

| Service | Port | Credentials | Purpose |
|---------|------|-------------|---------|
| Source DB | 5433 | postgres/secret | Raw data source |
| Destination DB | 5434 | postgres/secret | Data warehouse |
| Airflow DB | 5435 | airflow/airflow | Airflow metadata |
| Airflow UI | 8080 | airflow/airflow | Orchestration |

---

## 🔄 Pipeline DAGs

### 1. **elt_pipeline_with_dbt** (Complete Pipeline)

**Schedule**: Daily (`@daily`)

**Tasks**:
1. `wait_for_postgres` - Health check
2. `run_elt_script` - Extract & Load data
3. `dbt_deps` - Install dbt dependencies
4. `dbt_run` - Run transformations
5. `dbt_test` - Data quality tests
6. `dbt_docs_generate` - Generate docs

**Run manually**:
```bash
docker exec airflow_webserver airflow dags trigger elt_pipeline_with_dbt
```

### 2. **daily_elt_job** (Simple CRON)

**Schedule**: CRON `0 2 * * *` (2 AM daily)

**Tasks**:
1. `extract_and_load` - ELT process
2. `dbt_transform` - Transform data
3. `dbt_test` - Test data quality

**Run manually**:
```bash
docker exec airflow_webserver airflow dags trigger daily_elt_job
```

---

## 📅 CRON Schedule Examples

Modify `schedule_interval` in DAG files:

```python
# Every day at 2 AM
schedule_interval='0 2 * * *'

# Every hour
schedule_interval='0 * * * *'

# Every Monday at 9 AM
schedule_interval='0 9 * * 1'

# Every 15 minutes
schedule_interval='*/15 * * * *'

# Use Airflow presets
schedule_interval='@daily'    # Midnight every day
schedule_interval='@hourly'   # Every hour
schedule_interval='@weekly'   # Sunday midnight
```

---

## 🛠️ Useful Commands

### Docker Commands

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f airflow_webserver
docker-compose logs -f airflow_scheduler

# Stop all services
docker-compose down

# Restart a service
docker-compose restart airflow_scheduler
```

### Airflow Commands

```bash
# List all DAGs
docker exec airflow_webserver airflow dags list

# Trigger a DAG
docker exec airflow_webserver airflow dags trigger elt_pipeline_with_dbt

# Test a specific task
docker exec airflow_webserver airflow tasks test elt_pipeline_with_dbt dbt_run 2024-01-01

# List running tasks
docker exec airflow_webserver airflow tasks list elt_pipeline_with_dbt
```

### dbt Commands (in Airflow container)

```bash
# Run all models
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt"

# Run specific model
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt run --select film_analytics --profiles-dir /opt/airflow/dbt"

# Run tests
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt test --profiles-dir /opt/airflow/dbt"
```

---

## 📈 Monitoring & Debugging

### Check Pipeline Status
1. Open Airflow UI: http://localhost:8080
2. Click on DAG name
3. View **Graph**, **Tree**, or **Gantt** view
4. Click on task to see logs

### Common Issues

**Issue**: DAG not appearing in Airflow
```bash
# Check DAG for errors
docker exec airflow_scheduler airflow dags list-import-errors

# Refresh DAGs
docker exec airflow_scheduler airflow dags reserialize
```

**Issue**: Database connection failed
```bash
# Check if databases are running
docker ps

# Test connection
docker exec airflow_scheduler pg_isready -h destination_postgres -U postgres
```

**Issue**: dbt models failing
```bash
# Check dbt debug
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt debug --profiles-dir /opt/airflow/dbt"
```

---

## 🎯 What This Project Demonstrates

✅ **Modern ELT Architecture** - Extract, Load, Transform pattern  
✅ **Infrastructure as Code** - Everything in Docker Compose  
✅ **SQL Transformations** - dbt for data modeling  
✅ **Workflow Orchestration** - Airflow DAGs  
✅ **Scheduling** - CRON-based automation  
✅ **Data Quality** - Automated testing  
✅ **Monitoring** - Airflow UI for observability  
✅ **Scalability** - Easy to add more data sources  

---

## 📚 Learning Resources

- [Apache Airflow Docs](https://airflow.apache.org/docs/)
- [dbt Documentation](https://docs.getdbt.com/)
- [CRON Expression Generator](https://crontab.guru/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)

---

## 🔧 Customization

### Add New Data Sources

1. Add database service in `docker-compose.yaml`
2. Update ELT script or create new one
3. Create dbt models for new data
4. Add tasks to Airflow DAG

### Change Schedule

Edit `schedule_interval` in DAG files:
```python
schedule_interval='0 3 * * *'  # 3 AM daily
```

### Add Data Quality Checks

Add tests in `custom_postgres/models/*/schema.yml`:
```yaml
columns:
  - name: user_id
    tests:
      - unique
      - not_null
      - relationships:
          to: ref('stg_users')
          field: user_id
```

---

## 🎓 Next Steps

1. ✅ Run the pipeline and explore Airflow UI
2. ✅ Query transformed data in analytics schema
3. ✅ Add custom dbt models
4. ✅ Create new Airflow DAGs
5. ✅ Integrate visualization tools (Metabase, Superset)
6. ✅ Add Airbyte for external API ingestion
7. ✅ Implement data lineage tracking

---

## 🤝 Credits

Based on modern data engineering best practices and inspired by industry-standard pipelines.
