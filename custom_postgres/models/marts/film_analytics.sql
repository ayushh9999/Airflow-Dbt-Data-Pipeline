{# ============================================================================
   FILM ANALYTICS - MART MODEL
   
   Purpose: Create a comprehensive, analytics-ready view of all films with
            enriched information from multiple tables
   
   Materialization: TABLE (for fast query performance)
   
   This model demonstrates:
   - Using CTEs (Common Table Expressions) for organization
   - Aggregating data from multiple sources
   - Creating business-friendly categorizations
   - Using ref() to reference other dbt models (creates dependencies)
   
   Usage: SELECT * FROM analytics.film_analytics
   ============================================================================ #}

-- Configure this model to be materialized as a physical table
{{ config(materialized='table') }}

{# ---------------------------------------------------------------------------
   CTE 1: FILM_BASE
   Get cleaned film data from staging layer
   ref() creates a dependency: this model waits for stg_films to run first
   --------------------------------------------------------------------------- #}
WITH film_base AS (
    SELECT * FROM {{ ref('stg_films') }}
),

{# ---------------------------------------------------------------------------
   CTE 2: CATEGORIES
   Aggregate all genres/categories for each film into a single row
   STRING_AGG: Combines multiple rows into comma-separated list
   --------------------------------------------------------------------------- #}
categories AS (
    SELECT 
        film_id,
        -- Combine all categories into one string: "Action, Drama, Thriller"
        STRING_AGG(category_name, ', ' ORDER BY category_name) as categories,
        -- Count how many categories each film has
        COUNT(*) as category_count
    FROM {{ ref('stg_film_category') }}
    GROUP BY film_id
),

{# ---------------------------------------------------------------------------
   CTE 3: ACTORS
   Aggregate actor information for each film
   --------------------------------------------------------------------------- #}
actors AS (
    SELECT 
        fa.film_id,
        -- Count total actors in each film
        COUNT(*) as actor_count,
        -- Combine actor names into comma-separated list
        STRING_AGG(a.actor_name, ', ' ORDER BY a.actor_name) as actors
    FROM {{ ref('stg_film_actors') }} fa
    JOIN {{ ref('stg_actors') }} a ON fa.actor_id = a.actor_id
    GROUP BY fa.film_id
)

{# ---------------------------------------------------------------------------
   FINAL SELECT
   Combine all CTEs into final enriched dataset
   LEFT JOIN: Keep all films even if they have no categories/actors
   COALESCE: Provide default values for NULL (missing data)
   --------------------------------------------------------------------------- #}
SELECT 
    -- Core film information
    f.film_id,
    f.title,
    f.release_date,
    f.release_year,
    f.price,
    f.rating,
    f.content_category,
    f.user_rating,
    
    -- Enriched information from other tables
    -- COALESCE: If no categories, show 'Uncategorized' instead of NULL
    COALESCE(c.categories, 'Uncategorized') as genres,
    COALESCE(c.category_count, 0) as genre_count,
    COALESCE(a.actor_count, 0) as actor_count,
    COALESCE(a.actors, 'Unknown') as lead_actors,
    
    -- BUSINESS LOGIC: Create quality tiers based on ratings
    -- Makes data easier to understand for non-technical users
    CASE 
        WHEN f.user_rating >= 4.5 THEN 'Excellent'   -- Top tier (4.5+)
        WHEN f.user_rating >= 4.0 THEN 'Very Good'   -- High quality (4.0-4.5)
        WHEN f.user_rating >= 3.5 THEN 'Good'        -- Above average (3.5-4.0)
        ELSE 'Average'                               -- Below 3.5
    END as quality_tier,
    
    -- BUSINESS LOGIC: Create price tiers for segmentation
    CASE
        WHEN f.price >= 12.00 THEN 'Premium'         -- $12+
        WHEN f.price >= 10.00 THEN 'Standard'        -- $10-12
        ELSE 'Budget'                                -- Under $10
    END as price_tier
    
FROM film_base f
LEFT JOIN categories c ON f.film_id = c.film_id    -- Add category info
LEFT JOIN actors a ON f.film_id = a.film_id        -- Add actor info

{# ---------------------------------------------------------------------------
   Result: One row per film with all enriched information
   Example output:
   
   film_id | title      | genres        | quality_tier | price_tier | actor_count
   --------|------------|---------------|--------------|------------|------------
   1       | Inception  | Sci-Fi, Thriller | Excellent | Premium    | 5
   --------------------------------------------------------------------------- #}
