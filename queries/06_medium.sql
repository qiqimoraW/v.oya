-- Как завершились очные встречи Team Spirit и BetBoom Team?
-- Порядок сторон определяется ID. Одну команду с собой свести нельзя.
-- В плане pk_tournament. Команды и серии читаются последовательно.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT t.title, a.name AS team_a, s.wins_a,
       s.wins_b, b.name AS team_b
FROM series s
JOIN team a ON a.team_id = s.team_a
JOIN team b ON b.team_id = s.team_b
JOIN tournament t ON t.tournament_id = s.tournament_id
WHERE a.tag IN ('TS', 'BB') AND b.tag IN ('TS', 'BB')
  AND s.wins_a IS NOT NULL
ORDER BY t.starts_at, t.title;
