-- За какие команды и на какой позиции выступал RAMZES666 в каждом туре?
-- В плане pk_team и pk_tournament. Для поиска игрока добавлен ix_roster_player.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT t.title, a.name, r.position_no
FROM player p
JOIN roster r ON r.player_id = p.player_id
JOIN team a ON a.team_id = r.team_id
JOIN tournament t ON t.tournament_id = r.tournament_id
WHERE p.nickname = 'RAMZES666'
ORDER BY t.starts_at, t.title;
