DROP SCHEMA IF EXISTS staging CASCADE;
CREATE SCHEMA staging;

CREATE TABLE staging.athlete_events (
    id      INTEGER,
    name    TEXT,
    sex     CHAR(1),
    age     INTEGER,
    height  NUMERIC(5,1),
    weight  NUMERIC(5,1),
    team    TEXT,
    noc     CHAR(3),
    games   TEXT,
    year    INTEGER,
    season  TEXT,
    city    TEXT,
    sport   TEXT,
    event   TEXT,
    medal   TEXT
);

COPY staging.athlete_events
FROM '/data/raw/athlete_events.csv'
WITH (FORMAT csv, HEADER true, NULL 'NA');

CREATE TABLE staging.wikidata_olympic (
    athlete_label TEXT,
    country_label TEXT,
    sport_label   TEXT
);

COPY staging.wikidata_olympic
FROM '/data/raw/wikidata_olympic.csv'
WITH (FORMAT csv, HEADER true);