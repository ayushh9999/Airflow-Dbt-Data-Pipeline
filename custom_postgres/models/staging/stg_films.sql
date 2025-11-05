{# ============================================================================
   STAGING MODEL: STG_FILMS
   
   Purpose: Clean and standardize raw films data from the source database
   
   Staging Layer Principles:
   - 1:1 relationship with source tables (one staging model per source table)
   - Light transformations: renaming, casting, basic calculations
   - NO business logic (that goes in marts)
   - NO joins with other tables
   - Creates a consistent foundation for downstream models
   
   Materialization: VIEW (always shows current data from source)
   ============================================================================ #}

SELECT
    -- DIRECT COLUMNS: Pass through as-is
    film_id,                        -- Primary key
    title,                          -- Film title
    release_date,                   -- Release date
    price,                          -- Rental/purchase price
    rating,                         -- MPAA rating (G, PG, PG-13, R)
    user_rating,                    -- User rating (1-5 scale)
    
    -- CALCULATED COLUMN: Extract year from date
    -- EXTRACT function pulls just the year portion (e.g., 2010 from 2010-07-16)
    EXTRACT(YEAR FROM release_date) as release_year,
    
    -- DERIVED COLUMN: Create human-friendly content category
    -- CASE statement = if/else logic in SQL
    CASE 
        WHEN rating IN ('G', 'PG', 'PG-13') THEN 'Family Friendly'  -- Safe for families
        WHEN rating = 'R' THEN 'Mature'                             -- Adult content
        ELSE 'Not Rated'                                            -- No rating or other
    END as content_category
    
-- SOURCE: Reference raw table using source() function
-- source() tells dbt:
--   1. Where the data comes from (defined in sources.yml)
--   2. To check if table exists before running
--   3. To track data lineage (what feeds into what)
FROM {{ source('public', 'films') }}

{# ---------------------------------------------------------------------------
   This model creates a VIEW in the database:
   CREATE VIEW staging.stg_films AS SELECT ...
   
   Why a VIEW instead of TABLE?
   - Views are lightweight (just store the SQL query)
   - Always show current data from source
   - Fast to rebuild
   - Staging is about cleaning, not storing
   --------------------------------------------------------------------------- #}
