-- Кто сменил позицию в одной команде между вторым и третьим турами EEU?
-- В плане последовательное чтение roster, tournament, team и player.
-- EXPLAIN (ANALYZE, BUFFERS)
WITH positions AS (
    SELECT r.team_id, r.player_id, r.position_no,
           lead(r.position_no) OVER (
               PARTITION BY r.team_id, r.player_id
               ORDER BY t.starts_at, t.tournament_id
           ) AS next_position
    FROM roster r
    JOIN tournament t ON t.tournament_id = r.tournament_id
    WHERE t.title IN ('DPC EEU 2023 Tour 2: Division I',
                      'DPC EEU 2023 Tour 3: Division I')
)
SELECT a.name, p.nickname, x.position_no, x.next_position
FROM positions x
JOIN team a ON a.team_id = x.team_id
JOIN player p ON p.player_id = x.player_id
WHERE x.position_no <> x.next_position
ORDER BY a.name, x.position_no;
