-- Les 10 participations des athlètes les plus âgés : nom, âge, sport, année. Exclus les âges inconnus.
Select name , age, sport, year
from staging.athlete_events
WHERE age is not NULL
Order by age DESC LIMIT 10;

-- La liste des épreuves différentes de natation (sport = 'Swimming'), triée par ordre alphabétique.

select distinct event
from staging.athlete_events
where sport = 'Swimming'
order by event ASC;

-- Le nombre de participations françaises (noc = 'FRA') aux JO d'été 2016.

select count(*)
from staging.athlete_events
where noc = 'FRA' and games = '2016 Summer';

-- Le piège : combien de lignes renvoie WHERE medal <> 'Gold' ? Compare avec (nombre total de lignes − nombre de lignes Gold). Pourquoi les deux nombres sont-ils différents ?

SELECT COUNT(*) AS nb_pas_or
FROM staging.athlete_events
WHERE medal <> 'Gold';

SELECT 
    (SELECT COUNT(*) FROM staging.athlete_events) - 
    (SELECT COUNT(*) FROM staging.athlete_events WHERE medal = 'Gold');



-- Le nombre de participations par saison (Summer / Winter).

Select Count(*)
from staging.athlete_events
group by season;


-- Le top 10 des pays par nombre de médailles, toutes couleurs confondues. Indice : relis la colonne « Ignore les NULL ? » du tableau

Select noc ,count(medal) as medaille
from staging.athlete_events
group by noc
order by medaille
limit 10;


-- Pour chaque sport, le nombre d'athlètes différents. Ne garde que les sports avec plus de 1 000 athlètes, triés du plus grand au plus petit.

Select sport, count(distinct id) as athletes
from staging.athlete_events
group by sport
HAVING COUNT(DISTINCT id) > 1000
order by (athletes) DESC;

-- Pour chaque année des JO d'été, le nombre de médailles d'or, d'argent et de bronze en trois colonnes, triées par année.

Select year, 
SUM(CASE WHEN medal = 'Gold' THEN 1 ELSE 0 END) as gold, 
SUM(CASE WHEN medal = 'Silver' THEN 1 ELSE 0 END) as silver, 
SUM(CASE WHEN medal = 'Bronze' THEN 1 ELSE 0 END) as bronze
from staging.athlete_events
where season = 'Summer'
group by year
order by year;

-- Le top 10 des pays par nombre de médailles, avec le nom du pays (et non plus le code). Une jointure.

select p.nom, count(r.medaille) as nb_medaille
from dw.resultats as r
join dw.pays as p on r.noc = p.noc
group by p.noc, p.nom
order by nb_medaille DESC
limit 10;

-- Les médaillés d'or français aux JO d'été 2016 : nom de l'athlète, sport, épreuve. Il faut quatre tables : résultats, athlètes, éditions, épreuves.

SELECT a.nom , e.sport, e.epreuve
from dw.athletes as a
join dw.resultats as r on a.athlete_id = r.athlete_id
join dw.editions as ed on r.edition_id = ed.edition_id
join dw.epreuves as e on r.epreuve_id = e.epreuve_id
where r.noc = 'FRA' and ed.annee = 2016 and ed.saison = 'Summer' AND r.medaille = 'Gold';



-- Les pays qui n'ont jamais gagné aucune médaille. Pars de dw.pays. Attention au piège n°1.

SELECT p.noc, p.nom
FROM dw.pays p
WHERE NOT EXISTS (
    SELECT 1 FROM dw.resultats r
    WHERE r.noc = p.noc AND r.medaille IS NOT NULL
)
ORDER BY p.nom;

-- Le rapprochement avec Wikidata : la table staging.wikidata_olympic contient 50 athlètes identifiés seulement par leur nom (athlete_label).

-- a) combien de lignes après jointure ?
SELECT COUNT(*) AS nb_lignes
FROM staging.wikidata_olympic w
JOIN dw.athletes a ON a.nom = w.athlete_label;

-- b) quels noms ne trouvent aucune correspondance ?
SELECT w.athlete_label
FROM staging.wikidata_olympic w
WHERE NOT EXISTS (SELECT 1 FROM dw.athletes a WHERE a.nom = w.athlete_label);

