<div align="center">

# 🚀 Modern ELT Data Pipeline

### Production-Ready Data Engineering with Airflow, dbt & PostgreSQL

[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Apache Airflow](https://img.shields.io/badge/Apache%20Airflow-017CEE?style=for-the-badge&logo=Apache%20Airflow&logoColor=white)](https://airflow.apache.org/)
[![dbt](https://img.shields.io/badge/dbt-FF694B?style=for-the-badge&logo=dbt&logoColor=white)](https://www.getdbt.com/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)

*A complete, automated data engineering pipeline showcasing modern ELT practices with orchestration, transformation, and monitoring.*

[Features](#-features) • [Quick Start](#-quick-start) • [Architecture](#-architecture) • [Documentation](#-documentation) • [Demo](#-demo)

</div>

---

## 📋 Table of Contents

- [About](#-about-the-project)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Architecture](#-architecture)
- [Quick Start](#-quick-start)
- [Project Structure](#-project-structure)
- [Usage](#-usage)
- [Data Models](#-data-models)
- [Monitoring](#-monitoring)
- [Documentation](#-documentation)
- [Troubleshooting](#-troubleshooting)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🎯 About The Project

This project demonstrates a **complete, production-ready data engineering pipeline** for a movie streaming/rental service. It showcases modern data engineering practices including:

- 📊 **ELT Architecture** - Extract, Load, Transform pattern
- 🔄 **Workflow Orchestration** - Apache Airflow with CRON scheduling
- 🛠️ **SQL Transformations** - dbt (data build tool) for analytics
- 🐳 **Containerization** - Fully Dockerized for portability
- ✅ **Data Quality** - Automated testing and validation
- 📈 **Monitoring** - Airflow UI for pipeline observability

### 🎬 What It Does

1. **Extracts** data from a source PostgreSQL database (movie catalog, users, actors)
2. **Loads** the raw data into a destination data warehouse
3. **Transforms** data using dbt into analytics-ready datasets
4. **Orchestrates** the entire pipeline with Airflow on a scheduled basis
5. **Tests** data quality automatically after each transformation
6. **Monitors** pipeline health through Airflow's web interface

---

## ✨ Features

### 🔧 Pipeline Components

- ✅ **Automated ELT Process** - Scheduled data extraction and loading
- ✅ **SQL-Based Transformations** - Maintainable dbt models
- ✅ **Layered Architecture** - Staging → Marts pattern
- ✅ **Data Quality Tests** - Automated uniqueness, null checks, relationships
- ✅ **CRON Scheduling** - Daily automated runs at 2 AM
- ✅ **Retry Logic** - Automatic retries on failures
- ✅ **Incremental Builds** - Efficient processing of only changed data
- ✅ **Documentation Generation** - Auto-generated data docs
- ✅ **Lineage Tracking** - Visual representation of data dependencies

### 📊 Analytics Tables

- **Film Analytics** - Comprehensive movie metrics with quality/price tiers
- **Category Performance** - Genre-level aggregations and insights
- **User Demographics** - Age segmentation and user analysis

---

## 🛠️ Tech Stack

<table>
<tr>
<td align="center" width="25%">
<img src="https://www.vectorlogo.zone/logos/docker/docker-icon.svg" width="48" height="48" alt="Docker" />
<br><strong>Docker</strong>
<br><sub>Containerization</sub>
</td>
<td align="center" width="25%">
<img src="https://www.svgrepo.com/show/353380/airflow.svg" width="48" height="48" alt="Airflow" />
<br><strong>Apache Airflow</strong>
<br><sub>Orchestration</sub>
</td>
<td align="center" width="25%">
<img src="https://seeklogo.com/images/D/dbt-logo-500AB0BAA7-seeklogo.com.png" width="48" height="48" alt="dbt" />
<br><strong>dbt</strong>
<br><sub>Transformation</sub>
</td>
<td align="center" width="25%">
<img src="https://www.vectorlogo.zone/logos/postgresql/postgresql-icon.svg" width="48" height="48" alt="PostgreSQL" />
<br><strong>PostgreSQL</strong>
<br><sub>Data Warehouse</sub>
</td>
</tr>
<tr>
<td align="center" width="25%">
<img src="https://www.vectorlogo.zone/logos/python/python-icon.svg" width="48" height="48" alt="Python" />
<br><strong>Python</strong>
<br><sub>Scripting</sub>
</td>
<td align="center" width="25%">
<img src="https://www.vectorlogo.zone/logos/gnu_bash/gnu_bash-icon.svg" width="48" height="48" alt="Bash" />
<br><strong>Bash</strong>
<br><sub>Automation</sub>
</td>
<td align="center" width="25%">
<img src="https://cdn.worldvectorlogo.com/logos/sql-database-generic.svg" width="48" height="48" alt="SQL" />
<br><strong>SQL</strong>
<br><sub>Analytics</sub>
</td>
<td align="center" width="25%">
<img src="https://www.vectorlogo.zone/logos/yaml/yaml-icon.svg" width="48" height="48" alt="YAML" />
<br><strong>YAML</strong>
<br><sub>Configuration</sub>
</td>
</tr>
</table>

## 🏗️ Architecture

```
┌──────────────────┐
│  Source DB       │  Port 5433
│  (PostgreSQL)    │
└────────┬─────────┘
         │
         │ Orchestrated by Airflow
         │ (CRON: Daily @ 2 AM)
         ↓
    [ELT Script]
    pg_dump → psql
         │
         ↓
┌──────────────────────────────────────┐
│  Destination DB     Port 5434        │
│  (PostgreSQL)                        │
│  ┌─────────────────────────────┐    │
│  │ public schema (raw data)    │    │
│  └──────────┬──────────────────┘    │
│             │                        │
│             │ dbt transformations    │
│             ↓                        │
│  ┌─────────────────────────────┐    │
│  │ analytics schema            │    │
│  │  - film_analytics           │    │
│  │  - category_performance     │    │
│  │  - user_demographics        │    │
│  └─────────────────────────────┘    │
└──────────────────────────────────────┘

All orchestrated by:
┌──────────────────┐
│  Apache Airflow  │  Port 8080
│  - Scheduler     │
│  - Web UI        │
│  - DAG Executor  │
└──────────────────┘
```

## 📁 Repository Structure

```
custom-elt-project/
├── docker-compose.yaml          # Orchestrates all services
├── source_db_init/
│   └── init.sql                 # Sample data (users, films, actors)
├── elt_script/
│   ├── Dockerfile               # Python environment for ELT
│   └── elt_script.py            # Extract & Load logic
├── airflow/
│   ├── dags/
│   │   ├── elt_pipeline_dag.py      # Complete ELT + dbt DAG
│   │   └── daily_elt_cron.py        # Simple CRON scheduled DAG
│   ├── logs/                        # Airflow logs
│   ├── plugins/                     # Custom Airflow plugins
│   └── requirements.txt             # Airflow dependencies
├── custom_postgres/             # dbt project
│   ├── models/
│   │   ├── staging/             # Clean raw data (views)
│   │   └── marts/               # Business analytics (tables)
│   ├── dbt_project.yml          # dbt configuration
│   ├── profiles.yml             # Database connections
│   └── DBT_README.md            # dbt documentation
├── sample_queries.sql           # Example SQL queries
├── COMPLETE_GUIDE.md            # Detailed documentation
└── ARCHITECTURE.md              # Architecture diagrams
```

---

## 🚀 Quick Start

### Prerequisites

Before you begin, ensure you have:

- 🐳 [Docker Desktop](https://www.docker.com/products/docker-desktop) installed
- 🔧 Docker Compose (included with Docker Desktop)
- 💾 8GB RAM minimum
- 💻 Windows, macOS, or Linux

### 🎬 Installation

**1️⃣ Clone the Repository**

```bash
git clone https://github.com/ayushh9999/Airflow-Dbt-Data-Pipeline.git
cd Airflow-Dbt-Data-Pipeline
```

**2️⃣ Start All Services**

```bash
# Option 1: Quick start script (Windows)
.\start.ps1

# Option 2: Manual start
docker-compose up -d
```

**3️⃣ Wait for Initialization** ⏳

Services take ~2-3 minutes to fully start. You'll see:

```
✅ source_postgres         - Started
✅ destination_postgres    - Started
✅ airflow_postgres        - Started
✅ airflow_webserver       - Started
✅ airflow_scheduler       - Started
```

**4️⃣ Access Airflow UI** 🎨

Open your browser and navigate to:

```
🌐 URL:      http://localhost:8080
👤 Username: airflow
🔑 Password: airflow
```

**5️⃣ Trigger the Pipeline** ▶️

1. Navigate to **DAGs** in Airflow UI
2. Find `elt_pipeline_with_dbt`
3. Toggle it **ON** (unpause)
4. Click the **▶️ Play button** to run manually

Or wait for automatic execution at **2 AM daily**! 🌙

**6️⃣ View the Results** 📊

Connect to the data warehouse:

```
Host:     localhost
Port:     5434
Database: destination_db
Username: postgres
Password: secret
```

Query your analytics:

```sql
-- Top-rated films by category
SELECT * FROM analytics.category_performance
ORDER BY avg_rating DESC;

-- All films with enriched data
SELECT * FROM analytics.film_analytics
LIMIT 10;

-- User demographics
SELECT age_group, COUNT(*) 
FROM analytics.user_demographics
GROUP BY age_group;
```

---

## 🎯 Services & Ports

| Service | Port | Access | Credentials |
|---------|------|--------|-------------|
| 🎨 **Airflow UI** | 8080 | http://localhost:8080 | `airflow` / `airflow` |
| 📊 **Source DB** | 5433 | localhost:5433 | `postgres` / `secret` |
| 🏢 **Destination DB** | 5434 | localhost:5434 | `postgres` / `secret` |
| 🛢️ **Airflow DB** | 5435 | localhost:5435 | `airflow` / `airflow` |

---

## 📊 Data Models

### 🗄️ Source Data (Public Schema)

The pipeline starts with a movie database containing:

| Table | Description | Records |
|-------|-------------|---------|
| `users` | User profiles with demographics | 14 |
| `films` | Movie catalog with ratings & pricing | 20 |
| `film_category` | Genre classifications | 40+ |
| `actors` | Actor information | 20 |
| `film_actors` | Film-actor relationships | 20+ |

### 🔄 Staging Layer (Views)

Clean, standardized views of raw data:

- `stg_users` - User profiles with calculated age
- `stg_films` - Films with extracted year & content category
- `stg_film_category` - Genre mappings
- `stg_actors` - Actor data
- `stg_film_actors` - Relationships

### 📈 Analytics Layer (Tables)

Business-ready datasets for analysis:

#### 🎬 **film_analytics**
Comprehensive film metrics including:
- ✨ Quality tiers (Excellent, Very Good, Good, Average)
- 💰 Price tiers (Premium, Standard, Budget)
- 🎭 Actor counts and aggregated genres
- 📅 Release year and content categories

#### 📊 **category_performance**
Genre-level insights:
- 🎯 Total films per category
- ⭐ Average ratings and prices
- 📈 Quality distribution (excellent/very good/good)
- 📅 Earliest and latest film years

#### 👥 **user_demographics**
User segmentation:
- 👶 Age groups (18-24, 25-34, 35-44, 45-54, 55+)
- 🎯 Demographic segments (Young Adult, Adult, Senior)
- 📧 Contact information

---

## � Usage

### 🎮 Running Different Components

#### Run Complete Pipeline
```bash
# Via Airflow (Recommended)
# Go to http://localhost:8080 and trigger DAG

# Or via CLI
docker exec airflow_webserver airflow dags trigger elt_pipeline_with_dbt
```

#### Run Only dbt Transformations
```bash
docker exec airflow_scheduler bash -c \
  "cd /opt/airflow/dbt && dbt run --profiles-dir /opt/airflow/dbt"
```

#### Run Specific dbt Model
```bash
docker exec airflow_scheduler bash -c \
  "cd /opt/airflow/dbt && dbt run --select film_analytics --profiles-dir /opt/airflow/dbt"
```

#### Run Data Quality Tests
```bash
docker exec airflow_scheduler bash -c \
  "cd /opt/airflow/dbt && dbt test --profiles-dir /opt/airflow/dbt"
```

### 📊 Sample Analytics Queries

```sql
-- 🏆 Top 10 highest-rated films
SELECT title, user_rating, genres, price
FROM analytics.film_analytics
ORDER BY user_rating DESC
LIMIT 10;

-- 💰 Revenue analysis by price tier
SELECT 
    price_tier,
    COUNT(*) as film_count,
    ROUND(AVG(user_rating), 2) as avg_rating,
    ROUND(AVG(price), 2) as avg_price
FROM analytics.film_analytics
GROUP BY price_tier
ORDER BY avg_price DESC;

-- 🎭 Films with most actors
SELECT title, actor_count, lead_actors, quality_tier
FROM analytics.film_analytics
ORDER BY actor_count DESC
LIMIT 5;

-- 📈 Category performance comparison
SELECT 
    category_name,
    total_films,
    avg_rating,
    excellent_films,
    ROUND(100.0 * excellent_films / total_films, 1) as pct_excellent
FROM analytics.category_performance
ORDER BY avg_rating DESC;

-- 👥 User age distribution
SELECT 
    age_group,
    COUNT(*) as users,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 1) as percentage
FROM analytics.user_demographics
GROUP BY age_group
ORDER BY age_group;
```

---

## 📸 Demo

### Airflow Pipeline DAG

```
┌─────────────────┐
│ wait_for_postgres │
└────────┬──────────┘
         │
         ↓
┌─────────────────┐
│  run_elt_script │ ← Extract & Load
└────────┬──────────┘
         │
         ↓
┌─────────────────┐
│    dbt_deps     │ ← Install dependencies
└────────┬──────────┘
         │
         ↓
┌─────────────────┐
│     dbt_run     │ ← Run transformations
└────────┬──────────┘
         │
         ↓
┌─────────────────┐
│    dbt_test     │ ← Data quality tests
└────────┬──────────┘
         │
         ↓
┌─────────────────┐
│ dbt_docs_generate│ ← Generate documentation
└───────────────────┘
```

### Data Lineage

```
Source Tables          Staging Models        Mart Models
─────────────          ──────────────        ───────────

   users     ────────►   stg_users   ──────► user_demographics
                                       
   films     ────────►   stg_films   ──────┐
                                             │
film_category ──────► stg_film_category ────┤
                                             ├──► film_analytics
   actors    ────────►   stg_actors  ───────┤
                                             │
film_actors  ──────► stg_film_actors ───────┘
                          │
                          └──────────────────► category_performance
```

---

## � Monitoring

### Airflow UI Dashboard

Access comprehensive monitoring at **http://localhost:8080**

**Features:**
- 📊 **DAG View** - Visual pipeline representation
- 📈 **Graph View** - Task dependencies and status
- 📝 **Task Logs** - Detailed execution logs
- ⏱️ **Duration** - Task execution times
- 🔄 **Retry History** - Failed attempts and retries
- 📧 **Alerts** - Email notifications (configurable)

### Key Metrics to Monitor

| Metric | Location | Description |
|--------|----------|-------------|
| DAG Success Rate | Dashboard | % of successful runs |
| Task Duration | Graph View | Execution time per task |
| Data Quality Tests | dbt logs | Passed/failed tests |
| Row Counts | Logs | Records processed |

### Checking Pipeline Health

```bash
# View all logs
docker-compose logs -f

# Specific service logs
docker-compose logs -f airflow_scheduler
docker-compose logs -f airflow_webserver

# Check DAG status
docker exec airflow_webserver airflow dags list

# View task status
docker exec airflow_webserver airflow tasks list elt_pipeline_with_dbt
```

---

## 🛠️ Customization

### Adding New Data Sources

1. Add database service in `docker-compose.yaml`
2. Update `elt_script.py` with new extraction logic
3. Create dbt staging models for new tables
4. Build mart models using new data
5. Add tasks to Airflow DAG

### Changing Schedule

Edit `airflow/dags/daily_elt_cron.py`:

```python
# Current: Daily at 2 AM
schedule_interval='0 2 * * *'

# Change to hourly
schedule_interval='@hourly'

# Every 15 minutes
schedule_interval='*/15 * * * *'

# Every Monday at 9 AM
schedule_interval='0 9 * * 1'
```

### Adding Data Quality Tests

In `custom_postgres/models/marts/schema.yml`:

```yaml
columns:
  - name: film_id
    tests:
      - unique
      - not_null
      - relationships:
          to: ref('stg_films')
          field: film_id
```

## 🧪 Data Quality Testing

dbt automatically tests for:
- ✅ Unique primary keys
- ✅ Not null constraints
- ✅ Foreign key relationships
- ✅ Data integrity

View test results:
```bash
dbt test
```

## 📚 Technologies Used

- **Docker & Docker Compose** - Containerization and orchestration
- **PostgreSQL 15** - Source, destination, and Airflow databases
- **Python 3.11** - ELT scripting and Airflow
- **Apache Airflow 2.10** - Workflow orchestration and scheduling
- **dbt 1.10** - Data transformations and testing
- **SQL** - Data modeling and analytics
- **CRON** - Scheduled job execution

## 🎓 Learning Objectives

This project demonstrates:
- ✅ Modern ELT architecture (vs traditional ETL)
- ✅ Workflow orchestration with Apache Airflow
- ✅ CRON-based job scheduling
- ✅ Containerized data pipelines
- ✅ Infrastructure as Code with Docker Compose
- ✅ SQL-based transformations with dbt
- ✅ Automated data quality testing
- ✅ Layered data architecture (staging → marts)
- ✅ Pipeline monitoring and observability
- ✅ Version-controlled analytics
- ✅ Production-ready patterns

---

## � Documentation

### 📖 Available Guides

| Document | Description |
|----------|-------------|
| [COMPLETE_GUIDE.md](COMPLETE_GUIDE.md) | 📘 Step-by-step pipeline walkthrough |
| [CODE_EXPLAINED.md](CODE_EXPLAINED.md) | 🔍 In-depth code explanations |
| [ARCHITECTURE.md](ARCHITECTURE.md) | 🏗️ System architecture diagrams |
| [CHEAT_SHEET.md](CHEAT_SHEET.md) | ⚡ Quick reference guide |
| [sample_queries.sql](sample_queries.sql) | 💡 Example SQL queries |

### 🎓 Learning Path

**Beginners:**
1. Start with this README for overview
2. Read `CODE_EXPLAINED.md` for concepts
3. Use `CHEAT_SHEET.md` for commands

**Intermediate:**
1. Explore `ARCHITECTURE.md` for design
2. Modify dbt models in `custom_postgres/models/`
3. Add custom DAGs in `airflow/dags/`

**Advanced:**
1. Add new data sources
2. Implement incremental models
3. Add Airbyte connectors
4. Deploy to cloud (AWS, GCP, Azure)

---

## 🐛 Troubleshooting

### Common Issues & Solutions

#### � Port Already in Use
```bash
# Find and kill process using port 8080
# Windows
netstat -ano | findstr :8080
taskkill /PID <PID> /F

# Linux/Mac
lsof -ti:8080 | xargs kill -9
```

#### 🔴 Container Won't Start
```bash
# Check Docker is running
docker ps

# View error logs
docker-compose logs service_name

# Restart specific service
docker-compose restart service_name

# Full reset
docker-compose down
docker system prune -a  # Careful: removes all unused containers
docker-compose up -d
```

#### 🔴 DAG Not Appearing
```bash
# Check for Python errors
docker exec airflow_scheduler airflow dags list-import-errors

# Refresh DAGs
docker exec airflow_scheduler airflow dags reserialize
```

#### 🔴 Database Connection Failed
```bash
# Test PostgreSQL connectivity
docker exec airflow_scheduler pg_isready -h destination_postgres -U postgres

# Check if database is running
docker ps | grep postgres
```

#### 🔴 Out of Memory
- Increase Docker memory limit (Docker Desktop → Settings → Resources)
- Disable Airbyte if enabled
- Reduce Airflow parallelism in `airflow.cfg`

### 🆘 Getting Help

- 📝 Check [TROUBLESHOOTING](COMPLETE_GUIDE.md#-monitoring--debugging) section
- 💬 Open an [Issue](https://github.com/ayushh9999/Airflow-Dbt-Data-Pipeline/issues)
- 📧 Contact: [Your Email]

---

## 🤝 Contributing

Contributions are welcome! Here's how:

### 🍴 Fork & Clone
```bash
git clone https://github.com/ayushh9999/Airflow-Dbt-Data-Pipeline.git
cd Airflow-Dbt-Data-Pipeline
```

### 🔧 Make Changes
- Add new features
- Improve documentation
- Fix bugs
- Add tests

### 📤 Submit Pull Request
1. Create feature branch: `git checkout -b feature/AmazingFeature`
2. Commit changes: `git commit -m 'Add AmazingFeature'`
3. Push to branch: `git push origin feature/AmazingFeature`
4. Open Pull Request

### 💡 Contribution Ideas
- Add more dbt models
- Implement data lineage visualization
- Add CI/CD pipeline
- Create Airbyte connectors
- Add monitoring dashboards
- Improve documentation

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🌟 Acknowledgments

- **Apache Airflow** - Workflow orchestration framework
- **dbt** - Data transformation tool
- **PostgreSQL** - Robust database system
- **Docker** - Containerization platform
- Inspired by modern data engineering best practices

---

## � Contact

**Ayush Mondal**

- 🐙 GitHub: [@ayushh9999](https://github.com/ayushh9999)
- 💼 LinkedIn: [Your LinkedIn]
- 📧 Email: [Your Email]

---

<div align="center">

### ⭐ Star this repo if you found it helpful!

### 🔄 Fork it to build your own data pipeline!

**Made with ❤️ and lots of ☕**

[⬆ Back to Top](#-modern-elt-data-pipeline)

</div>