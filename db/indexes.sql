-- Поиск турниров команды (05), проверка FK при удалении команды.
CREATE INDEX ix_registration_team ON registration (team_id);
-- Второй участник в турнире (08), проверка составного FK.
CREATE INDEX ix_series_b ON series (tournament_id, team_b);
-- Первые пять команд по дате основания (02). Пропускаем неизвестные даты.
CREATE INDEX ix_team_founded ON team (founded_date, name)
WHERE founded_date IS NOT NULL;
