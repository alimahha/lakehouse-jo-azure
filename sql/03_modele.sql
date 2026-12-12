DROP SCHEMA IF EXISTS dw CASCADE;
CREATE SCHEMA dw;

-- ===== DIMENSIONS =====
CREATE TABLE dw.pays (
    noc  CHAR(3) PRIMARY KEY,
    nom  TEXT    NOT NULL
);

CREATE TABLE dw.athletes (
    athlete_id  INTEGER PRIMARY KEY,
    nom         TEXT    NOT NULL,
    sexe        CHAR(1) NOT NULL CHECK (sexe IN ('M', 'F'))
);

CREATE TABLE dw.epreuves (
    epreuve_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sport       TEXT NOT NULL,
    epreuve     TEXT NOT NULL,
    UNIQUE (sport, epreuve)
);

CREATE TABLE dw.editions (
    edition_id  INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    annee       INTEGER NOT NULL CHECK (annee BETWEEN 1896 AND 2030),
    saison      TEXT    NOT NULL CHECK (saison IN ('Summer', 'Winter')),
    ville       TEXT    NOT NULL,
    UNIQUE (annee, saison, ville)
);

-- ===== FAITS =====
CREATE TABLE dw.resultats (
    resultat_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    athlete_id  INTEGER NOT NULL REFERENCES dw.athletes (athlete_id),
    noc         CHAR(3) NOT NULL REFERENCES dw.pays (noc),
    edition_id  INTEGER NOT NULL REFERENCES dw.editions (edition_id),
    epreuve_id  INTEGER NOT NULL REFERENCES dw.epreuves (epreuve_id),
    age         INTEGER,
    taille      NUMERIC(5,1),
    poids       NUMERIC(5,1),
    medaille    TEXT CHECK (medaille IN ('Gold', 'Silver', 'Bronze'))
);

-- ===== CHARGEMENT DES DIMENSIONS =====
INSERT INTO dw.pays (noc, nom)
SELECT noc, mode() WITHIN GROUP (ORDER BY team)
FROM staging.athlete_events
GROUP BY noc;

INSERT INTO dw.athletes (athlete_id, nom, sexe)
SELECT DISTINCT id, name, sex
FROM staging.athlete_events;

INSERT INTO dw.epreuves (sport, epreuve)
SELECT DISTINCT sport, event
FROM staging.athlete_events;

INSERT INTO dw.editions (annee, saison, ville)
SELECT DISTINCT year, season, city
FROM staging.athlete_events;

-- ===== CHARGEMENT DES FAITS =====
INSERT INTO dw.resultats (athlete_id, noc, edition_id, epreuve_id, age, taille, poids, medaille)
SELECT DISTINCT s.id, s.noc, ed.edition_id, ep.epreuve_id, s.age, s.height, s.weight, s.medal
FROM staging.athlete_events s
JOIN dw.editions ed
  ON ed.annee = s.year AND ed.saison = s.season AND ed.ville = s.city
JOIN dw.epreuves ep
  ON ep.sport = s.sport AND ep.epreuve = s.event;