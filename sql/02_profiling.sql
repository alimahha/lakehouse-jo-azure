-- 1. Doublons exacts : lignes strictement identiques
SELECT
    (SELECT COUNT(*) FROM staging.athlete_events)
  - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM staging.athlete_events) d)
    AS nb_doublons_exacts;

-- 2. Valeurs manquantes par colonne
SELECT
    COUNT(*) FILTER (WHERE age    IS NULL) AS age_null,
    COUNT(*) FILTER (WHERE height IS NULL) AS height_null,
    COUNT(*) FILTER (WHERE weight IS NULL) AS weight_null,
    COUNT(*) FILTER (WHERE medal  IS NULL) AS sans_medaille
FROM staging.athlete_events;

-- 3. Répartition des médailles
SELECT medal, COUNT(*) AS nb
FROM staging.athlete_events
GROUP BY medal
ORDER BY nb DESC;

-- 4. Bornes des années
SELECT MIN(year) AS premiere_annee, MAX(year) AS derniere_annee
FROM staging.athlete_events;

-- 5. Éditions organisées dans plusieurs villes
SELECT games, COUNT(DISTINCT city) AS nb_villes
FROM staging.athlete_events
GROUP BY games
HAVING COUNT(DISTINCT city) > 1;

-- 6. Un même ID a-t-il plusieurs noms ou plusieurs sexes ?
SELECT COUNT(*) AS ids_incoherents
FROM (
    SELECT id
    FROM staging.athlete_events
    GROUP BY id
    HAVING COUNT(DISTINCT name) > 1 OR COUNT(DISTINCT sex) > 1
) t;