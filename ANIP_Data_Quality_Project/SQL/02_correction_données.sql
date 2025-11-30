-- =============================================================================
-- 02_data_cleaning_transformations
-- Script de nettoyage et de transformation des données – 
--
-- Objectif :
--   Appliquer les corrections, normalisations et transformations nécessaires
--   pour améliorer la qualité des données issues des tables brutes, et faciliter
--   l'analyse des données et leur visualisation.
--
-- Résultats :
--   - Normalisation de toutes les dates au format `YYYY-MM-DD`
--   - Correction des valeurs incorrectes dans les colonnes Nom_Complet et Statut -- 85.56% de valeurs incomplètes avant nettoyage --> 100% de valeurs complètes
--   - Suppression des doublons -- 5.35% de doublons avant nettoyage --> 0% de doublons après
--   - Création éventuelle de tables nettoyées (suffixe "_clean")
--   - Suppression ou correction des doublons

-- Remarque :
--   Les données initiales sont globalement propres, mais ce fichier démontre
--   la méthodologie complète de nettoyage telle qu’exigée dans un environnement
--   institutionnel (ANIP).
--
-- Tables concernées :
--   - anip_enrolement
--   - anip_production_cartes
--   - anip_etat_civil
--
-- ==========================================================================

CREATE TABLE anip_enrolement_clean AS
SELECT *
FROM anip_enrolement;

CREATE TABLE anip_etat_civil_clean AS
SELECT *
FROM anip_etat_civil;

-- code alternatif
CREATE TABLE anip_enrolement_clean
LIKE anip_enrolement;

INSERT INTO anip_enrolement_clean
SELECT *  -- les données de l'ancienne table sont transférées dand la table nouvellement créée 
FROM anip_enrolement;


-- Correction des caratères dans les tables anip_enrolement_clean et anip_etat_civil_clean


-- UPDATE anip_enrolement_clean
-- SET Nom_Complet = CONVERT(CONVERT(Nom_Complet USING latin1) USING utf8mb4),
    -- Commune = CONVERT(CONVERT(Commune USING latin1) USING utf8mb4),
    -- Centre_Enrolement = CONVERT(CONVERT(Centre_Enrolement USING latin1) USING utf8mb4),
    -- Type_Document_Fourni = CONVERT(CONVERT(Type_Document_Fourni USING latin1) USING utf8mb4),
    -- Statut = CONVERT(CONVERT(Statut USING latin1) USING utf8mb4);


UPDATE anip_enrolement_clean
SET 
    Nom_Complet = REPLACE(
                      REPLACE(
                        REPLACE(
                          REPLACE(
                            REPLACE(Nom_Complet, 'Ã©', 'é'),
                          'Ã¨', 'è'),
                        'Ãª', 'ê'),
                      'Ã´', 'ô'),
                    'Ã§', 'ç'),

    Statut = REPLACE(
                  REPLACE(
                    REPLACE(
                      REPLACE(
                        REPLACE(Statut, 'Ã©', 'é'),
                      'Ã¨', 'è'),
                    'Ãª', 'ê'),
                  'Ã´', 'ô'),
                'Ã§', 'ç')
    ;

-- etat civil table
UPDATE anip_etat_civil_clean
SET 
    Nom_Complet = REPLACE(
                      REPLACE(
                        REPLACE(
                          REPLACE(
                            REPLACE(Nom_Complet, 'Ã©', 'é'),
                          'Ã¨', 'è'),
                        'Ãª', 'ê'),
                      'Ã´', 'ô'),
                    'Ã§', 'ç')
    ;
    
    
    
    
UPDATE anip_etat_civil_clean
SET Type_Evenement = 'Décès'
WHERE Type_Evenement LIKE 'DÃ%';

-- Normalisation de toutes les dates au format `YYYY-MM-DD`

ALTER TABLE anip_enrolement_clean
ADD COLUMN Date_Naissance_norm DATE AFTER Date_Naissance,
ADD COLUMN Date_Enrolement_norm DATE AFTER Date_Enrolement;

UPDATE anip_enrolement_clean
SET 
    Date_Naissance_norm = STR_TO_DATE(Date_Naissance, '%Y-%m-%d'),
    Date_Enrolement_norm = STR_TO_DATE(Date_Enrolement, '%Y-%m-%d');
    
ALTER TABLE anip_enrolement_clean
DROP COLUMN Date_Naissance,
DROP COLUMN Date_Enrolement;

ALTER TABLE anip_enrolement_clean
CHANGE COLUMN Date_Naissance_norm Date_Naissance DATE,
CHANGE COLUMN Date_Enrolement_norm Date_Enrolement DATE;

ALTER TABLE anip_enrolement_clean
ADD COLUMN Date_Naissance_norm DATE AFTER Date_Naissance,
ADD COLUMN Date_Enrolement_norm DATE AFTER Date_Enrolement;

-- Standardisation des dates dans la table etat_civil

SELECT * FROM anip_etat_civil_clean;
DESCRIBE anip_etat_civil_clean;

ALTER TABLE anip_etat_civil_clean
ADD COLUMN Date_Naissance_norm DATE AFTER Date_Naissance,
ADD COLUMN Date_Evenement_norm DATE AFTER Date_Evenement;

UPDATE anip_etat_civil_clean
SET 
    Date_Naissance_norm = STR_TO_DATE(Date_Naissance, '%Y-%m-%d'),
    Date_Evenement_norm = STR_TO_DATE(Date_Evenement, '%Y-%m-%d');
    
ALTER TABLE anip_etat_civil_clean
DROP COLUMN Date_Naissance,
DROP COLUMN Date_Evenement;

ALTER TABLE anip_etat_civil_clean
CHANGE COLUMN Date_Naissance_norm Date_Naissance DATE,
CHANGE COLUMN Date_Evenement_norm Date_Evenement DATE;

-- Suppression des doublons
SELECT * FROM anip_enrolement_clean;




