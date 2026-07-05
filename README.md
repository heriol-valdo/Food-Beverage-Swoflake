# 🥤 Data-Driven Marketing Analytics — Food & Beverage

> **Projet : Architecture Big Data**
> Analyse data-driven des ventes, promotions et campagnes marketing d'AnyCompany Food & Beverage avec **Snowflake**, **Streamlit** et **Machine Learning** (Snowpark Python).

---

## Table des matières

1. [Présentation du projet](#1-présentation-du-projet)
2. [Architecture du projet](#2-architecture-du-projet)
3. [Jeu de données](#3-jeu-de-données)
4. [Phase 1 — Data Preparation & Ingestion](#4-phase-1--data-preparation--ingestion)
   - 4.1 [Initialisation de l'environnement Snowflake](#41-initialisation-de-lenvironnement-snowflake)
   - 4.2 [Création du stage externe S3](#42-création-du-stage-externe-s3)
   - 4.3 [Définition des formats de fichiers](#43-définition-des-formats-de-fichiers)
   - 4.4 [Création des tables BRONZE](#44-création-des-tables-bronze)
   - 4.5 [Chargement des données](#45-chargement-des-données)
   - 4.6 [Data Cleaning — Schéma SILVER](#46-data-cleaning--schéma-silver)
5. [Phase 2 — Exploration & Analyses Business](#5-phase-2--exploration--analyses-business)
   - 5.1 [Sales Trends](#51-sales-trends)
   - 5.2 [Promotion Impact](#52-promotion-impact)
   - 5.3 [Campaign Performance](#53-campaign-performance)
6. [Phase 3 — Data Product & Machine Learning](#6-phase-3--data-product--machine-learning)
   - 6.1 [Création du Data Product (Schéma ANALYTICS)](#61-création-du-data-product-schéma-analytics)
   - 6.2 [Modèles Machine Learning](#62-modèles-machine-learning)
7. [Visualisations Streamlit](#7-visualisations-streamlit)
8. [Problèmes rencontrés et solutions](#8-problèmes-rencontrés-et-solutions)
9. [Structure du dépôt](#9-structure-du-dépôt)
10. [Synthèse business](#10-synthèse-business)

---

## 1. Présentation du projet

**AnyCompany Food & Beverage** est un fabricant de produits alimentaires et de boissons confronté à :

- Une **baisse des ventes** sans précédent sur le dernier exercice fiscal
- Une **réduction de 30 %** du budget marketing
- Une **chute de la part de marché de 28 % à 22 %** en 8 mois face à des concurrents *digital-first*

L'objectif fixé par la direction est de **passer de 22 % à 32 % de part de marché d'ici le T4 2025** en s'appuyant sur une stratégie **data-driven** et un budget contraint.

Ce projet reproduit les **trois phases** du parcours de transformation :

| Phase | Mission | Équipe |
|---|---|---|
| **Phase 1** | Préparation & ingestion des données | Data Engineering |
| **Phase 2** | Exploration & analyses business | Business Analyst / Data Analyst |
| **Phase 3** | Data Product & Machine Learning | Analytics Engineering / Data Science |

**Technologies utilisées :**

- **Snowflake** — entrepôt de données cloud (architecture **Bronze / Silver / Gold**)
- **AWS S3** — stockage source des fichiers bruts (`s3://logbrain-datalake/datasets/food-beverage/`)
- **Streamlit in Snowflake** — visualisation interactive
- **Snowpark Python** — Machine Learning natif Snowflake
- **scikit-learn** — modèles ML (K-Means, Random Forest, Gradient Boosting)
- **Plotly** — visualisations avancées dans les notebooks

---

## 2. Architecture du projet

L'architecture suit le pattern **Medallion (Bronze / Silver / Gold)**, standard de l'industrie data.

```
                ┌──────────────────┐
                │   AWS S3         │
                │  (CSV + JSON)    │
                └────────┬─────────┘
                         │ COPY INTO
                         ▼
                ┌──────────────────┐
                │   BRONZE         │  ← Données brutes
                │   (raw layer)    │
                └────────┬─────────┘
                         │ Cleaning + harmonisation
                         ▼
                ┌──────────────────┐
                │   SILVER         │  ← Données nettoyées
                │   (clean layer)  │
                └────────┬─────────┘
                         │ Jointures + KPIs + RFM
                         ▼
                ┌──────────────────┐
                │   ANALYTICS      │  ← Data Product (Gold)
                │   (gold layer)   │
                └────────┬─────────┘
                         │
                ┌────────┴─────────┐
                │                  │
                ▼                  ▼
         ┌────────────┐    ┌────────────┐
         │ Streamlit  │    │  ML Models │
         │ Dashboards │    │ (notebooks)│
         └────────────┘    └────────────┘
```

---

## 3. Jeu de données

Les fichiers sont hébergés dans le bucket S3 : `s3://logbrain-datalake/datasets/food-beverage/`

| Fichier | Format | Description |
|---|---|---|
| `customer_demographics.csv` | CSV | Données démographiques des clients (âge, genre, revenu, région) |
| `customer_service_interactions.csv` | CSV | Interactions service client (canal, satisfaction, statut résolution) |
| `financial_transactions.csv` | CSV | Transactions financières (ventes, refunds, paiements) |
| `promotions-data.csv` | CSV | Promotions actives (catégorie, remise, durée, région) |
| `marketing_campaigns.csv` | CSV | Campagnes marketing (canal, budget, reach, conversion) |
| `product_reviews.csv` | CSV | Avis clients sur les produits (note, sentiment, catégorie) |
| `logistics_and_shipping.csv` | CSV | Données logistiques (méthode, délais, transporteur) |
| `supplier_information.csv` | CSV | Informations fournisseurs (fiabilité, lead time, qualité) |
| `employee_records.csv` | CSV | Données RH (département, salaire, ancienneté) |
| `inventory.json` | JSON | Niveaux de stock par produit et entrepôt |
| `store_locations.json` | JSON | Localisation et caractéristiques des magasins |

---

## 4. Phase 1 — Data Preparation & Ingestion

### 4.1 Initialisation de l'environnement Snowflake

```sql
-- Création de la base de données dédiée au projet
CREATE OR REPLACE DATABASE FOOD_BEVERAGE;
USE DATABASE FOOD_BEVERAGE;

-- Architecture Medallion : 2 schémas pour les phases 1 et 2
CREATE OR REPLACE SCHEMA BRONZE;   -- données brutes
CREATE OR REPLACE SCHEMA SILVER;   -- données nettoyées

-- Création d'un entrepôt virtuel X-SMALL pour économiser les crédits
CREATE WAREHOUSE IF NOT EXISTS FOOD_BEVERAGE_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND   = 60        -- suspend après 60 secondes d'inactivité
    AUTO_RESUME    = TRUE
    COMMENT        = 'Entrepôt dédié au lab FOOD_BEVERAGE – économie de crédits';

USE WAREHOUSE FOOD_BEVERAGE_WH;
```

> Le warehouse X-SMALL avec auto-suspend à 60s permet de **maximiser l'autonomie du compte étudiant** (crédits limités).

### 4.2 Création du stage externe S3

```sql
-- Stage externe pointant vers le bucket S3 public du lab
CREATE OR REPLACE STAGE FOODBEVERAGE_STAGE
URL='s3://logbrain-datalake/datasets/food-beverage/';

-- Vérification des fichiers disponibles dans le stage
LIST @FOODBEVERAGE_STAGE;
```

> Un **stage externe** permet à Snowflake d'accéder aux fichiers S3 sans les copier en interne. Le bucket étant public, aucune configuration de credentials n'est requise.

### 4.3 Définition des formats de fichiers

```sql
-- Format CSV robuste pour tous les fichiers tabulaires
CREATE OR REPLACE FILE FORMAT FOOD_BEVERAGE_CSV_FORMAT
    TYPE                            = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY    = '"'        -- gère les champs entre guillemets
    SKIP_HEADER                     = 1          -- ignore la ligne d'en-tête
    NULL_IF                         = ('NULL', 'null', '', 'N/A')  -- chaînes traitées comme NULL
    EMPTY_FIELD_AS_NULL             = TRUE
    DATE_FORMAT                     = 'AUTO'     -- détection automatique des dates
    TRIM_SPACE                      = TRUE       -- supprime les espaces superflus
    ERROR_ON_COLUMN_COUNT_MISMATCH  = FALSE;     -- tolère les différences de colonnes

-- Format JSON pour les fichiers inventory et store_locations
CREATE OR REPLACE FILE FORMAT FOOD_BEVERAGE_JSON_FORMAT
    TYPE              = 'JSON'
    STRIP_OUTER_ARRAY = TRUE;   -- supprime le tableau racine [...] pour traiter chaque objet
```

> `STRIP_OUTER_ARRAY = TRUE` est essentiel car les fichiers JSON sont des **tableaux d'objets** : `[{...}, {...}]`. Sans cette option, Snowflake traiterait tout le fichier comme un seul VARIANT.

### 4.4 Création des tables BRONZE

Chaque fichier source dispose d'une table miroir dans le schéma `BRONZE`. Exemple pour les transactions financières :

```sql
CREATE OR REPLACE TABLE BRONZE.financial_transactions (
    transaction_id      VARCHAR(20)     COMMENT 'Identifiant unique de la transaction',
    transaction_date    DATE            COMMENT 'Date de la transaction',
    transaction_type    VARCHAR(50)     COMMENT 'Type : Sale, Refund, Investment, Tax Payment',
    amount              NUMBER(12,2)    COMMENT 'Montant en USD',
    payment_method      VARCHAR(50)     COMMENT 'Méthode de paiement',
    entity              VARCHAR(200)    COMMENT 'Entité / client concerné',
    region              VARCHAR(100)    COMMENT 'Région géographique',
    account_code        VARCHAR(20)     COMMENT 'Code comptable interne'
)
COMMENT = 'Transactions financières brutes – source S3';
```

Pour les fichiers JSON, on utilise un type **VARIANT** natif :

```sql
CREATE OR REPLACE TABLE BRONZE.inventory (
    raw_json VARIANT  -- stockage JSON natif dans Snowflake
)
COMMENT = 'Inventaire brut au format JSON – source S3';
```

> Les **commentaires** sur tables et colonnes sont essentiels pour la documentation automatique du data product.

### 4.5 Chargement des données

```sql
-- Chargement des CSV avec gestion d'erreurs souple
COPY INTO BRONZE.financial_transactions
FROM @FOODBEVERAGE_STAGE/financial_transactions.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';   -- continue en cas d'erreur sur une ligne

-- Chargement des JSON dans la colonne VARIANT
COPY INTO BRONZE.inventory (raw_json)
FROM @FOODBEVERAGE_STAGE/inventory.json
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_JSON_FORMAT')
ON_ERROR    = 'CONTINUE';
```

> `ON_ERROR = 'CONTINUE'` permet de tolérer quelques lignes malformées sans interrompre le chargement complet — utile sur des datasets réels.

### 4.6 Data Cleaning — Schéma SILVER

Pour chaque table BRONZE, une version nettoyée est créée dans SILVER avec :

- **Suppression des doublons** via `ROW_NUMBER() OVER (PARTITION BY id)`
- **Harmonisation des formats** (dates, casse, espaces)
- **Règles de qualité métier** (montants positifs, ratings 1-5, etc.)
- **Enrichissements calculés** (segments, tranches d'âge, indicateurs)

Exemple — `financial_transactions_clean` :

```sql
CREATE OR REPLACE TABLE SILVER.financial_transactions_clean AS
SELECT
    transaction_id,
    transaction_date,
    YEAR(transaction_date)                  AS transaction_year,
    MONTH(transaction_date)                 AS transaction_month,
    DATE_TRUNC('month', transaction_date)   AS transaction_month_date,
    TRIM(INITCAP(transaction_type))         AS transaction_type,
    -- Règle qualité : seuls les montants positifs sont conservés
    CASE WHEN amount > 0 THEN amount ELSE NULL END AS amount,
    TRIM(payment_method)                    AS payment_method,
    TRIM(entity)                            AS entity,
    TRIM(INITCAP(region))                   AS region,    -- normalisation casse
    account_code
FROM (
    -- Déduplication par transaction_id
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY transaction_date) AS rn
    FROM BRONZE.financial_transactions
    WHERE transaction_id IS NOT NULL
      AND transaction_date IS NOT NULL
)
WHERE rn = 1
  AND amount > 0;
```

Pour les **données JSON**, l'extraction se fait via la **notation `:champ::TYPE`** :

```sql
CREATE OR REPLACE TABLE SILVER.inventory_clean AS
SELECT
    raw_json:product_id::STRING             AS product_id,
    raw_json:product_category::STRING       AS product_category,
    raw_json:current_stock::NUMBER          AS current_stock,
    raw_json:reorder_point::NUMBER          AS reorder_point,
    raw_json:lead_time::NUMBER              AS lead_time_days,
    raw_json:last_restock_date::DATE        AS last_restock_date,
    -- Indicateur métier calculé : rupture imminente ?
    CASE
        WHEN raw_json:current_stock::NUMBER <= raw_json:reorder_point::NUMBER
        THEN TRUE ELSE FALSE
    END AS reorder_needed
FROM BRONZE.inventory
WHERE raw_json:product_id IS NOT NULL;
```

> La syntaxe `raw_json:champ::TYPE` est propre à Snowflake et permet une extraction performante du JSON sans flatten préalable.

**11 tables SILVER** sont produites au total :

| Table SILVER | Périmètre métier |
|---|---|
| `customer_demographics_clean` | Profils clients enrichis (âge calculé, revenu normalisé) |
| `customer_service_clean` | Interactions service client validées |
| `financial_transactions_clean` | Ventes nettoyées avec dimensions temporelles |
| `promotions_clean` | Promotions cohérentes avec durée calculée |
| `marketing_campaigns_clean` | Campagnes avec KPIs calculés (cost/conv, reach/$) |
| `product_reviews_clean` | Avis avec catégorisation de sentiment |
| `logistics_clean` | Expéditions avec flag `is_long_transit` |
| `supplier_clean` | Fournisseurs avec `reliability_tier` |
| `employee_clean` | Employés avec ancienneté calculée |
| `inventory_clean` | Stocks avec flag `reorder_needed` |
| `store_locations_clean` | Magasins extraits du JSON |

---

## 5. Phase 2 — Exploration & Analyses Business

Trois fichiers SQL d'analyse sont produits, chacun couvrant un axe stratégique.

### 5.1 Sales Trends

Fichier : `sql/sales_trends.sql`

**Analyses produites :**

- **Évolution mensuelle du CA** avec calcul du taux de croissance vs mois précédent (`LAG`)
- **Évolution annuelle** avec growth rate (%)
- **Performance par région** avec part de marché (window function `SUM() OVER ()`)
- **Saisonnalité** : CA cumulé par mois de l'année (toutes années confondues)
- **Top 10 entités** par chiffre d'affaires
- **Méthodes de paiement** les plus utilisées

Exemple de requête — évolution mensuelle :

```sql
SELECT
    transaction_month_date                      AS mois,
    TO_CHAR(transaction_month_date, 'YYYY-MM')  AS mois_label,
    COUNT(*)                                    AS nb_transactions,
    ROUND(SUM(amount), 2)                       AS ca_total,
    ROUND(AVG(amount), 2)                       AS panier_moyen,
    -- Comparaison automatique avec le mois précédent
    ROUND(SUM(amount) / NULLIF(LAG(SUM(amount))
        OVER (ORDER BY transaction_month_date), 0) - 1, 4) AS evolution_vs_mois_precedent
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
GROUP BY transaction_month_date
ORDER BY transaction_month_date;
```

### 5.2 Promotion Impact

Fichier : `sql/promotion_impact.sql`

**Analyses produites :**

- Vue d'ensemble des promotions par catégorie (remise moyenne, durée moyenne)
- **Comparaison ventes avec / sans promotion** (corrélation région × date)
- **Sensibilité par région** — uplift du panier moyen avec promo
- Efficacité des **types de promotions**
- Calendrier des promotions (densité mensuelle)

Cœur de l'analyse — détection des transactions sous promotion :

```sql
WITH transactions_avec_promo AS (
    SELECT
        t.transaction_id,
        t.amount,
        t.region,
        -- Flag : au moins une promo active ce jour-là dans cette région
        MAX(CASE
            WHEN t.transaction_date BETWEEN p.start_date AND p.end_date
             AND t.region = p.region
            THEN 1 ELSE 0
        END) AS avec_promo
    FROM SILVER.financial_transactions_clean t
    LEFT JOIN SILVER.promotions_clean p ON t.region = p.region
    WHERE t.transaction_type = 'Sale'
    GROUP BY t.transaction_id, t.amount, t.region
)
SELECT
    CASE WHEN avec_promo = 1 THEN 'Avec promotion' ELSE 'Sans promotion' END AS contexte,
    COUNT(*)              AS nb_transactions,
    ROUND(SUM(amount), 2) AS ca_total,
    ROUND(AVG(amount), 2) AS panier_moyen
FROM transactions_avec_promo
GROUP BY avec_promo;
```

> Le `JOIN` sur `région + plage de dates` permet d'identifier précisément quelles transactions ont eu lieu pendant une promotion active.

### 5.3 Campaign Performance

Fichier : `sql/campaign_performance.sql`

**Analyses produites :**

- Performance globale des campagnes (rang par conversion, par coût)
- **ROI par canal** (`reach_per_euro`)
- Performance par catégorie produit et audience
- **Lien campagnes ↔ ventes** (CA généré pendant la période)
- Corrélation **avis produits ↔ performance marketing**
- Évolution annuelle de l'investissement marketing

Calcul du ROI par campagne (jointure région × période) :

```sql
WITH campagnes_ventes AS (
    SELECT
        c.campaign_id,
        c.budget,
        SUM(t.amount) AS ca_pendant_campagne
    FROM SILVER.marketing_campaigns_clean c
    LEFT JOIN SILVER.financial_transactions_clean t
           ON t.region = c.region
          AND t.transaction_date BETWEEN c.start_date AND c.end_date
          AND t.transaction_type = 'Sale'
    GROUP BY c.campaign_id, c.budget
)
SELECT
    campaign_id,
    ROUND(ca_pendant_campagne, 2) AS ca_total,
    -- ROI simplifié : CA généré / Budget investi
    CASE WHEN budget > 0
         THEN ROUND(ca_pendant_campagne / budget, 2)
         ELSE NULL
    END AS roi_estime
FROM campagnes_ventes
ORDER BY roi_estime DESC NULLS LAST;
```

---

## 6. Phase 3 — Data Product & Machine Learning

### 6.1 Création du Data Product (Schéma ANALYTICS)

Le schéma `ANALYTICS` constitue la **couche Gold** : tables enrichies, prêtes pour la BI et le ML.

```sql
CREATE SCHEMA IF NOT EXISTS ANALYTICS
    COMMENT = 'Couche Gold – tables enrichies prêtes pour BI et ML';
```

**Tables analytiques produites :**

| Table ANALYTICS | Granularité | Contenu |
|---|---|---|
| `fact_sales_enriched` | 1 ligne / transaction | Vente + flags promo/campagne actives + dimensions temporelles |
| `dim_customer_enriched` | 1 ligne / client | Profil + segments démographiques + indicateurs satisfaction |
| `analytics_marketing_roi` | 1 ligne / campagne | ROI calculé + lien avec avis produits |
| `analytics_inventory_risk` | 1 ligne / produit | Statut stock (CRITIQUE / URGENT / ATTENTION / OK) |

Cœur du modèle — `fact_sales_enriched` joint chaque vente à la **promotion active** et à la **campagne active** :

```sql
CREATE OR REPLACE TABLE ANALYTICS.fact_sales_enriched AS
WITH sales AS (
    SELECT * FROM SILVER.financial_transactions_clean
    WHERE transaction_type = 'Sale'
),
-- Récupère la promotion la plus avantageuse au moment de la vente
promo_context AS (
    SELECT DISTINCT
        t.transaction_id,
        p.promotion_id,
        p.promotion_type,
        p.discount_pct_display
    FROM SILVER.financial_transactions_clean t
    JOIN SILVER.promotions_clean p
      ON t.region = p.region
     AND t.transaction_date BETWEEN p.start_date AND p.end_date
    WHERE t.transaction_type = 'Sale'
    -- 1 seule promo par transaction : celle avec la plus grosse remise
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY t.transaction_id
        ORDER BY p.discount_pct_display DESC
    ) = 1
)
SELECT
    s.transaction_id,
    s.transaction_date,
    s.region,
    s.amount,
    -- Flags ML-ready
    CASE WHEN pc.promotion_id IS NOT NULL THEN TRUE ELSE FALSE END AS has_promotion,
    pc.promotion_type,
    pc.discount_pct_display AS promo_discount_pct
FROM sales s
LEFT JOIN promo_context pc ON s.transaction_id = pc.transaction_id;
```

> La clause `QUALIFY` (propre à Snowflake) filtre après l'application des fonctions fenêtre, évitant une sous-requête imbriquée.

**Vues analytiques** créées pour faciliter l'accès Streamlit / BI :

- `v_kpi_marketing` — KPIs marketing globaux par année
- `v_client_segments` — Répartition des clients par segment
- `v_stock_alerts` — Alertes stock CRITIQUE / URGENT

### 6.2 Modèles Machine Learning

Trois notebooks Snowflake exécutés avec **Snowpark Python** :

#### 6.2.1 Customer Segmentation (`ml/customer_segmentation.ipynb`)

**Objectif :** Identifier des segments clients homogènes basés sur le comportement d'achat.

- **Algorithme :** K-Means (K=4)
- **Features :** Récence, Fréquence, Montant total, Panier moyen, Ancienneté (RFM)
- **Méthodes :** Méthode du coude + score de silhouette pour déterminer K
- **Sortie :** Table `ANALYTICS.ML_CUSTOMER_SEGMENTS`

**Segments identifiés :**

| Segment | Critères | Action marketing |
|---|---|---|
| 🏆 **Champions** | Récence < 90j ET fréquence > 5 | Programme VIP, accès anticipé |
| 💎 **Clients Fidèles** | Récence < 180j ET montant > médiane | Cross-sell, fidélité progressive |
| ⚠️ **À Réactiver** | Récence intermédiaire | Re-engagement remise 15-20 % |
| 😴 **Clients Dormants** | Récence > 300j | Campagne "Vous nous manquez" 25-30 % |

Extraction des features via SQL :

```sql
SELECT
    t.entity AS customer_entity,
    t.region,
    -- R : Récence
    DATEDIFF('day', MAX(t.transaction_date), CURRENT_DATE())  AS recence,
    -- F : Fréquence
    COUNT(t.transaction_id)                                   AS frequence,
    -- M : Montant
    ROUND(SUM(t.amount), 2)                                   AS montant_total,
    ROUND(AVG(t.amount), 2)                                   AS panier_moyen
FROM FOOD_BEVERAGE.ANALYTICS.fact_sales_enriched t
GROUP BY t.entity, t.region
HAVING COUNT(*) >= 2;   -- exclut les acheteurs uniques
```

#### 6.2.2 Purchase Propensity (`ml/purchase_propensity.ipynb`)

**Objectif :** Prédire la probabilité qu'un client achète lors d'une prochaine campagne.

- **Algorithme :** Random Forest Classifier (200 arbres, max_depth=8)
- **Variable cible :** `a_achete` (1 = a acheté pendant une campagne, 0 sinon)
- **Features :** RFM + démographie + contexte campagne (canal, budget, conversion_rate)
- **Métrique :** AUC-ROC
- **Validation :** Cross-validation 5-fold + stratification
- **Sortie :** Table `ANALYTICS.ML_PURCHASE_PROPENSITY` avec score de propension par client

Segments de propension produits :

```python
df_scored['segment_propension'] = pd.cut(
    df_scored['propension_achat'],
    bins=[0, 0.25, 0.5, 0.75, 1],
    labels=['Faible', 'Modérée', 'Élevée', 'Très élevée'],
    include_lowest=True
)
```

#### 6.2.3 Promotion Response Model (`ml/promotion_response_model.ipynb`)

**Objectif :** Prédire le CA généré par une promotion pour optimiser le budget.

- **Algorithme :** Gradient Boosting Regressor (200 estimateurs, lr=0.05)
- **Variable cible :** `ca_pendant_promo` (régression)
- **Features :** Type promo, remise, durée, catégorie, région, saison, baseline région
- **Métriques :** R², MAE, RMSE
- **Fonctionnalité avancée :** **Simulation de scénarios** — prédiction du CA pour différents taux de remise (5 % à 30 %)
- **Sortie :** Table `ANALYTICS.ML_PROMOTION_RESPONSE`

Calcul de l'uplift (surperformance vs baseline hors promo) :

```sql
-- CA moyen journalier hors promotion par région (baseline)
SELECT
    region,
    ROUND(AVG(amount), 2) AS ca_moyen_hors_promo
FROM FOOD_BEVERAGE.ANALYTICS.fact_sales_enriched
WHERE has_promotion = FALSE
GROUP BY region;
```

```python
# Calcul de l'uplift en %
df_promo['uplift_ca']  = df_promo['ca_pendant_promo'] - df_promo['ca_moy_hors_promo']
df_promo['uplift_pct'] = np.where(
    df_promo['ca_moy_hors_promo'] > 0,
    (df_promo['uplift_ca'] / df_promo['ca_moy_hors_promo'] * 100).round(2),
    0
)
```

> **Export Snowpark :** chaque notebook écrit ses résultats dans une table `ANALYTICS.ML_*` directement consommable par les dashboards Streamlit, sans réseau ni fichier intermédiaire.

---

## 7. Visualisations Streamlit

Trois dashboards déployés via **Streamlit in Snowflake** (connexion automatique via `get_active_session()`).

### 7.1 `streamlit/sales_dashboard.py`

Dashboard principal des ventes :

- **KPI cards** : CA total, nombre de transactions, panier moyen, nombre de régions
![KPI cards](streamlit/assets/KPI_cards.png)

- **Évolution mensuelle du CA** (barres + ligne combinées)
![Évolution mensuelle du CA](streamlit/assets/evolution_mensuelle_du_CA.png)

- **Performance par région** (barres horizontales + tableau détaillé)
![Performance par région](streamlit/assets/performance_par_region.png)

- **Saisonnalité** (CA cumulé par mois calendaire)
![Saisonnalité](streamlit/assets/saisonnalite.png)

- **Méthodes de paiement** (camembert + barres)
![Méthodes de paiement](streamlit/assets/paiement.png)


### 7.2 `streamlit/promotion_analysis.py`

Analyse de l'impact promotionnel :

- Vue d'ensemble des promotions par catégorie
![Vue d'ensemble des promotions par catégorie](streamlit/assets/vue_ensemble_par_categorie.png)

- **Comparaison KPIs Avec vs Sans promotion** avec uplift calculé
![Comparaison KPIs Avec vs Sans promotion](streamlit/assets/comparaison_kpIs_avec_vs_sans_promotion.png) 

- **Sensibilité par région** (graphique en barres groupées)
![Sensibilité par région](streamlit/assets/sensibilite_par_region.png) 

- **Filtre interactif** par type de promotion
![Filtre interactif](streamlit/assets/filtre_interactif.png) 

### 7.3 `streamlit/marketing_roi.py`

Pilotage du ROI marketing :

- **Filtres dynamiques** : années, catégories, régions
![Filtres dynamiques](streamlit/assets/filtres_dynamiques.png) 

- KPI globaux : nb campagnes, budget total, ROI moyen
![KPI globaux](streamlit/assets/kpi_globaux.png) 

- **Performance par canal** (taux de conversion + scatter budget/ROI)
![Performance par canal](streamlit/assets/performance_par_canal.png) 

- **Top 10 campagnes** par ROI (tableau interactif)
![Top 10 campagnes](streamlit/assets/top_10_campagnes.png) 

- Évolution annuelle du budget par canal (barres empilées)
![Évolution annuelle du budget par canal](streamlit/assets/evolution_annuelle_du_budget_par_canal.png) 

> Tous les dashboards utilisent `@st.cache_data(ttl=600)` pour limiter la consommation de crédits Snowflake.

---

## 8. Problèmes rencontrés et solutions

| Problème | Cause | Solution apportée |
|---|---|---|
| Erreurs de parsing CSV | Lignes mal formées dans certains fichiers | `ON_ERROR = 'CONTINUE'` + `ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE` |
| Casse incohérente sur `region`, `category` | Variations « Europe », « europe », « EUROPE » dans les sources | Normalisation systématique via `INITCAP(TRIM())` dans la couche SILVER |
| Doublons de transactions | Quelques `transaction_id` apparaissaient deux fois | Déduplication via `ROW_NUMBER() OVER (PARTITION BY id)` puis filtre `rn = 1` |
| Montants négatifs ou nuls | Quelques transactions invalides en source | Filtre `amount > 0` lors du chargement SILVER |
| Déséquilibre des classes ML | Beaucoup plus de "non acheteurs" que d'"acheteurs" | `class_weight='balanced'` dans Random Forest + stratification du split train/test |
| Données JSON imbriquées | `inventory.json` et `store_locations.json` au format `[{...}]` | Type `VARIANT` + extraction `raw_json:champ::TYPE` côté SILVER |
| Notebooks ML hors Snowflake | Pas d'accès direct à l'API Snowflake depuis local | Utilisation de **Snowpark Python** + `get_active_session()` natif dans Snowflake Notebooks |

---

## 9. Structure du dépôt

```
project-name/
│
├── sql/                            ← Scripts SQL ETL et analyses
│   ├── Load_data.sql               ← Phase 1 : Création BRONZE + chargement S3
│   ├── clean_data.sql              ← Phase 1 : Nettoyage BRONZE → SILVER
│   ├── sales_trends.sql            ← Phase 2 : Analyses tendances ventes
│   ├── promotion_impact.sql        ← Phase 2 : Analyses impact promotions
│   └── campaign_performance.sql    ← Phase 2 + Phase 3 : Performance campagnes + Data Product ANALYTICS
│
├── streamlit/                      ← Dashboards Streamlit in Snowflake
│   ├── sales_dashboard.py          ← Dashboard ventes principal
│   ├── promotion_analysis.py       ← Analyse promotions
│   └── marketing_roi.py            ← Pilotage ROI marketing
│   └── assets                      ← Capture des écrans des resultats Streamlit 
│
├── ml/                             ← Notebooks Snowflake (Snowpark Python)
│   ├── customer_segmentation.ipynb     ← K-Means RFM
│   ├── purchase_propensity.ipynb       ← Random Forest – propension à l'achat
│   └── promotion_response_model.ipynb  ← Gradient Boosting – réponse aux promos
│
├── README.md                       ← Ce fichier — documentation complète
└── business_insights.md            ← Synthèse des constats business
```

---

## 10. Synthèse business

L'ensemble des constats métier, recommandations stratégiques et impacts business potentiels sont détaillés dans **`business_insights.md`**.

Points clés à retenir :

- **Les promotions** influencent significativement certaines catégories (notamment Organic Beverages)
- Les **Champions** (5-10 % des clients) génèrent une part disproportionnée du CA
- Le **canal Email** présente le meilleur reach/€ ; le **Print** le plus faible
- Les remises **15 %-20 %** sur **14-21 jours** offrent l'uplift optimal
- La **saisonnalité** (oct-déc) doit concentrer 40 % du budget promotionnel restant

> Voir [`business_insights.md`](business_insights.md) pour le détail des analyses, KPIs et recommandations.

---
