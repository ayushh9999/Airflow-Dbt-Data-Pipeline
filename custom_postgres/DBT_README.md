# dbt Transformations for Custom ELT Project

This dbt project transforms raw movie and user data into analytics-ready datasets.

## Project Structure

```
custom_postgres/
├── models/
│   ├── staging/          # Clean, standardized views of raw data
│   │   ├── stg_films.sql
│   │   ├── stg_users.sql
│   │   ├── stg_film_category.sql
│   │   ├── stg_actors.sql
│   │   ├── stg_film_actors.sql
│   │   └── sources.yml
│   └── marts/            # Business logic and analytics
│       ├── film_analytics.sql
│       ├── category_performance.sql
│       ├── user_demographics.sql
│       └── schema.yml
├── dbt_project.yml
└── profiles.yml
```

## Models

### Staging Models (Views)
- **stg_films**: Cleaned film data with calculated fields (release year, content category)
- **stg_users**: User profiles with derived age information
- **stg_film_category**: Film genre mappings
- **stg_actors**: Actor information
- **stg_film_actors**: Film-actor relationships

### Mart Models (Tables)
- **film_analytics**: Comprehensive film analytics with:
  - Genre aggregation
  - Actor counts
  - Quality tiers (Excellent, Very Good, Good, Average)
  - Price tiers (Premium, Standard, Budget)
  
- **category_performance**: Genre-level metrics including:
  - Film counts per category
  - Average ratings and prices
  - Quality distribution
  
- **user_demographics**: User segmentation by:
  - Age groups (18-24, 25-34, etc.)
  - Demographic segments (Young Adult, Adult, Senior)

## Running dbt

### With Docker (Automated)
```bash
docker-compose up
```
This will run the full pipeline:
1. Initialize source database
2. Copy data to destination
3. Run dbt transformations
4. Execute data quality tests

### Local Development
```bash
# Navigate to dbt project
cd custom_postgres

# Install dependencies
dbt deps

# Run all models
dbt run

# Run tests
dbt test

# Generate documentation
dbt docs generate
dbt docs serve
```

### Specific Commands
```bash
# Run only staging models
dbt run --select staging

# Run only marts
dbt run --select marts

# Run a specific model
dbt run --select film_analytics

# Run with local profile
dbt run --target local
```

## Data Quality Tests

The project includes tests for:
- Unique constraints on primary keys
- Not null checks on critical fields
- Foreign key relationships
- Data integrity validations

Run tests with:
```bash
dbt test
```

## Profiles

Two profiles are configured:
- **dev**: Uses Docker service names (default for docker-compose)
- **local**: Uses localhost:5434 (for local development)

## Analytics Schema

All transformed tables are created in the `analytics` schema:
- `analytics.stg_*` - Staging views
- `analytics.film_analytics` - Main film analytics table
- `analytics.category_performance` - Category metrics table
- `analytics.user_demographics` - User demographics view

## Querying Transformed Data

After running dbt, connect to the destination database and query:

```sql
-- Get top-rated films by category
SELECT * FROM analytics.category_performance
ORDER BY avg_rating DESC;

-- View premium films with excellent ratings
SELECT title, genres, price, user_rating, quality_tier
FROM analytics.film_analytics
WHERE quality_tier = 'Excellent' AND price_tier = 'Premium';

-- Analyze user age distribution
SELECT age_group, demographic_segment, COUNT(*)
FROM analytics.user_demographics
GROUP BY age_group, demographic_segment;
```
