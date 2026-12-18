CREATE TABLE team (
    team_id bigint GENERATED ALWAYS AS IDENTITY,
    name text NOT NULL,
    tag text NOT NULL,
    region text NOT NULL,
    founded_date date
);

CREATE TABLE tournament (
    tournament_id bigint GENERATED ALWAYS AS IDENTITY,
    title text NOT NULL,
    organizer text NOT NULL,
    starts_at timestamptz NOT NULL,
    ends_at timestamptz NOT NULL,
    prize_usd numeric(12,2) NOT NULL
);

CREATE TABLE player (
    player_id bigint GENERATED ALWAYS AS IDENTITY,
    nickname text NOT NULL,
    country text NOT NULL
);

CREATE TABLE registration (
    tournament_id bigint NOT NULL,
    team_id bigint NOT NULL,
    seed smallint NOT NULL,
    registered_at timestamptz NOT NULL
);

CREATE TABLE roster (
    tournament_id bigint NOT NULL,
    team_id bigint NOT NULL,
    player_id bigint NOT NULL,
    position_no smallint NOT NULL
);

CREATE TABLE series (
    series_id bigint GENERATED ALWAYS AS IDENTITY,
    tournament_id bigint NOT NULL,
    team_a bigint NOT NULL,
    team_b bigint NOT NULL,
    starts_at timestamptz NOT NULL,
    ends_at timestamptz NOT NULL,
    wins_a smallint,
    wins_b smallint
);

CREATE EXTENSION IF NOT EXISTS btree_gist;

ALTER TABLE team
    ADD CONSTRAINT pk_team PRIMARY KEY (team_id),
    ADD CONSTRAINT uq_team_name UNIQUE (name),
    ADD CONSTRAINT uq_team_tag UNIQUE (tag),
    ADD CONSTRAINT ck_team_name CHECK (length(trim(name)) BETWEEN 2 AND 60),
    ADD CONSTRAINT ck_team_tag CHECK (tag ~ '^[A-Z0-9]{2,6}$'),
    ADD CONSTRAINT ck_team_region CHECK (region IN ('EU', 'SEA', 'NA', 'SA', 'CN'));

ALTER TABLE tournament
    ADD CONSTRAINT pk_tournament PRIMARY KEY (tournament_id),
    ADD CONSTRAINT uq_tournament_title UNIQUE (title),
    ADD CONSTRAINT ck_tournament_title CHECK (length(trim(title)) BETWEEN 2 AND 100),
    ADD CONSTRAINT ck_tournament_organizer CHECK (length(trim(organizer)) BETWEEN 2 AND 100),
    ADD CONSTRAINT ck_tournament_date CHECK (starts_at < ends_at),
    ADD CONSTRAINT ck_tournament_prize CHECK (prize_usd >= 0);

ALTER TABLE player
    ADD CONSTRAINT pk_player PRIMARY KEY (player_id),
    ADD CONSTRAINT uq_player_nickname UNIQUE (nickname),
    ADD CONSTRAINT ck_player_nickname CHECK (length(trim(nickname)) BETWEEN 1 AND 32),
    ADD CONSTRAINT ck_player_country CHECK (country ~ '^[A-Z]{2}$');

ALTER TABLE registration
    ADD CONSTRAINT pk_registration PRIMARY KEY (tournament_id, team_id),
    ADD CONSTRAINT uq_registration_seed UNIQUE (tournament_id, seed),
    ADD CONSTRAINT ck_registration_seed CHECK (seed BETWEEN 1 AND 16),

    ADD CONSTRAINT fk_registration_team
        FOREIGN KEY (team_id) REFERENCES team (team_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,

    ADD CONSTRAINT fk_registration_tournament
        FOREIGN KEY (tournament_id) REFERENCES tournament (tournament_id)
        ON DELETE CASCADE ON UPDATE RESTRICT;

-- В одном турнире игрок выступает за одну команду.
-- В составе команды каждую из пяти позиций занимает только один игрок.
ALTER TABLE roster
    ADD CONSTRAINT pk_roster PRIMARY KEY (tournament_id, player_id),
    ADD CONSTRAINT uq_roster_position UNIQUE (tournament_id, team_id, position_no),
    ADD CONSTRAINT ck_roster_position CHECK (position_no BETWEEN 1 AND 5),

    ADD CONSTRAINT fk_roster_registration
        FOREIGN KEY (tournament_id, team_id)
        REFERENCES registration (tournament_id, team_id)
        ON DELETE CASCADE ON UPDATE RESTRICT,

    ADD CONSTRAINT fk_roster_player
        FOREIGN KEY (player_id) REFERENCES player (player_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE series
    ADD CONSTRAINT pk_series PRIMARY KEY (series_id),
    ADD CONSTRAINT uq_series_pair UNIQUE (tournament_id, team_a, team_b),
    ADD CONSTRAINT ck_series_pair CHECK (team_a < team_b),
    ADD CONSTRAINT ck_series_time CHECK (starts_at < ends_at
        AND isfinite(starts_at) AND isfinite(ends_at)),

    ADD CONSTRAINT ck_series_score CHECK (
        (wins_a IS NULL AND wins_b IS NULL)
        OR
        (wins_a IS NOT NULL AND wins_b IS NOT NULL AND (
            (wins_a = 2 AND wins_b BETWEEN 0 AND 1)
            OR (wins_b = 2 AND wins_a BETWEEN 0 AND 1)
        ))
    ),

    ADD CONSTRAINT fk_series_a
        FOREIGN KEY (tournament_id, team_a)
        REFERENCES registration (tournament_id, team_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,

    ADD CONSTRAINT fk_series_b
        FOREIGN KEY (tournament_id, team_b)
        REFERENCES registration (tournament_id, team_id)
        ON DELETE RESTRICT ON UPDATE RESTRICT,

    ADD CONSTRAINT ex_series_air
        EXCLUDE USING gist (
            tournament_id WITH =,
            tstzrange(starts_at, ends_at, '[)') WITH &&
        );
