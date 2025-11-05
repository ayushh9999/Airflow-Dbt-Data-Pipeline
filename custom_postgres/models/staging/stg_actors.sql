-- Staging layer: Actors

SELECT
    actor_id,
    actor_name
FROM {{ source('public', 'actors') }}
