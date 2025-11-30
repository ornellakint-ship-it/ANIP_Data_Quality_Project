

-- 01_data_quality_check_before.sql
-- Vérifications de qualité des données AVANT nettoyage 
-- Tables concernées :
--   - anip_enrolement
--   - anip_cartes
--   - anip_etat_civil
-- Objectif :
-- Explorer de manière brève les données (Repartition par genre, Nombre d'enrollement par commune...)
--   Identifier les anomalies, incohérences, valeurs manquantes, doublons,
--   et problèmes de qualité dans les données brutes.

-- Constats:
-- Les differentes dates (date_naissance, date_enrolement, date_evenement) sont en format text et doivent être converties en format date
-- 85.56% des lignes de la table anip_enrolement contiennent des caractères incorrects (mauvais encodage UTF-8/latin1).
-- 52.87 % des lignes de la table anip_etat_civil contient des caractères incorrects (mauvais encodage UTF-8/latin1)
-- Les caractères incorrects concernent les colonnes Nom_Complet, Statut et Type_Evenement
-- Ces lignes ont été identifiées grâce à une expression régulière (REGEXP 'Ã|Â|¤') et corrigées lors du nettoyage.
-- 5.35 % de doublons
-- Aucune valeur nulle
-- Les valeurs catégorielles (Statut, Sexe, Type_Document_Fourni, etc.) respectent les marges et valeurs de référence

-- Statistiques génerales:
-- 49.46 % d'hommes et 50.54 % de femmes composent la base de données
-- Parakou est la ville avec le plus d'enregistrement (1057) suivie par Lokossa(1052). La ville avec le moins d'enregistrements est Porto-Novo (962)
-- Le document le plus utilisé pour l'enregistrement est l'acte de naissance (59,69 %)
-- Le pourcentage de retrait de carte est de 84.60%, le pourcentage de non-retrait est de 15.40%
-- Le délai moyen de production de carte est de 15.90 jours
-- =============================================================================
SELECT * FROM anip_cartes;

SELECT * FROM anip_etat_civil
;
SELECT * FROM anip_enrolement;

-- 1. Informations générales/ Exploration des données [table anip_enrolement]
-- 1.1 Nombre total de lignes et type des données
DESCRIBE anip_enrolement; -- Date_Naissance et Date_Enrolement sont au format text, ils doivent être changés

SELECT COUNT(*) AS total_lignes_enrolement
FROM anip_enrolement;

-- 1.2 Repartition par genre
SELECT
    COUNT(CASE WHEN Sexe = 'M' THEN 1 END) AS Nombre_Hommes,
    COUNT(CASE WHEN Sexe = 'F' THEN 1 END) AS Nombre_Femmes,
    COUNT(*) AS Nombre_total,
    100 * COUNT(CASE WHEN Sexe = 'M' THEN 1 END)/COUNT(*) AS Pct_hommes,
    100 * COUNT(CASE WHEN Sexe = 'F' THEN 1 END)/COUNT(*) AS Pct_femmes
    FROM anip_enrolement;
    
-- 1.3 Nombre d'enrollement par commune
SELECT Commune,
COUNT(*) AS enrolement_par_commune
FROM anip_enrolement
GROUP BY Commune
ORDER BY enrolement_par_commune DESC
;

-- 1.4 Repartition du type de documents fournis
SELECT Type_Document_Fourni,
COUNT(*) AS Nombre
FROM anip_enrolement
GROUP BY Type_Document_Fourni
;


-- 1.5 Bornes de dates
SELECT 
    MIN(Date_Naissance) AS date_naissance_min,
    MAX(Date_Naissance) AS date_naissance_max,
    MIN(Date_Enrolement) AS date_enrolement_min,
    MAX(Date_Enrolement) AS date_enrolement_max
FROM anip_enrolement;

-- 
SELECT * FROM anip_enrolement;

-- 2. Valeurs manquantes - Table d'enrolement
-- 2.1 Lignes contenant au moins une valeur nulle
SELECT 
    COUNT(*) AS total_lignes,
    SUM(
        CASE 
            WHEN NPI IS NULL
              OR Nom_Complet IS NULL
              OR Date_Naissance IS NULL
              OR Sexe IS NULL
              OR Commune IS NULL
              OR Centre_Enrolement IS NULL
              OR Date_Enrolement IS NULL
              OR Score_Photo IS NULL
              OR Score_Emprunte IS NULL
              OR Type_Document_Fourni IS NULL
              OR Statut IS NULL
            THEN 1 ELSE 0 
	  END) AS lignes_incompletes,
    ROUND(
        SUM(
            CASE 
                WHEN NPI IS NULL
                  OR Nom_Complet IS NULL
                  OR Date_Naissance IS NULL
                  OR Sexe IS NULL
                  OR Commune IS NULL
                  OR Centre_Enrolement IS NULL
                  OR Date_Enrolement IS NULL
                  OR Score_Photo IS NULL
                  OR Score_Emprunte IS NULL
                  OR Type_Document_Fourni IS NULL
                  OR Statut IS NULL
                THEN 1 ELSE 0 
   END ) / COUNT(*) * 100, 2) AS pct_lignes_incompletes
FROM anip_enrolement
;

SELECT * 
FROM anip_enrolement
;


-- 2.2 Pourcentage de valeurs manquantes par colonnes
SELECT 'NPI' AS colonne, ROUND(SUM(NPI IS NULL) / COUNT(*) * 100, 2) AS pct_manquant
FROM anip_enrolement
UNION ALL
SELECT 'Nom_Complet', ROUND(SUM(Nom_Complet IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Date_Naissance', ROUND(SUM(Date_Naissance IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Sexe', ROUND(SUM(Sexe IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Commune', ROUND(SUM(Commune IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Centre_Enrolement', ROUND(SUM(Centre_Enrolement IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Date_Enrolement', ROUND(SUM(Date_Enrolement IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Score_Photo', ROUND(SUM(Score_Photo IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Score_Emprunte', ROUND(SUM(Score_Emprunte IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Type_Document_Fourni', ROUND(SUM(Type_Document_Fourni IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Statut', ROUND(SUM(Statut IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
UNION ALL
SELECT 'Duree_Traitement_Jours', ROUND(SUM(Duree_Traitement_Jours IS NULL) / COUNT(*) * 100, 2)
FROM anip_enrolement
;

-- 2.3 Nombre de doublons
SELECT 
COUNT(*)
FROM anip_enrolement
WHERE Statut='Doublon' -- 535
;

-- Pourcentage de doublons
SELECT 
ROUND(SUM(CASE WHEN Statut='Doublon' THEN 1 END)/COUNT(*) *100, 2 )AS doublon_pct
FROM anip_enrolement -- 5.35 %
;

-- 2.4 Document fourni non renseigné
SELECT DISTINCT Type_Document_Fourni, COUNT(*) AS occurrences
FROM anip_enrolement
GROUP BY Type_Document_Fourni;  -- 963 Types de Document Fournis ne sont pas renseignés

-- 2.5 Pourcentage de valeurs incomplètes

    WITH corrupted AS (
    SELECT COUNT(*) AS corrupted_rows
    FROM anip_enrolement
    WHERE Nom_Complet          REGEXP 'Ã|Â|¤'
       OR Commune              REGEXP 'Ã|Â|¤'
       OR Centre_Enrolement    REGEXP 'Ã|Â|¤'
       OR Type_Document_Fourni REGEXP 'Ã|Â|¤'
       OR Statut               REGEXP 'Ã|Â|¤'
),
total AS (
    SELECT COUNT(*) AS total_rows
    FROM anip_enrolement
)
SELECT 
    c.corrupted_rows,
    t.total_rows,
    ROUND((c.corrupted_rows / t.total_rows) * 100, 2) AS pct_corrupted
FROM corrupted AS c
CROSS JOIN total AS t; -- le pourcentage de lignes incomplètes est de 85.56%


-- 3. Informations générales/ Exploration des données [table anip_cartes]
-- 3.1 Type des données
   DESCRIBE anip_cartes; -- Date_Impression et Date_Debut_Production sont en text, à changer
   
-- 3.2 Pourcentage de retrait
SELECT
    100.0 * SUM(Carte_Retiree = 'Oui') / COUNT(*) AS Pct_Retrait,
    100.0 * SUM(Carte_Retiree = 'Non') / COUNT(*) AS Pct_Non_Retrait
FROM anip_cartes; -- Pourcentage de Retrait 84.60%, Pct de non-retrait 15.40%
;

-- 3.2 Délai moyen de production de la carte
SELECT
AVG(Delai_Jours) AS Delai_moyen
FROM anip_cartes  -- Le delai moyen est de 15.90 Jours
;


SELECT * FROM anip_cartes;

-- 4. Vérification de valeurs manquantes
-- 4.1 Nombre de lignes et type des données
DESCRIBE anip_etat_civil; -- Date_naissance et Date_Evenement sont en text, à changer

SELECT COUNT(*) AS total_lignes_production
FROM anip_cartes;

-- 4.2 Valeurs manquantes
SELECT 
    COUNT(*) AS total_lignes,
    SUM(NPI IS NULL) AS npi_manquant,
    SUM(Date_Debut_Production IS NULL) AS debut_manquant,
    SUM(Date_Impression IS NULL) AS impression_manquante,
    SUM(Carte_Retiree IS NULL) AS retrait_manquant,
    SUM(Delai_Jours IS NULL) AS delai_manquant
FROM anip_cartes;

-- 5. Informations générales/ Exploration des données [table anip_etat_civil]
-- 5.1 Valeurs manquantes
SELECT 
    COUNT(*) AS total_lignes,
    SUM(Nom_Complet IS NULL) AS nom_manquant,
    SUM(Date_Naissance IS NULL) AS naissance_manquante,
    SUM(Commune IS NULL) AS commune_manquante,
    SUM(Type_Evenement IS NULL) AS type_manquant,
    SUM(Date_Evenement IS NULL) AS date_evenement_manquante
FROM anip_etat_civil
;

SELECT * FROM anip_enrolement;

-- 5.2 Pourcentage de valeurs incomplètes
 WITH corrupted AS (
    SELECT COUNT(*) AS corrupted_rows
    FROM anip_etat_civil
    WHERE Nom_Complet          REGEXP 'Ã|Â|¤'
       OR Commune              REGEXP 'Ã|Â|¤'
       OR Type_Evenement       REGEXP 'Ã|Â|¤'
),
total AS (
    SELECT COUNT(*) AS total_rows
    FROM anip_etat_civil
)
SELECT 
    c.corrupted_rows,
    t.total_rows,
    ROUND((c.corrupted_rows / t.total_rows) * 100, 2) AS pct_corrupted
FROM corrupted AS c
CROSS JOIN total AS t;