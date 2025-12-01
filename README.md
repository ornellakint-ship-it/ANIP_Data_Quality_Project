# ANIP_Data_Quality_Project
Projet de Data Quality et Data Analysis basé sur un jeu de données simulant les opérations de l’ANIP : nettoyage avancé, déduplication, analyses statistiques, modélisation prédictive et visualisation (SQL, Python, Power BI)


Ce projet reproduit un processus d’analyse et d’amélioration de la qualité des données inspiré des opérations de l’ANIP.
Il inclut :

* le **nettoyage**, la **normalisation** et la **fiabilisation** des données brutes ;
* l’intégration de plusieurs sources (enrôlement, état civil, production) ;
* la création de statistiques opérationnelles ;
* l’analyse des performances des centres d’enrôlement et de production ;
* la visualisation des résultats dans **Power BI** ;
* l'exploration d’un **modèle prédictif** simple pour comprendre les facteurs influençant les délais de production.

L’objectif : produire une base propre, exploitable, et obtenir des indicateurs utiles pour piloter la performance et la qualité du service.

---

##  **Quantification des corrections apportées aux données**

Un travail important de nettoyage et de transformation a été réalisé sur la base :

* **Dates normalisées** : toutes les dates converties du format texte au format `YYYY-MM-DD`.
* **Correction des caractères erronés** (UTF-8 / Latin1) →

  * 85.56% des valeurs des colonnes *Nom_Complet* et *Statut* présentaient des caractères incorrects → **100% corrigés**.
  * 52.87% des valeurs de la table *anip_etat_civil* contenaient des caractères erronés → **100% corrigés**.
* **Doublons supprimés** :

  * 5.35% de doublons avant nettoyage → **0% après nettoyage**.
* **Aucune valeur nulle** dans les variables clés après traitement.
* Harmonisation des valeurs catégorielles (*Statut*, *Sexe*, *Type_Document_Fourni*, etc.).

Ces corrections ont permis d’obtenir une base **fiable, cohérente et compatible avec les analyses statistiques et Power BI**.

---

## **Insights & Résultats d’analyse**

###  **Délais de production**

* Délai moyen **entre l’enrôlement et la production** : **4.98 jours**.
* Délai moyen **entre la production et l’impression** : **7.04 jours**.
* Délai moyen **global de production** : **15.90 jours**.
* Centres les plus lents pour la production : **Natitingou (16.29 j)**, **Porto-Novo (16.22 j)**, **Parakou (16 j)**.

---

###  **Efficacité et performance des centres**

* Centres les moins efficaces (score global) : **Djougou**, **Cotonou 2**, **Natitingou** (0.69 à 0.70).
* Centres avec les **plus forts taux de retraits** : **Porto-Novo**, **Djougou**, **Cotonou 1** (8.98% à 9.69%).
* Centres avec le **plus de rejets** : **Cotonou 1**, **Djougou**, **Parakou** (12.33% à 10.88%).
* **Taux de cartes retirées global** : **84.60%**.

---

###  **Statistiques générales**

* **Répartition par sexe** : 49.46% hommes / 50.54% femmes.
* **Ville la plus enregistrée** : Parakou (1057), suivie de Lokossa (1052).
* **Document le plus utilisé pour l’enrôlement** : Acte de naissance (59.69%).
* **Catégorie d’âge la plus enrôlée** : 31–45 ans.

---

##  **Analyse prédictive (Machine Learning)**

Une régression linéaire a été réalisée pour évaluer si :

* la **qualité de la photo**,
* la **qualité des empreintes**,

avaient un impact sur le **délai de production**.

### **Résultat : aucune relation significative observée.**

### Pourquoi ?

Les variables disponibles ne suffisent pas à expliquer les variations des délais.
D’autres facteurs ― **charge des centres, disponibilité des équipements, volumes quotidiens, workflow interne, pannes, files d’attente, ressources humaines**, etc. ― pourraient influencer la production mais **n’étaient pas présents dans la base de données**.

Cette analyse montre les limites des données actuelles et suggère des pistes d’amélioration pour la collecte future.

---

##  **Contenu du dépôt**

* `01_verification_données/` → analyses exploratoires et constats
* `02_corrections_données/` → scripts SQL de nettoyage et transformation
* `03_jointure_et_kpis/` → scripts d’analyse et statistiques
* `Power_BI/` → fichiers Power BI
* `Python/` → analyse prédictive
* `Données/` → échantillons originaux et nettoyés des datasets
* `Images` → Images
* `README.md` → documentation du projet

---

##  **Conclusion**

Ce projet démontre la valeur du nettoyage intensif des données, de l'analyse statistique et des visualisations interactives pour comprendre et optimiser les processus d’identification nationale. Il fournit une base solide pour des analyses futures, ainsi qu’une réflexion sur les indicateurs à collecter pour améliorer la performance et la qualité du service.




