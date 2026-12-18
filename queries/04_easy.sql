-- Сколько серий BO3 дошло до третьей карты?
-- У завершившихся со счётом 2:1 или 1:2 сумма побед равна трём.
-- В плане последовательное чтение series.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT count(*) AS full_bo3
FROM series
WHERE wins_a + wins_b = 3;
