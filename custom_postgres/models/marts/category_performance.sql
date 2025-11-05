-- Mart model: Category performance metrics
-- Materialized as table for dashboard use

{{ config(materialized='table') }}

WITH films AS (
    SELECT * FROM {{ ref('stg_films') }}
),

categories AS (
    SELECT * FROM {{ ref('stg_film_category') }}
)

SELECT 
    c.category_name,
    COUNT(DISTINCT f.film_id) as total_films,
    ROUND(AVG(f.user_rating), 2) as avg_rating,
    ROUND(AVG(f.price), 2) as avg_price,
    MIN(f.price) as min_price,
    MAX(f.price) as max_price,
    MIN(f.release_year) as earliest_film_year,
    MAX(f.release_year) as latest_film_year,
    -- Quality distribution
    COUNT(*) FILTER (WHERE f.user_rating >= 4.5) as excellent_films,
    COUNT(*) FILTER (WHERE f.user_rating >= 4.0 AND f.user_rating < 4.5) as very_good_films,
    COUNT(*) FILTER (WHERE f.user_rating < 4.0) as good_films
FROM categories c
JOIN films f ON c.film_id = f.film_id
GROUP BY c.category_name
ORDER BY avg_rating DESC, total_films DESC
