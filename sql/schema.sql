CREATE TABLE IF NOT EXISTS tournaments (
    id integer PRIMARY KEY,
    name text NOT NULL UNIQUE,
    venue text NOT NULL
);
CREATE TABLE IF NOT EXISTS teams (
    id integer PRIMARY KEY,
    name text UNIQUE NOT NULL
);
CREATE TABLE IF NOT EXISTS stages (
    id integer PRIMARY KEY,
    name text UNIQUE NOT NULL,
    best_of integer NOT NULL CHECK (best_of IN (3,5))
);
CREATE TABLE IF NOT EXISTS matches (
    id integer PRIMARY KEY,
    tournament_id integer NOT NULL REFERENCES tournaments,
    stage_id integer NOT NULL REFERENCES stages,
    starts_at timestamptz NOT NULL,
    team_a integer NOT NULL REFERENCES teams,
    team_b integer NOT NULL REFERENCES teams,
    CHECK (team_a <> team_b),
    UNIQUE (tournament_id, starts_at)
);
CREATE TABLE IF NOT EXISTS maps (
    id integer PRIMARY KEY,
    name text UNIQUE NOT NULL
);
CREATE TABLE IF NOT EXISTS results (
    match_id integer REFERENCES matches,
    position integer CHECK (position BETWEEN 1 AND 5),
    map_id integer NOT NULL REFERENCES maps,
    a integer NOT NULL CHECK (a >= 0),
    b integer NOT NULL CHECK (b >= 0),
    CHECK (a <> b),
    PRIMARY KEY (match_id, position),
    UNIQUE (match_id, map_id)
);

CREATE OR REPLACE VIEW series AS
SELECT m.*, a.name AS first_team, b.name AS second_team,
       count(*) FILTER (WHERE r.a > r.b) AS wins_a,
       count(*) FILTER (WHERE r.b > r.a) AS wins_b
FROM matches m JOIN teams a ON a.id=m.team_a JOIN teams b ON b.id=m.team_b
JOIN results r ON r.match_id=m.id
GROUP BY m.id,a.name,b.name;

-- Для статистики каждой команды разворачиваем карту в две строки.
CREATE OR REPLACE VIEW team_maps AS
SELECT match_id,map_id,team_a AS team_id,a AS won,b AS lost
FROM results JOIN matches ON matches.id=match_id
UNION ALL
SELECT match_id,map_id,team_b,b,a
FROM results JOIN matches ON matches.id=match_id;
