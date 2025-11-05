-- Mart model: User demographics and age analysis
-- Materialized as view (frequently refreshed data)

{{ config(materialized='view') }}

WITH users AS (
    SELECT * FROM {{ ref('stg_users') }}
)

SELECT
    user_id,
    full_name,
    email,
    age,
    CASE 
        WHEN age < 18 THEN 'Under 18'
        WHEN age BETWEEN 18 AND 24 THEN '18-24'
        WHEN age BETWEEN 25 AND 34 THEN '25-34'
        WHEN age BETWEEN 35 AND 44 THEN '35-44'
        WHEN age BETWEEN 45 AND 54 THEN '45-54'
        WHEN age >= 55 THEN '55+'
        ELSE 'Unknown'
    END as age_group,
    CASE
        WHEN age < 25 THEN 'Young Adult'
        WHEN age BETWEEN 25 AND 54 THEN 'Adult'
        ELSE 'Senior'
    END as demographic_segment
FROM users
