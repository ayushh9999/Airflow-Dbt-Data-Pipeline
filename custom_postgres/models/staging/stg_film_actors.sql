-- Staging layer: Film-Actor relationships

SELECT
    film_id,
    actor_id
FROM {{ source('public', 'film_actors') }}
