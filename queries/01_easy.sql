-- Какие турниры начались в марте 2023 года по UTC и кто их проводил?
-- В плане последовательное чтение tournament.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT title, organizer
FROM tournament
WHERE starts_at >= '2023-03-01 00:00+00'
  AND starts_at <  '2023-04-01 00:00+00'
ORDER BY starts_at, title;
