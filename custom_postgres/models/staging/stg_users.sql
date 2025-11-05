-- Staging layer: Clean and standardize the raw users data

SELECT
    id as user_id,
    first_name,
    last_name,
    CONCAT(first_name, ' ', last_name) as full_name,
    email,
    date_of_birth,
    EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) as age
FROM {{ source('public', 'users') }}
