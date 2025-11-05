# 🚀 QUICK REFERENCE CHEAT SHEET

## 🎯 One-Command Startup
```powershell
docker-compose up -d        # Start everything
```

## 📊 Access Points

| Service | URL/Connection | Credentials |
|---------|---------------|-------------|
| Airflow UI | http://localhost:8080 | airflow / airflow |
| Source DB | localhost:5433 | postgres / secret |
| Destination DB | localhost:5434 | postgres / secret |
| Airflow DB | localhost:5435 | airflow / airflow |

---

## 🔧 Common Commands

### Docker
```powershell
docker-compose up -d              # Start all services
docker-compose down               # Stop all services
docker-compose logs -f            # View all logs
docker-compose logs -f airflow_scheduler  # Specific service
docker ps                         # List running containers
docker exec -it airflow_webserver bash    # Enter container
```

### Airflow
```powershell
# Trigger DAG manually
docker exec airflow_webserver airflow dags trigger elt_pipeline_with_dbt

# List all DAGs
docker exec airflow_webserver airflow dags list

# Test a specific task
docker exec airflow_webserver airflow tasks test elt_pipeline_with_dbt dbt_run 2024-01-01
```

### dbt (Inside Airflow Container)
```powershell
# Run all models
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt"

# Run specific model
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt run --select film_analytics --profiles-dir /opt/airflow/dbt"

# Run tests
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt test --profiles-dir /opt/airflow/dbt"

# Generate documentation
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt docs generate --profiles-dir /opt/airflow/dbt"
```

### PostgreSQL
```powershell
# Connect to destination database
docker exec -it destination_postgres psql -U postgres -d destination_db

# Inside psql:
\dt analytics.*         # List analytics tables
\dv staging.*          # List staging views
\d+ analytics.film_analytics  # Describe table structure
SELECT * FROM analytics.film_analytics LIMIT 5;  # Query data
\q                     # Exit psql
```

---

## 📁 File Locations

### Configuration Files
```
docker-compose.yaml              # All services configuration
custom_postgres/dbt_project.yml  # dbt project config
custom_postgres/profiles.yml     # Database connections
```

### Code Files
```
elt_script/elt_script.py                  # Extract & Load logic
airflow/dags/elt_pipeline_dag.py          # Complete pipeline
airflow/dags/daily_elt_cron.py            # CRON scheduled job
custom_postgres/models/staging/*.sql      # Staging models
custom_postgres/models/marts/*.sql        # Mart models
```

### Generated Files
```
airflow/logs/                    # Airflow execution logs
custom_postgres/target/          # dbt compiled SQL
custom_postgres/logs/            # dbt logs
```

---

## 🔍 Common SQL Queries

### Check Data Pipeline Status
```sql
-- Count records in raw tables
SELECT 'films' as table_name, COUNT(*) FROM public.films
UNION ALL
SELECT 'users', COUNT(*) FROM public.users;

-- Check transformed tables
SELECT * FROM analytics.film_analytics LIMIT 10;
SELECT * FROM analytics.category_performance ORDER BY avg_rating DESC;
SELECT * FROM analytics.user_demographics;
```

### Verify dbt Transformations
```sql
-- Compare raw vs transformed
SELECT COUNT(*) as raw_count FROM public.films;
SELECT COUNT(*) as transformed_count FROM analytics.film_analytics;

-- Check quality tiers distribution
SELECT quality_tier, COUNT(*) 
FROM analytics.film_analytics 
GROUP BY quality_tier;
```

---

## 🐛 Troubleshooting

### Service Won't Start
```powershell
# Check Docker is running
docker ps

# View error logs
docker-compose logs service_name

# Restart specific service
docker-compose restart service_name

# Full reset
docker-compose down
docker-compose up -d
```

### DAG Not Appearing in Airflow
```powershell
# Check for errors
docker exec airflow_scheduler airflow dags list-import-errors

# Refresh DAGs
docker exec airflow_scheduler airflow dags reserialize
```

### Database Connection Issues
```powershell
# Test connection from inside container
docker exec airflow_scheduler pg_isready -h destination_postgres -U postgres

# Check if database is up
docker exec destination_postgres psql -U postgres -c "SELECT version();"
```

### dbt Errors
```powershell
# Debug connection
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt debug --profiles-dir /opt/airflow/dbt"

# Validate models
docker exec airflow_scheduler bash -c "cd /opt/airflow/dbt && dbt parse --profiles-dir /opt/airflow/dbt"
```

---

## ⏰ CRON Schedule Quick Reference

```
* * * * *     = Every minute
*/5 * * * *   = Every 5 minutes
0 * * * *     = Every hour
0 2 * * *     = 2 AM daily
0 9 * * 1     = 9 AM every Monday
0 0 1 * *     = Midnight on 1st of month

Format: minute hour day month day_of_week
```

### Airflow Presets
```python
'@once'      = Run once
'@hourly'    = Every hour
'@daily'     = Midnight daily
'@weekly'    = Sunday midnight
'@monthly'   = 1st of month midnight
'@yearly'    = Jan 1st midnight
```

---

## 📊 Project Structure Quick View

```
custom-elt-project/
├── docker-compose.yaml          ← Start here to understand services
├── elt_script/elt_script.py     ← Extract & Load logic
├── airflow/dags/*.py            ← Orchestration logic
├── custom_postgres/
│   ├── dbt_project.yml          ← dbt configuration
│   ├── profiles.yml             ← Database connections
│   └── models/
│       ├── staging/*.sql        ← Data cleaning
│       └── marts/*.sql          ← Business logic
└── source_db_init/init.sql      ← Sample data
```

---

## 🎯 Workflow Summary

```
1. Docker Compose → Starts all services
2. Source DB → Initializes with sample data
3. Airflow Scheduler → Monitors for scheduled runs
4. DAG Triggered → Starts pipeline execution
5. ELT Script → Copies data source → destination
6. dbt → Transforms data into analytics tables
7. Tests Run → Validates data quality
8. Complete ✅ → Query analytics tables
```

---

## 💡 Pro Tips

1. **Always check logs first** when debugging
2. **Use `--target local`** when running dbt from your machine
3. **DAGs must be valid Python** - check syntax before saving
4. **Port conflicts?** Change ports in docker-compose.yaml
5. **Low on memory?** Disable Airbyte or reduce Airflow workers

---

## 📚 Documentation Files

- `README.md` - Project overview
- `COMPLETE_GUIDE.md` - Detailed walkthrough
- `ARCHITECTURE.md` - System architecture
- `CODE_EXPLAINED.md` - In-depth code explanations
- `sample_queries.sql` - Example queries

---

**Keep this file handy for quick reference!** 📌
