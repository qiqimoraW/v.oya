-- Проверка структуры и данных. Изменения тестов откатываются.
BEGIN;
SET LOCAL TIME ZONE 'UTC';
DO $check$
DECLARE
    tid bigint;
    sid bigint;
    other_sid bigint;
    test_slot tstzrange;
BEGIN
    IF current_setting('server_encoding') <> 'UTF8'
        OR (SELECT count(*) FROM team) <> 69
        OR (SELECT count(*) FROM tournament) <> 15
        OR (SELECT count(*) FROM registration) <> 120
        OR (SELECT count(*) FROM series) <> 420
        OR (SELECT count(*) FROM series WHERE wins_a + wins_b = 3) <> 144
        OR (SELECT count(*) FROM team WHERE founded_date IS NULL) <> 20
        OR EXISTS (SELECT 1 FROM series s JOIN tournament t USING (tournament_id)
                   WHERE NOT (s.slot <@ tstzrange(t.starts_at,t.ends_at,'[)')))
        OR EXISTS (SELECT 1 FROM registration r JOIN tournament t USING (tournament_id)
                   WHERE r.registered_at >= t.starts_at)
        OR EXISTS (SELECT 1 FROM tournament t LEFT JOIN registration r USING(tournament_id)
                   GROUP BY t.tournament_id HAVING count(r.team_id) <> 8)
        OR EXISTS (SELECT 1 FROM tournament t LEFT JOIN series s USING(tournament_id)
                   GROUP BY t.tournament_id HAVING count(s.series_id) <> 28)
        OR (SELECT count(*) FROM pg_indexes WHERE schemaname='public'
            AND indexname IN ('ix_registration_team','ix_series_b','ix_team_founded')) <> 3
    THEN RAISE EXCEPTION 'Не совпадает состав данных или индексов'; END IF;
    SELECT tournament_id, series_id, slot INTO STRICT tid, sid, test_slot
        FROM series ORDER BY series_id LIMIT 1;
    SELECT series_id INTO STRICT other_sid FROM series
        WHERE tournament_id=tid AND series_id<>sid ORDER BY series_id LIMIT 1;
    BEGIN
        UPDATE series SET slot=test_slot WHERE series_id=other_sid;
        RAISE EXCEPTION 'Пропущено пересечение';
    EXCEPTION WHEN exclusion_violation THEN NULL;
    END;
    BEGIN
        UPDATE series SET wins_a=2,wins_b=2 WHERE series_id=sid;
        RAISE EXCEPTION 'Пропущен недопустимый счёт';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO registration (tournament_id,team_id,seed,registered_at)
        SELECT tournament_id,team_id,seed,registered_at FROM registration LIMIT 1;
        RAISE EXCEPTION 'Пропущен дубликат';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        UPDATE series SET team_b=(SELECT max(team_id)+1 FROM team) WHERE series_id=sid;
        RAISE EXCEPTION 'Пропущена незарегистрированная команда';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    UPDATE registration SET seed=16 WHERE tournament_id=tid AND seed=1;
    UPDATE series SET wins_a=NULL,wins_b=NULL WHERE series_id=sid;
    RAISE NOTICE 'OK 69 / 15 / 120 / 420. FK, UNIQUE, CHECK, EXCLUDE, NULL, seed=16.';
END
$check$;
ROLLBACK;
