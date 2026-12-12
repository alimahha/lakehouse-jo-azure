DROP INDEX IF EXISTS dw.idx_resultats_athlete;

-- Avant l'index
EXPLAIN ANALYZE
SELECT * FROM dw.resultats WHERE athlete_id = 12345;

CREATE INDEX IF NOT EXISTS idx_resultats_athlete ON dw.resultats (athlete_id);

-- Après l'index
EXPLAIN ANALYZE
SELECT * FROM dw.resultats WHERE athlete_id = 12345;

WITH numerotees AS (
    SELECT s.*,
           ROW_NUMBER() OVER (PARTITION BY id ORDER BY year DESC) AS rn
    FROM staging.athlete_events s
)
SELECT id, name, year, sport
FROM numerotees
WHERE rn = 1
LIMIT 10;


CREATE TABLE dw.pays_test (
    noc  CHAR(3) PRIMARY KEY,
    nom  TEXT NOT NULL,
    maj  TIMESTAMP DEFAULT now()
);
INSERT INTO dw.pays_test (noc, nom) VALUES ('FRA', 'France'), ('GER', 'Germany');

-- Nouveau lot : FRA a changé de nom, ITA est nouveau
INSERT INTO dw.pays_test (noc, nom)
VALUES ('FRA', 'République française'), ('ITA', 'Italy')
ON CONFLICT (noc) DO UPDATE
SET nom = EXCLUDED.nom, maj = now();

SELECT * FROM dw.pays_test;

MERGE INTO dw.pays_test t
USING (VALUES ('GER', 'Allemagne'), ('ESP', 'Spain')) AS s(noc, nom)
ON t.noc = s.noc
WHEN MATCHED THEN
    UPDATE SET nom = s.nom, maj = now()
WHEN NOT MATCHED THEN
    INSERT (noc, nom) VALUES (s.noc, s.nom);

SELECT * FROM dw.pays_test;
DROP TABLE dw.pays_test;    -- on nettoie