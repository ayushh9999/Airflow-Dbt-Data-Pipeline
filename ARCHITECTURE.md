# Custom ELT Project Architecture

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                     DOCKER COMPOSE ORCHESTRATION                 │
└─────────────────────────────────────────────────────────────────┘

┌──────────────────────┐
│  Source PostgreSQL   │  Port 5433
│   (source_db)        │
│                      │
│  Tables:             │
│  - users             │
│  - films             │
│  - film_category     │
│  - actors            │
│  - film_actors       │
└──────────┬───────────┘
           │
           │ pg_dump (Extract & Load)
           │
           ↓
┌──────────────────────┐
│    ELT Script        │
│  (Python 3.8)        │
│                      │
│  1. Wait for DB      │
│  2. pg_dump          │
│  3. psql load        │
└──────────┬───────────┘
           │
           ↓
┌──────────────────────────────────────────────────────────────┐
│              Destination PostgreSQL   Port 5434               │
│                    (destination_db)                           │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────────────────────────────────────────────┐    │
│  │            PUBLIC SCHEMA (Raw Data)                  │    │
│  │  - users                                             │    │
│  │  - films                                             │    │
│  │  - film_category                                     │    │
│  │  - actors                                            │    │
│  │  - film_actors                                       │    │
│  └─────────────────┬───────────────────────────────────┘    │
│                    │                                         │
│                    │ dbt Transformations                     │
│                    │                                         │
│                    ↓                                         │
│  ┌─────────────────────────────────────────────────────┐    │
│  │         ANALYTICS SCHEMA (Transformed Data)          │    │
│  │                                                      │    │
│  │  STAGING LAYER (Views):                             │    │
│  │  - stg_films                                        │    │
│  │  - stg_users                                        │    │
│  │  - stg_film_category                                │    │
│  │  - stg_actors                                       │    │
│  │  - stg_film_actors                                  │    │
│  │                                                      │    │
│  │  MARTS LAYER (Tables):                              │    │
│  │  - film_analytics        (Business Logic)           │    │
│  │  - category_performance  (Aggregations)             │    │
│  │  - user_demographics     (Segmentation)             │    │
│  └─────────────────────────────────────────────────────┘    │
│                                                               │
└───────────────────────────────────────────────────────────────┘
           │
           │ SQL Queries
           │
           ↓
┌──────────────────────┐
│   BI Tools /         │
│   Data Analysis      │
│   (pgAdmin, DBeaver, │
│    Python, etc.)     │
└──────────────────────┘
```

## dbt Model Lineage

```
SOURCE TABLES                STAGING MODELS              MART MODELS
(public schema)              (analytics schema)          (analytics schema)

┌────────────┐              ┌────────────┐
│   users    │─────────────>│ stg_users  │──────────┐
└────────────┘              └────────────┘          │
                                                     ↓
                                            ┌────────────────────┐
                                            │ user_demographics  │
                                            └────────────────────┘

┌────────────┐              ┌────────────┐          
│   films    │─────────────>│ stg_films  │──────────┐
└────────────┘              └────────────┘          │
                                                     │
┌────────────────┐          ┌──────────────────┐    │
│ film_category  │────────>│ stg_film_category│────┤
└────────────────┘          └──────────────────┘    │
                                                     │
┌────────────┐              ┌────────────────┐      ↓
│   actors   │────────────>│  stg_actors    │──┐   ┌──────────────────┐
└────────────┘              └────────────────┘  │   │ film_analytics   │
                                                ├──>└──────────────────┘
┌────────────────┐          ┌──────────────────┐│   
│ film_actors    │────────>│ stg_film_actors  ││   
└────────────────┘          └──────────────────┘┘   
                                   │                 
                                   └────────────────>┌───────────────────────┐
                                                     │ category_performance  │
                                                     └───────────────────────┘
```

## Technology Stack

- **Container Orchestration**: Docker Compose
- **Databases**: PostgreSQL 15
- **ELT Scripting**: Python 3.8
- **Transformation**: dbt (data build tool)
- **Version Control**: Git
- **Languages**: SQL, Python, YAML

## Key Features

✅ **Automated Pipeline**: One-command deployment
✅ **Data Quality Tests**: Automated testing with dbt
✅ **Layered Architecture**: Staging → Marts
✅ **Documentation**: Auto-generated dbt docs
✅ **Portable**: Fully containerized
✅ **Scalable**: Easy to add new models
