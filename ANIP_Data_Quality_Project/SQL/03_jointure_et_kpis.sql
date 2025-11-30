
/*
            ANIP – MASTER DATASET & INDICATEURS DE PERFORMANCE (SQL)

Ce fichier SQL regroupe deux étapes essentielles du projet :

1. Construction du master dataset :
   - Intégration des données d’enrôlement, de production des cartes 
     et des événements d’état civil.
   - Création d'une vue unique permettant de suivre le parcours complet 
     d’une personne dans le système d’identification : enrôlement → production 
     → impression → retrait → événements d’état civil.

2. Calcul des KPIs opérationnels :
   - Délais moyens entre les étapes (enrôlement → production → impression)
   - Performances des centres et communes
   - Taux de cartes produites, imprimées et retirées
   - Tendances mensuelles et analyses démographiques
   
   Résultats
   - Le délai moyen entre l'enrolement et la production généralement de la carte est de 4.98 jours
   - Les centres les plus lents pour cette phase sont les Centres de Parakou, Porto-Novo et Natitingou (5.06, 5.01 et 4.98 jours)
   - Le délai moyen entre la production et l'impression généralement est de 7.04 jours
   - Le délai moyen de production de carte est de 15.90 jours
   - Les centre les plus lents pour la production de cartes sont les centres de Natitingou, Porto-Novo et Parakou (16.29, 16.22 et 16 jours)
   - Les centres avec les moins efficaces sont les Centres de Djougou, Cotonou 2 et Natitingou (0.69, 0.7005 et 0.7017 pour score globaux )
   - Les centres avec les plus faibles taux de retraits sont Porto-novo, Djougou et Cotonou 1 (8.98, 9.38 et 9.69 %)
   - Les centres avec le plus de rejets sont Cotonou 1, Djougou, Parakou (12.33, 11.12, 10.88)
*/

CREATE OR REPLACE VIEW anip_master AS
SELECT 
    e.NPI,
    e.Nom_Complet,
    e.Date_Naissance,
    e.Sexe,
    e.Commune,
    e.Centre_Enrolement,
    e.Date_Enrolement,

    c.Date_Debut_Production,
    c.Date_Impression,
    c.Carte_Retiree,
    c.Delai_Jours,

    ec.Type_Evenement,
    ec.Date_Evenement
FROM anip_enrolement_clean e
LEFT JOIN anip_cartes_clean c
       ON e.NPI = c.NPI
LEFT JOIN anip_etat_civil_clean ec 
       ON e.Nom_Complet    = ec.Nom_Complet
      AND e.Date_Naissance = ec.Date_Naissance
      AND e.Commune        = ec.Commune;

SELECT *
FROM anip_master
;

-- Indicateurs de Performance (KPIs)

-- Délai moyen entre l'enrolement et la production de la carte
SELECT 
    ROUND(AVG(DATEDIFF(Date_Debut_Production, Date_Enrolement)),2)AS delai_enrolement_production_moyen
FROM anip_master
; -- le délai moyen est de 4.98 jours

-- Délai moyen entre l'enrolement et la production de la carte par centre
SELECT Centre_Enrolement,
    ROUND(AVG(DATEDIFF(Date_Debut_Production, Date_Enrolement)),2)AS delai_enrolement_production_moyen
FROM anip_master
GROUP BY Centre_Enrolement
ORDER BY delai_enrolement_production_moyen DESC
;

-- Délai moyen entre la production et l'impression
SELECT 
    ROUND(AVG(DATEDIFF(Date_Impression, Date_Debut_Production)),2)AS delai_production_impression_moyen
FROM anip_master
;  -- 7.04 jours

-- Delai moyen de production
SELECT 
    AVG(Delai_Jours) AS delai_total_moyen
FROM anip_master -- 15.90 jours
;

-- Delai moyen de production par centre
SELECT Centre_Enrolement,
    AVG(Delai_Jours) AS delai_total_moyen
FROM anip_master
GROUP BY Centre_Enrolement
ORDER BY delai_total_moyen DESC
;

-- Délai moyen de production par commune
SELECT Commune,
AVG(Delai_Jours) AS delai_moyen
FROM anip_master
GROUP BY Commune
ORDER BY delai_moyen ASC;

-- Pourcentage de cartes imprimées, retirées et produites
SELECT
ROUND(SUM(Date_Debut_Production IS NOT NULL) / COUNT(*) * 100, 2) AS pct_produites,
ROUND(SUM(Date_Impression IS NOT NULL) / COUNT(*) * 100, 2) AS pct_imprimees,
ROUND(SUM(Carte_Retiree = 'Oui') / COUNT(*) * 100, 2) AS pct_retirées
FROM anip_master;


-- Enrolements par mois
SELECT
DATE_FORMAT(Date_Enrolement, '%Y-%m') AS mois,
COUNT(*) AS total
FROM anip_master
GROUP BY mois
ORDER BY mois
; -- le mois de Janvier compte le plus d'enrolements

-- Enrolements par commune
SELECT Commune, COUNT(*) AS total_enrolements
FROM anip_master
GROUP BY Commune
ORDER BY total_enrolements DESC
;

-- Répartition par sexe
SELECT Sexe,
COUNT(*) AS total
FROM anip_master
GROUP BY Sexe
;

-- Age moyen au moment de l'enrolement
SELECT 
AVG(FLOOR(DATEDIFF(Date_Enrolement, Date_Naissance) / 365)) AS age_moyen
FROM anip_master
;

-- Répartition par catégories d'ages 
SELECT 
    CASE 
        WHEN age < 18 THEN '0-17'
        WHEN age BETWEEN 18 AND 30 THEN '18-30'
        WHEN age BETWEEN 31 AND 45 THEN '31-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        ELSE '60+'
    END AS categorie_age,
    COUNT(*) AS total
FROM (
    SELECT FLOOR(DATEDIFF(Date_Enrolement, Date_Naissance) / 365) AS age
    FROM anip_master
) AS ages
GROUP BY categorie_age
ORDER BY total DESC
;

-- Pourcentage de personnes avec au moins un evenement civil
SELECT
ROUND(SUM(Type_Evenement IS NOT NULL) / COUNT(*) * 100, 2) AS pct_etat_civil
FROM anip_master
;


-- Répartition des evenements d'etat civils
SELECT Type_Evenement,
COUNT(*) AS total
FROM anip_master
WHERE Type_Evenement IS NOT NULL
GROUP BY Type_Evenement;

-- Qualité des données par centre d'enrolement
SELECT
    Centre_Enrolement,
    ROUND( AVG(Score_Photo), 2 )      AS avg_photo,
    ROUND( AVG(Score_Emprunte), 2 )   AS avg_fingerprint,
    ROUND( SUM(Statut = 'Doublon') / COUNT(*) * 100, 2 ) AS pct_doublons
FROM anip_enrolement
GROUP BY Centre_Enrolement
ORDER BY avg_photo ASC, avg_fingerprint ASC, pct_doublons DESC
;

-- Qualité des données par centre d'enrolement, Code alternatif plus précis
SELECT
    Centre_Enrolement,
    ROUND( AVG(Score_Photo), 2 ) AS avg_photo,
    ROUND( AVG(Score_Emprunte), 2 ) AS avg_fingerprint,
    ROUND( SUM(Statut = 'Doublon') / COUNT(*) * 100, 2 ) AS pct_doublons,
    ROUND(SUM(Statut = 'Rejeté')/ COUNT(*)* 100, 2) AS pct_rejets,

    -- Composite score (lower = worse)
    ROUND(
        ( AVG(Score_Photo) / 100 ) * 0.4 +
        ( AVG(Score_Emprunte) / 100 ) * 0.4 +
        (1 - (SUM(Statut = 'Doublon') / COUNT(*))) * 0.2
    , 4) AS score_global

FROM anip_enrolement
GROUP BY Centre_Enrolement
ORDER BY score_global ASC;   -- worst first

-- Pourcentage de retrait de cartes par centres
SELECT Centre_Enrolement,
ROUND((SUM(CASE WHEN Statut='Délivré' THEN 1 END)/COUNT(*) *100),2) AS pct_retrait
FROM anip_enrolement_clean
GROUP BY Centre_Enrolement
ORDER BY pct_retrait ASC
;

-- Pourcentage de rejet par centre
SELECT Centre_Enrolement,
ROUND((SUM(CASE WHEN Statut='Rejeté' THEN 1 END)/COUNT(*) * 100),2) AS pct_rejet
FROM anip_enrolement_clean
GROUP BY Centre_Enrolement
ORDER BY pct_rejet DESC
;


SELECT DISTINCT Statut from anip_enrolement_clean;

SELECT Sexe,
ROUND(100 * SUM(CASE WHEN Sexe='M' THEN 1 END)/COUNT(*),2) AS pct_h,
ROUND(100 * SUM(CASE WHEN Sexe='F' THEN 1 END)/COUNT(*),2) AS pct_f
FROM anip_master
GROUP BY Sexe
;

SELECT
    COUNT(CASE WHEN Sexe = 'M' THEN 1 END) AS Nombre_Hommes,
    COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nombre_Femmes,
    COUNT(*) AS Nombre_total,
    100 * COUNT(CASE WHEN Sexe = 'M' THEN 1 END)/COUNT(*) AS Pct_hommes,
    100 * COUNT(CASE WHEN Sexe = 'F' THEN 1 END)/COUNT(*) AS Pct_femmes
    FROM anip_master;


SELECT Commune,
COUNT(*) AS enrolement_par_commune
FROM anip_master
GROUP BY Commune
ORDER BY enrolement_par_commune DESC
;


SELECT *
FROM anip_enrolement_clean
;

SELECT COUNT(*) AS nb_lignes
FROM anip_master;   -- ou le nom de ta table finale

SELECT *
FROM anip_master
;

