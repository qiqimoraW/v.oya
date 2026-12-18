-- В каких турнирах играла Team Spirit и каков её учебный посев?
-- В плане pk_tournament. Для поиска заявок добавлен ix_registration_team.
-- EXPLAIN (ANALYZE, BUFFERS)
SELECT t.title, r.seed
FROM team p
JOIN registration r ON r.team_id = p.team_id
JOIN tournament t ON t.tournament_id = r.tournament_id
WHERE p.tag = 'TS'
ORDER BY t.starts_at, t.title;
