CREATE TABLE team (
    team_id bigint GENERATED ALWAYS AS IDENTITY,
    name text NOT NULL,
    tag text NOT NULL,
    region text NOT NULL,
    founded_date date,

    CONSTRAINT pk_team PRIMARY KEY (team_id),
    CONSTRAINT uq_team_name UNIQUE (name),
    CONSTRAINT uq_team_tag UNIQUE (tag),
    CONSTRAINT ck_team_name CHECK (length(trim(name)) BETWEEN 2 AND 60),
    CONSTRAINT ck_team_tag CHECK (tag ~ '^[A-Z0-9]{2,6}$'),
    CONSTRAINT ck_team_region CHECK (region IN ('EU', 'SEA', 'NA', 'SA', 'CN'))
);

CREATE TABLE tournament (
    tournament_id bigint GENERATED ALWAYS AS IDENTITY,
    title text NOT NULL,
    organizer text NOT NULL,
    starts_at timestamptz NOT NULL,
    ends_at timestamptz NOT NULL,
    prize_usd numeric(12,2) NOT NULL,


    CONSTRAINT pk_tournament PRIMARY KEY (tournament_id),
    CONSTRAINT ck_tournament_title CHECK (length(trim(title)) BETWEEN 2 AND 100),
    CONSTRAINT uq_title UNIQUE (title),
    CONSTRAINT ck_tournament_organizer CHECK (length(trim(organizer)) BETWEEN 2 AND 100),
    CONSTRAINT ck_date CHECK (starts_at < ends_at),
    CONSTRAINT ck_prize_usd CHECK (prize_usd >= 0)
);
CREATE TABLE registration (
    tournament_id bigint NOT NULL,
    team_id bigint NOT NULL,
    seed smallint NOT NULL,
    registered_at timestamptz NOT NULL,

    CONSTRAINT pk_registration
        PRIMARY KEY (tournament_id, team_id),

    CONSTRAINT uq_registration_seed
        UNIQUE (tournament_id, seed),

    CONSTRAINT ck_registration_seed
        CHECK (seed BETWEEN 1 AND 16),

    CONSTRAINT fk_registration_team
        FOREIGN KEY (team_id)
        REFERENCES team (team_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_registration_tournament
        FOREIGN KEY (tournament_id)
        REFERENCES tournament (tournament_id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT
);
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE series (
    series_id bigint GENERATED ALWAYS AS IDENTITY,
    tournament_id bigint NOT NULL,
    team_a bigint NOT NULL,
    team_b bigint NOT NULL,
    slot tstzrange NOT NULL,
    wins_a smallint,
    wins_b smallint,

    CONSTRAINT pk_series
        PRIMARY KEY (series_id),

    CONSTRAINT ck_series_pair
        CHECK (team_a < team_b),

    CONSTRAINT uq_series_pair
        UNIQUE (tournament_id, team_a, team_b),

    CONSTRAINT fk_series_a
        FOREIGN KEY (tournament_id, team_a)
        REFERENCES registration (tournament_id, team_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_series_b
        FOREIGN KEY (tournament_id, team_b)
        REFERENCES registration (tournament_id, team_id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT ck_series_score
        CHECK (
            (wins_a IS NULL AND wins_b IS NULL)
            OR
            (
                wins_a IS NOT NULL
                AND wins_b IS NOT NULL
                AND (
                    (wins_a = 2 AND wins_b BETWEEN 0 AND 1)
                    OR
                    (wins_b = 2 AND wins_a BETWEEN 0 AND 1)
                )
            )
        ),

    CONSTRAINT ck_series_slot
        CHECK (
            NOT isempty(slot)
            AND lower_inc(slot)
            AND NOT upper_inc(slot)
            AND NOT lower_inf(slot)
            AND NOT upper_inf(slot)
            AND isfinite(lower(slot))
            AND isfinite(upper(slot))
        ),

    CONSTRAINT ex_series_air
        EXCLUDE USING gist (
            tournament_id WITH =,
            slot WITH &&
        )
);

