-- Staging layer: Film categories

SELECT
    category_id,
    film_id,
    category_name
FROM {{ source('public', 'film_category') }}
