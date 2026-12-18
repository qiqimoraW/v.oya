-- Какие пять команд имеют самые ранние известные даты основания?
-- При совпадении дат упорядочиваем по названию.
-- После добавления индексов используется ix_team_founded.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT name, founded_date
FROM team
WHERE founded_date IS NOT NULL
ORDER BY founded_date, name
LIMIT 5;
