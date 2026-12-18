-- Сколько игроков из каждой страны внесено в базу по составам трёх туров EEU?
-- В плане последовательное чтение player.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT country, count(*) AS players
FROM player
GROUP BY country
ORDER BY players DESC, country;
