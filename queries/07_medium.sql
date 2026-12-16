-- Сколько команд выступало хотя бы в двух турнирах одного организатора?
-- Показываем организаторов, у которых есть такие команды.
SELECT x.organizer, count(*) AS returning_teams
FROM (
    SELECT t.organizer, r.team_id
    FROM tournament t
    JOIN registration r ON r.tournament_id = t.tournament_id
    GROUP BY t.organizer, r.team_id
    HAVING count(*) >= 2
) AS x
GROUP BY x.organizer
ORDER BY returning_teams DESC, x.organizer;
