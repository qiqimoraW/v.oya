-- Заявки одной команды (запрос 5).
CREATE INDEX ix_registration_team ON registration (team_id);

-- Составы, в которые входил игрок (запрос 7).
CREATE INDEX ix_roster_player ON roster (player_id);

-- Вторая команда в паре (запрос 8).
CREATE INDEX ix_series_b ON series (tournament_id, team_b);

-- Первые пять команд по дате основания (запрос 2).
CREATE INDEX ix_team_founded ON team (founded_date, name)
WHERE founded_date IS NOT NULL;
