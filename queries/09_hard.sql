-- Какие пять команд чаще всего выигрывали 2:0 среди сыгравших хотя бы 14 серий?
-- В двух полных групповых этапах команда играет 14 серий.
-- В плане последовательное чтение series и team.
-- EXPLAIN (ANALYZE, BUFFERS)
WITH games AS (
    SELECT team_a AS team_id, wins_a AS won, wins_b AS lost
    FROM series
    UNION ALL
    SELECT team_b, wins_b, wins_a
    FROM series
)
SELECT p.name, count(*) AS played,
       count(*) FILTER (WHERE g.won = 2 AND g.lost = 0) AS sweeps
FROM games g
JOIN team p ON p.team_id = g.team_id
WHERE g.won IS NOT NULL
GROUP BY p.team_id, p.name
HAVING count(*) >= 14
ORDER BY sweeps DESC, p.name
LIMIT 5;
