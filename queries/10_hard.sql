-- В какие дни EEU Tour 1 не начинались матчи группового этапа?
-- В этой базе границы турнира приходятся на полночь UTC, конец исключён.
WITH RECURSIVE calendar AS (
    SELECT tournament_id,
           (starts_at AT TIME ZONE 'UTC')::date AS day_utc,
           (ends_at AT TIME ZONE 'UTC')::date AS stop_date
    FROM tournament
    WHERE title = 'DPC EEU 2023 Tour 1: Division I'
    UNION ALL
    SELECT tournament_id, day_utc + 1, stop_date
    FROM calendar
    WHERE day_utc + 1 < stop_date
)
SELECT c.day_utc
FROM calendar c
LEFT JOIN series s ON s.tournament_id = c.tournament_id
    AND (lower(s.slot) AT TIME ZONE 'UTC')::date = c.day_utc
WHERE s.series_id IS NULL
ORDER BY c.day_utc;
