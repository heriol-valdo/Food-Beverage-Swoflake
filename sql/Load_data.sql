-- 1. CREATION ENVIRONNEMENT

-- Création base de données
CREATE OR REPLACE DATABASE FOOD_BEVERAGE;

-- Utilisation de la DB
USE DATABASE FOOD_BEVERAGE;

-- Création des schémas
CREATE OR REPLACE SCHEMA BRONZE;
CREATE OR REPLACE SCHEMA SILVER;

--- 1.1 Création d'un entrepôt virtuel TAILLE X-SMALL pour économiser les crédits (auto-suspend activé)
CREATE WAREHOUSE IF NOT EXISTS FOOD_BEVERAGE_WH
    WAREHOUSE_SIZE = 'X-SMALL'
    AUTO_SUSPEND   = 60        -- suspend après 60 secondes d'inactivité
    AUTO_RESUME    = TRUE
    COMMENT        = 'Entrepôt dédié au lab FOOD_BEVERAGE – économie de crédits';

-- Activer l'entrepôt
USE WAREHOUSE FOOD_BEVERAGE_WH;


-- 2. CREATION STAGE S3
CREATE OR REPLACE STAGE FOODBEVERAGE_STAGE
URL='s3://logbrain-datalake/datasets/food-beverage/';

 -- Lister le contenu du stage :
  list @FOODBEVERAGE_STAGE;

-- 3. FORMAT FICHIERS
CREATE OR REPLACE FILE FORMAT CSV_FORMAT
TYPE = 'CSV'
FIELD_OPTIONALLY_ENCLOSED_BY = '"'
SKIP_HEADER = 1;

CREATE OR REPLACE FILE FORMAT JSON_FORMAT
TYPE = 'JSON';


-- 4. TABLES BRONZE
CREATE OR REPLACE TABLE BRONZE.customer_demographics (
    customer_id     NUMBER          COMMENT 'Identifiant unique du client',
    name            VARCHAR(200)    COMMENT 'Nom complet du client',
    date_of_birth   DATE            COMMENT 'Date de naissance',
    gender          VARCHAR(20)     COMMENT 'Genre (Male / Female / Other)',
    region          VARCHAR(100)    COMMENT 'Région géographique',
    country         VARCHAR(100)    COMMENT 'Pays',
    city            VARCHAR(100)    COMMENT 'Ville',
    marital_status  VARCHAR(50)     COMMENT 'Statut marital',
    annual_income   NUMBER(12,2)    COMMENT 'Revenu annuel en USD'
)
COMMENT = 'Données démographiques brutes des clients – source S3';

---

CREATE OR REPLACE TABLE BRONZE.customer_service_interactions (
    interaction_id          VARCHAR(20)     COMMENT 'Identifiant unique de linteraction',
    customer_id             NUMBER          COMMENT 'Référence client',
    interaction_date        DATE            COMMENT 'Date de linteraction',
    interaction_type        VARCHAR(50)     COMMENT 'Canal : Phone, Email, Chat',
    issue_category          VARCHAR(100)    COMMENT 'Catégorie du problème',
    description             VARCHAR(2000)   COMMENT 'Description libre de linteraction',
    duration_minutes        NUMBER          COMMENT 'Durée en minutes',
    resolution_status       VARCHAR(50)     COMMENT 'Statut : Resolved, Pending, Escalated',
    follow_up_required      VARCHAR(5)      COMMENT 'Suivi requis : Yes / No',
    customer_satisfaction   NUMBER(2,0)     COMMENT 'Score satisfaction : 1 (mauvais) à 5 (excellent)'
)
COMMENT = 'Interactions service client brutes – source S3';

------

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

---

CREATE OR REPLACE TABLE BRONZE.promotions_data (
    promotion_id            VARCHAR(20)     COMMENT 'Identifiant unique de la promotion',
    product_category        VARCHAR(100)    COMMENT 'Catégorie produit ciblée',
    promotion_type          VARCHAR(100)    COMMENT 'Nom du type de promotion',
    discount_percentage     NUMBER(5,4)     COMMENT 'Taux de remise (ex : 0.15 = 15%)',
    start_date              DATE            COMMENT 'Date de début de la promotion',
    end_date                DATE            COMMENT 'Date de fin de la promotion',
    region                  VARCHAR(100)    COMMENT 'Région ciblée par la promotion'
)
COMMENT = 'Données promotionnelles brutes – source S3';

----

CREATE OR REPLACE TABLE BRONZE.marketing_campaigns (
    campaign_id         VARCHAR(20)     COMMENT 'Identifiant unique de la campagne',
    campaign_name       VARCHAR(200)    COMMENT 'Nom de la campagne',
    campaign_type       VARCHAR(50)     COMMENT 'Type : Print, Email, Content Marketing, etc.',
    product_category    VARCHAR(100)    COMMENT 'Catégorie produit ciblée',
    target_audience     VARCHAR(100)    COMMENT 'Audience cible : Families, Seniors, etc.',
    start_date          DATE            COMMENT 'Date de début',
    end_date            DATE            COMMENT 'Date de fin',
    region              VARCHAR(100)    COMMENT 'Région ciblée',
    budget              NUMBER(12,2)    COMMENT 'Budget alloué en USD',
    reach               NUMBER          COMMENT 'Nombre de personnes touchées',
    conversion_rate     NUMBER(6,4)     COMMENT 'Taux de conversion (ex : 0.06 = 6%)'
)
COMMENT = 'Campagnes marketing brutes – source S3';

----

CREATE OR REPLACE TABLE BRONZE.product_reviews (
    review_id           NUMBER          COMMENT 'Identifiant unique de lavis',
    product_id          VARCHAR(20)     COMMENT 'Identifiant produit (ASIN ou interne)',
    reviewer_id         VARCHAR(50)     COMMENT 'Identifiant du relecteur',
    reviewer_name       VARCHAR(200)    COMMENT 'Nom du relecteur',
    rating              NUMBER(2,0)     COMMENT 'Note de 1 à 5',
    review_date         DATE            COMMENT 'Date de publication de lavis',
    review_title        VARCHAR(500)    COMMENT 'Titre de lavis',
    review_text         VARCHAR(5000)   COMMENT 'Texte complet de lavis',
    product_category    VARCHAR(100)    COMMENT 'Catégorie du produit'
)
COMMENT = 'Avis produits bruts – source S3';

----

CREATE OR REPLACE TABLE BRONZE.logistics_and_shipping (
    shipment_id             VARCHAR(20)     COMMENT 'Identifiant unique de lexpédition',
    order_id                VARCHAR(20)     COMMENT 'Référence commande associée',
    ship_date               DATE            COMMENT 'Date dexpédition',
    estimated_delivery      DATE            COMMENT 'Date de livraison estimée',
    shipping_method         VARCHAR(50)     COMMENT 'Méthode : Standard, Express, Next Day',
    status                  VARCHAR(50)     COMMENT 'Statut : Delivered, Shipped, Returned, In Transit',
    shipping_cost           NUMBER(10,2)    COMMENT 'Coût dexpédition en USD',
    destination_region      VARCHAR(100)    COMMENT 'Région de destination',
    destination_country     VARCHAR(100)    COMMENT 'Pays de destination',
    carrier                 VARCHAR(200)    COMMENT 'Transporteur'
)
COMMENT = 'Données logistiques brutes – source S3';

---

CREATE OR REPLACE TABLE BRONZE.supplier_information (
    supplier_id         VARCHAR(20)     COMMENT 'Identifiant unique du fournisseur',
    supplier_name       VARCHAR(200)    COMMENT 'Raison sociale du fournisseur',
    product_category    VARCHAR(100)    COMMENT 'Catégorie de produits fournis',
    region              VARCHAR(100)    COMMENT 'Région du fournisseur',
    country             VARCHAR(100)    COMMENT 'Pays',
    city                VARCHAR(100)    COMMENT 'Ville',
    lead_time           NUMBER          COMMENT 'Délai dapprovisionnement en jours',
    reliability_score   NUMBER(4,2)     COMMENT 'Score de fiabilité (0 à 1)',
    quality_rating      VARCHAR(5)      COMMENT 'Note qualité : A, B, C'
)
COMMENT = 'Informations fournisseurs brutes – source S3';

----

CREATE OR REPLACE TABLE BRONZE.employee_records (
    employee_id     VARCHAR(20)     COMMENT 'Identifiant unique de lemployé',
    name            VARCHAR(200)    COMMENT 'Nom complet',
    date_of_birth   DATE            COMMENT 'Date de naissance',
    hire_date       DATE            COMMENT 'Date dembauche',
    department      VARCHAR(100)    COMMENT 'Département (Sales, Finance, etc.)',
    job_title       VARCHAR(200)    COMMENT 'Intitulé du poste',
    salary          NUMBER(12,2)    COMMENT 'Salaire annuel en USD',
    region          VARCHAR(100)    COMMENT 'Région de lemployé',
    country         VARCHAR(100)    COMMENT 'Pays',
    email           VARCHAR(200)    COMMENT 'Adresse email professionnelle'
)
COMMENT = 'Données RH brutes – source S3';

-- Inventaire niveau de stock par produit et entrepôt (json)

CREATE OR REPLACE TABLE BRONZE.inventory (
    raw_json VARIANT  -- stockage JSON natif dans Snowflake (format VARIANT)
)
COMMENT = 'Inventaire brut au format JSON – source S3';

---

CREATE OR REPLACE TABLE BRONZE.store_locations (
    raw_json VARIANT  -- stockage JSON natif dans Snowflake
)
COMMENT = 'Localisations magasins brutes au format JSON – source S3';

----

-- Format CSV réutilisable pour les COPY INTO
CREATE OR REPLACE FILE FORMAT FOOD_BEVERAGE_CSV_FORMAT
    TYPE                        = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    SKIP_HEADER                 = 1
    NULL_IF                     = ('NULL', 'null', '', 'N/A')
    EMPTY_FIELD_AS_NULL         = TRUE
    DATE_FORMAT                 = 'AUTO'
    TRIM_SPACE                  = TRUE
    ERROR_ON_COLUMN_COUNT_MISMATCH = FALSE;

-- Format JSON réutilisable
CREATE OR REPLACE FILE FORMAT FOOD_BEVERAGE_JSON_FORMAT
    TYPE        = 'JSON'
    STRIP_OUTER_ARRAY = TRUE;  -- le fichier est un tableau JSON []

-- 4.1 Chargement : customer_demographics
COPY INTO BRONZE.customer_demographics
FROM @FOODBEVERAGE_STAGE/customer_demographics.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';  -- continuer en cas d'erreur sur une ligne

-- 4.2 Chargement : customer_service_interactions
COPY INTO BRONZE.customer_service_interactions
FROM @FOODBEVERAGE_STAGE/customer_service_interactions.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.3 Chargement : financial_transactions
COPY INTO BRONZE.financial_transactions
FROM @FOODBEVERAGE_STAGE/financial_transactions.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.4 Chargement : promotions_data
COPY INTO BRONZE.promotions_data
FROM @FOODBEVERAGE_STAGE/promotions-data.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.5 Chargement : marketing_campaigns
COPY INTO BRONZE.marketing_campaigns
FROM @FOODBEVERAGE_STAGE/marketing_campaigns.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.6 Chargement : product_reviews
COPY INTO BRONZE.product_reviews
FROM @FOODBEVERAGE_STAGE/product_reviews.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.7 Chargement : logistics_and_shipping
COPY INTO BRONZE.logistics_and_shipping
FROM @FOODBEVERAGE_STAGE/logistics_and_shipping.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.8 Chargement : supplier_information
COPY INTO BRONZE.supplier_information
FROM @FOODBEVERAGE_STAGE/supplier_information.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.9 Chargement : employee_records
COPY INTO BRONZE.employee_records
FROM @FOODBEVERAGE_STAGE/employee_records.csv
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_CSV_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.10 Chargement : inventory (JSON → VARIANT)
COPY INTO BRONZE.inventory (raw_json)
FROM @FOODBEVERAGE_STAGE/inventory.json
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_JSON_FORMAT')
ON_ERROR    = 'CONTINUE';

-- 4.11 Chargement : store_locations (JSON → VARIANT)
COPY INTO BRONZE.store_locations (raw_json)
FROM @FOODBEVERAGE_STAGE/store_locations.json
FILE_FORMAT = (FORMAT_NAME = 'FOOD_BEVERAGE_JSON_FORMAT')
ON_ERROR    = 'CONTINUE';


-- 5. VÉRIFICATIONS POST-CHARGEMENT

-- Vérifier le nombre de lignes par table
SELECT 'customer_demographics'         AS table_name, COUNT(*) AS nb_lignes FROM BRONZE.customer_demographics
UNION ALL
SELECT 'customer_service_interactions', COUNT(*) FROM BRONZE.customer_service_interactions
UNION ALL
SELECT 'financial_transactions',        COUNT(*) FROM BRONZE.financial_transactions
UNION ALL
SELECT 'promotions_data',               COUNT(*) FROM BRONZE.promotions_data
UNION ALL
SELECT 'marketing_campaigns',           COUNT(*) FROM BRONZE.marketing_campaigns
UNION ALL
SELECT 'product_reviews',               COUNT(*) FROM BRONZE.product_reviews
UNION ALL
SELECT 'logistics_and_shipping',        COUNT(*) FROM BRONZE.logistics_and_shipping
UNION ALL
SELECT 'supplier_information',          COUNT(*) FROM BRONZE.supplier_information
UNION ALL
SELECT 'employee_records',              COUNT(*) FROM BRONZE.employee_records
UNION ALL
SELECT 'inventory',                     COUNT(*) FROM BRONZE.inventory
UNION ALL
SELECT 'store_locations',               COUNT(*) FROM BRONZE.store_locations
ORDER BY table_name;

-- Inspecter un échantillon de chaque table
SELECT * FROM BRONZE.customer_demographics          LIMIT 5;
SELECT * FROM BRONZE.financial_transactions         LIMIT 5;
SELECT * FROM BRONZE.marketing_campaigns            LIMIT 5;
SELECT * FROM BRONZE.promotions_data                LIMIT 5;
SELECT * FROM BRONZE.product_reviews                LIMIT 5;

-- Aperçu des données JSON (extraire les champs du VARIANT)
SELECT
    raw_json:product_id::STRING         AS product_id,
    raw_json:product_category::STRING   AS product_category,
    raw_json:region::STRING             AS region,
    raw_json:current_stock::NUMBER      AS current_stock,
    raw_json:reorder_point::NUMBER      AS reorder_point
FROM BRONZE.inventory
LIMIT 10;

SELECT
    raw_json:store_id::STRING       AS store_id,
    raw_json:store_name::STRING     AS store_name,
    raw_json:store_type::STRING     AS store_type,
    raw_json:region::STRING         AS region,
    raw_json:country::STRING        AS country,
    raw_json:city::STRING           AS city,
    raw_json:employee_count::NUMBER AS employee_count
FROM BRONZE.store_locations
LIMIT 10;