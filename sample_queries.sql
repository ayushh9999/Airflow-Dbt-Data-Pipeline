-- Sample Queries for Custom ELT Project
-- Connect to: localhost:5434, database: destination_db, user: postgres, password: secret

-- ========================================
-- 1. CATEGORY PERFORMANCE ANALYSIS
-- ========================================

-- View all category metrics
SELECT 
    category_name,
    total_films,
    avg_rating,
    avg_price,
    excellent_films
FROM analytics.category_performance
ORDER BY avg_rating DESC;

-- Top 5 categories by film count
SELECT 
    category_name,
    total_films,
    avg_rating
FROM analytics.category_performance
ORDER BY total_films DESC
LIMIT 5;


-- ========================================
-- 2. FILM ANALYTICS QUERIES
-- ========================================

-- Find all excellent premium films
SELECT 
    title,
    genres,
    price,
    user_rating,
    quality_tier,
    price_tier,
    actor_count
FROM analytics.film_analytics
WHERE quality_tier = 'Excellent' 
  AND price_tier = 'Premium'
ORDER BY user_rating DESC;

-- Films by release decade
SELECT 
    FLOOR(release_year / 10) * 10 as decade,
    COUNT(*) as film_count,
    ROUND(AVG(user_rating), 2) as avg_rating,
    ROUND(AVG(price), 2) as avg_price
FROM analytics.film_analytics
GROUP BY FLOOR(release_year / 10) * 10
ORDER BY decade;

-- Most expensive films with their ratings
SELECT 
    title,
    price,
    user_rating,
    quality_tier,
    genres
FROM analytics.film_analytics
ORDER BY price DESC
LIMIT 10;

-- Films with most actors
SELECT 
    title,
    actor_count,
    lead_actors,
    user_rating
FROM analytics.film_analytics
ORDER BY actor_count DESC
LIMIT 10;


-- ========================================
-- 3. USER DEMOGRAPHICS ANALYSIS
-- ========================================

-- User distribution by age group
SELECT 
    age_group,
    COUNT(*) as user_count
FROM analytics.user_demographics
GROUP BY age_group
ORDER BY 
    CASE age_group
        WHEN 'Under 18' THEN 1
        WHEN '18-24' THEN 2
        WHEN '25-34' THEN 3
        WHEN '35-44' THEN 4
        WHEN '45-54' THEN 5
        WHEN '55+' THEN 6
        ELSE 7
    END;

-- Demographic segment breakdown
SELECT 
    demographic_segment,
    COUNT(*) as user_count,
    ROUND(AVG(age), 1) as avg_age
FROM analytics.user_demographics
GROUP BY demographic_segment
ORDER BY demographic_segment;

-- Youngest and oldest users
SELECT 
    full_name,
    age,
    age_group,
    email
FROM analytics.user_demographics
ORDER BY age DESC
LIMIT 5;


-- ========================================
-- 4. COMBINED ANALYTICS
-- ========================================

-- Quality tier distribution
SELECT 
    quality_tier,
    COUNT(*) as film_count,
    ROUND(AVG(price), 2) as avg_price
FROM analytics.film_analytics
GROUP BY quality_tier
ORDER BY 
    CASE quality_tier
        WHEN 'Excellent' THEN 1
        WHEN 'Very Good' THEN 2
        WHEN 'Good' THEN 3
        ELSE 4
    END;

-- Price tier distribution
SELECT 
    price_tier,
    COUNT(*) as film_count,
    ROUND(MIN(price), 2) as min_price,
    ROUND(MAX(price), 2) as max_price,
    ROUND(AVG(user_rating), 2) as avg_rating
FROM analytics.film_analytics
GROUP BY price_tier
ORDER BY 
    CASE price_tier
        WHEN 'Premium' THEN 1
        WHEN 'Standard' THEN 2
        WHEN 'Budget' THEN 3
    END;


-- ========================================
-- 5. RAW DATA EXPLORATION (public schema)
-- ========================================

-- All films with their categories and actors
SELECT 
    f.title,
    f.release_date,
    f.price,
    f.user_rating,
    STRING_AGG(DISTINCT fc.category_name, ', ') as categories,
    COUNT(DISTINCT fa.actor_id) as actor_count
FROM public.films f
LEFT JOIN public.film_category fc ON f.film_id = fc.film_id
LEFT JOIN public.film_actors fa ON f.film_id = fa.film_id
GROUP BY f.film_id, f.title, f.release_date, f.price, f.user_rating
ORDER BY f.user_rating DESC;

-- User summary
SELECT 
    COUNT(*) as total_users,
    ROUND(AVG(EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth))), 1) as avg_age,
    MIN(date_of_birth) as oldest_dob,
    MAX(date_of_birth) as youngest_dob
FROM public.users;
