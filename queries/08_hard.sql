-- Как распределились места по числу побед в EEU Tour 1?
-- Учитываем участников без побед. При равенстве даём общее место.
-- До добавления индексов используются pk_team и ex_series_air, после — pk_team и ix_series_b.
-- EXPLAIN (ANALYZE, BUFFERS)
WITH scores AS (
    SELECT p.name, count(s.series_id) AS wins
    FROM registration r
    JOIN team p ON p.team_id = r.team_id
    JOIN tournament t ON t.tournament_id = r.tournament_id
    LEFT JOIN series s ON s.tournament_id = r.tournament_id
      AND ((s.team_a = r.team_id AND s.wins_a = 2)
        OR (s.team_b = r.team_id AND s.wins_b = 2))
    WHERE t.title = 'DPC EEU 2023 Tour 1: Division I'
    GROUP BY p.team_id, p.name
)
SELECT name, wins, rank() OVER (ORDER BY wins DESC) AS place
FROM scores
ORDER BY place, name;
