-- requete A

WITH medailles AS (
    SELECT DISTINCT noc, edition_id, epreuve_id, medaille
    FROM dw.resultats
    WHERE medaille IS NOT NULL
)
SELECT p.nom, COUNT(*) AS nb_medailles
FROM medailles m
JOIN dw.pays p ON p.noc = m.noc
GROUP BY p.noc, p.nom
ORDER BY nb_medailles DESC
LIMIT 10;


-- requete B

WITH medailles AS (
    SELECT DISTINCT noc, edition_id, epreuve_id, medaille
    FROM dw.resultats
    WHERE medaille IS NOT NULL
),
par_pays AS (
    SELECT ed.annee, m.noc, COUNT(*) AS nb
    FROM medailles m
    JOIN dw.editions ed ON ed.edition_id = m.edition_id
    WHERE ed.saison = 'Summer'
    GROUP BY ed.annee, m.noc
),
classement AS (
    SELECT annee, noc, nb,
           RANK() OVER (PARTITION BY annee ORDER BY nb DESC) AS rang
    FROM par_pays
)
SELECT annee, rang, noc, nb
FROM classement
WHERE rang <= 3
ORDER BY annee, rang;

-- requete C

WITH medailles AS (
    SELECT DISTINCT noc, edition_id, epreuve_id, medaille
    FROM dw.resultats
    WHERE medaille IS NOT NULL
),
france AS (
    SELECT ed.annee, COUNT(*) AS nb
    FROM medailles m
    JOIN dw.editions ed ON ed.edition_id = m.edition_id
    WHERE m.noc = 'FRA' AND ed.saison = 'Summer'
    GROUP BY ed.annee
)
SELECT annee, nb,
       LAG(nb) OVER (ORDER BY annee)      AS nb_precedent,
       nb - LAG(nb) OVER (ORDER BY annee) AS evolution,
       SUM(nb) OVER (ORDER BY annee)      AS cumul
FROM france
ORDER BY annee;