-- Кто входит в пятёрку по числу побед 2:0 среди команд с 14+ сериями?
-- Порог равен двум полным групповым этапам. При равенстве берём по имени.
SELECT p.name, count(*) AS played,
       count(*) FILTER (WHERE g.won = 2 AND g.lost = 0) AS sweeps
FROM series s
CROSS JOIN LATERAL (
    VALUES (s.team_a, s.wins_a, s.wins_b),
           (s.team_b, s.wins_b, s.wins_a)
) AS g(team_id, won, lost)
JOIN team p ON p.team_id = g.team_id
WHERE g.won IS NOT NULL
GROUP BY p.team_id, p.name
HAVING count(*) >= 14
ORDER BY sweeps DESC, p.name
LIMIT 5;
