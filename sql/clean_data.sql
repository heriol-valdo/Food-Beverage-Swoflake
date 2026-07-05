--   Ce script transforme les données brutes du schéma BRONZE en données nettoyées dans le schéma SILVER.

USE DATABASE FOOD_BEVERAGE;
USE WAREHOUSE FOOD_BEVERAGE_WH;

-- SILVER 1 : customer_demographics_clean par la Suppression des doublons sur customer_id

CREATE OR REPLACE TABLE SILVER.customer_demographics_clean AS
WITH deduplicated AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY customer_id) AS rn
    FROM BRONZE.customer_demographics
    WHERE customer_id IS NOT NULL
)
SELECT
    customer_id,
    TRIM(name)                                                    AS name,
    -- TRY_CAST accepte le format implicite YYYY-MM-DD
    TRY_CAST(date_of_birth AS DATE)                               AS date_of_birth,
    DATEDIFF('year', TRY_CAST(date_of_birth AS DATE), CURRENT_DATE()) AS age,
    TRIM(gender)                                                  AS gender,
    TRIM(region)                                                  AS region,
    TRIM(country)                                                 AS country,
    TRIM(city)                                                    AS city,
    TRIM(marital_status)                                          AS marital_status,
    TRY_TO_NUMBER(REPLACE(REPLACE(annual_income, ' ', ''), ',', '')) AS annual_income
FROM deduplicated
WHERE rn = 1
  AND name IS NOT NULL
  AND TRY_CAST(date_of_birth AS DATE) IS NOT NULL;

COMMENT ON TABLE SILVER.customer_demographics_clean IS
    'Données démographiques clients nettoyées : doublons supprimés, dates castées, revenus normalisés';

-- SILVER 2 : customer_service_clean par la Suppression des doublons sur interaction_id

CREATE OR REPLACE TABLE SILVER.customer_service_clean AS
WITH deduplicated AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY interaction_id ORDER BY interaction_id) AS rn
    FROM BRONZE.customer_service_interactions
    WHERE interaction_id IS NOT NULL
)
SELECT
    interaction_id,
    customer_id,
    -- Conversion sécurisée de la date
    TRY_CAST(interaction_date AS DATE)                                        AS interaction_date,
    TRIM(INITCAP(interaction_type))                                           AS interaction_type,
    TRIM(INITCAP(issue_category))                                             AS issue_category,
    description,
    CASE WHEN duration_minutes > 0 THEN duration_minutes ELSE NULL END        AS duration_minutes,
    TRIM(INITCAP(resolution_status))                                          AS resolution_status,
    -- Conversion Yes/No en booléen
    CASE WHEN UPPER(TRIM(follow_up_required)) = 'YES' THEN TRUE ELSE FALSE END AS follow_up_required,
    -- Satisfaction valide entre 1 et 5 uniquement
    CASE WHEN customer_satisfaction BETWEEN 1 AND 5
         THEN customer_satisfaction ELSE NULL END                              AS customer_satisfaction
FROM deduplicated
WHERE rn = 1
  AND TRY_CAST(interaction_date AS DATE) IS NOT NULL;  -- dates valides uniquement


-- SILVER 3 : financial_transactions_clean par le Suppression des doublons sur transaction_id

CREATE OR REPLACE TABLE SILVER.financial_transactions_clean AS
SELECT
    transaction_id,
    transaction_date,
    YEAR(transaction_date)                  AS transaction_year,
    MONTH(transaction_date)                 AS transaction_month,
    DATE_TRUNC('month', transaction_date)   AS transaction_month_date,
    TRIM(INITCAP(transaction_type))         AS transaction_type,
    -- Seuls les montants positifs sont conservés
    CASE WHEN amount > 0 THEN amount ELSE NULL END AS amount,
    TRIM(payment_method)                    AS payment_method,
    TRIM(entity)                            AS entity,
    TRIM(INITCAP(region))                   AS region,
    account_code
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY transaction_id ORDER BY transaction_date) AS rn
    FROM BRONZE.financial_transactions
    WHERE transaction_id IS NOT NULL
      AND transaction_date IS NOT NULL
)
WHERE rn = 1
  AND amount > 0;  -- exclure les montants nuls ou négatifs

-- SILVER 4 : promotions_clean par la Suppression des doublons sur promotion_id

CREATE OR REPLACE TABLE SILVER.promotions_clean AS
WITH deduplicated AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY promotion_id ORDER BY promotion_id) AS rn
    FROM BRONZE.promotions_data
    WHERE promotion_id IS NOT NULL
      AND TRY_CAST(start_date AS DATE) IS NOT NULL
      AND TRY_CAST(end_date AS DATE)   IS NOT NULL
      AND discount_percentage BETWEEN 0 AND 1
)
SELECT
    promotion_id,
    TRIM(INITCAP(product_category))                                 AS product_category,
    TRIM(promotion_type)                                            AS promotion_type,
    discount_percentage,
    ROUND(discount_percentage * 100, 1)                             AS discount_pct_display,
    TRY_CAST(start_date AS DATE)                                    AS start_date,
    TRY_CAST(end_date AS DATE)                                      AS end_date,
    DATEDIFF('day', TRY_CAST(start_date AS DATE),
                    TRY_CAST(end_date AS DATE))                     AS duration_days,
    TRIM(INITCAP(region))                                           AS region
FROM deduplicated
WHERE rn = 1
  AND TRY_CAST(end_date AS DATE) >= TRY_CAST(start_date AS DATE);  -- cohérence temporelle

-- SILVER 5 : marketing_campaigns_clean par la Suppression des doublons sur campaign_id

CREATE OR REPLACE TABLE SILVER.marketing_campaigns_clean AS
SELECT
    campaign_id,
    TRIM(campaign_name)                         AS campaign_name,
    TRIM(INITCAP(campaign_type))                AS campaign_type,
    TRIM(INITCAP(product_category))             AS product_category,
    TRIM(INITCAP(target_audience))              AS target_audience,
    start_date,
    end_date,
    DATEDIFF('day', start_date, end_date)       AS duration_days,
    YEAR(start_date)                            AS campaign_year,
    TRIM(INITCAP(region))                       AS region,
    CASE WHEN budget > 0 THEN budget ELSE NULL END AS budget,
    reach,
    conversion_rate,
    -- Nombre estimé de conversions
    ROUND(reach * conversion_rate)              AS estimated_conversions,
    -- Coût par conversion (budget / conversions estimées)
    CASE
        WHEN reach * conversion_rate > 0
        THEN ROUND(budget / (reach * conversion_rate), 2)
        ELSE NULL
    END AS cost_per_conversion,
    -- ROI approximatif : reach / budget (portée par dollar investi)
    CASE
        WHEN budget > 0 THEN ROUND(reach / budget, 4)
        ELSE NULL
    END AS reach_per_dollar
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY start_date) AS rn
    FROM BRONZE.marketing_campaigns
    WHERE campaign_id IS NOT NULL
      AND budget > 0
      AND conversion_rate BETWEEN 0 AND 1
)
WHERE rn = 1;

-- SILVER 6 : product_reviews_clean par la Suppression des doublons sur review_id

CREATE OR REPLACE TABLE SILVER.product_reviews_clean AS
SELECT
    review_id,
    product_id,
    reviewer_id,
    TRIM(reviewer_name)                         AS reviewer_name,
    rating,
    review_date,
    YEAR(review_date)                           AS review_year,
    TRIM(review_title)                          AS review_title,
    review_text,
    TRIM(INITCAP(product_category))             AS product_category,
    -- Catégorisation du sentiment à partir de la note
    CASE
        WHEN rating >= 4 THEN 'Positive'
        WHEN rating = 3  THEN 'Neutral'
        ELSE                  'Negative'
    END AS sentiment_category
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY review_id ORDER BY review_date) AS rn
    FROM BRONZE.product_reviews
    WHERE review_id IS NOT NULL
      AND rating BETWEEN 1 AND 5
)
WHERE rn = 1;


-- SILVER 7 : logistics_clean par la Suppression des doublons sur shipment_id

CREATE OR REPLACE TABLE SILVER.logistics_clean AS
SELECT
    shipment_id,
    order_id,
    ship_date,
    estimated_delivery,
    DATEDIFF('day', ship_date, estimated_delivery)  AS estimated_transit_days,
    TRIM(INITCAP(shipping_method))                  AS shipping_method,
    TRIM(INITCAP(status))                           AS status,
    CASE WHEN shipping_cost > 0 THEN shipping_cost ELSE NULL END AS shipping_cost,
    TRIM(INITCAP(destination_region))               AS destination_region,
    TRIM(INITCAP(destination_country))              AS destination_country,
    TRIM(carrier)                                   AS carrier,
    -- Indicateur de retard potentiel (livraison > 7 jours)
    CASE
        WHEN DATEDIFF('day', ship_date, estimated_delivery) > 7 THEN TRUE
        ELSE FALSE
    END AS is_long_transit
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY shipment_id ORDER BY ship_date) AS rn
    FROM BRONZE.logistics_and_shipping
    WHERE shipment_id IS NOT NULL
      AND ship_date IS NOT NULL
)
WHERE rn = 1;


-- SILVER 8 : supplier_clean

CREATE OR REPLACE TABLE SILVER.supplier_clean AS
SELECT
    supplier_id,
    TRIM(supplier_name)                     AS supplier_name,
    TRIM(INITCAP(product_category))         AS product_category,
    TRIM(INITCAP(region))                   AS region,
    TRIM(INITCAP(country))                  AS country,
    TRIM(INITCAP(city))                     AS city,
    CASE WHEN lead_time > 0 THEN lead_time ELSE NULL END AS lead_time,
    reliability_score,
    UPPER(quality_rating)                   AS quality_rating,
    -- Segment de fiabilité fournisseur
    CASE
        WHEN reliability_score >= 0.85 THEN 'High'
        WHEN reliability_score >= 0.70 THEN 'Medium'
        ELSE 'Low'
    END AS reliability_tier
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY supplier_id ORDER BY supplier_name) AS rn
    FROM BRONZE.supplier_information
    WHERE supplier_id IS NOT NULL
)
WHERE rn = 1;


-- SILVER 9 : employee_clean

CREATE OR REPLACE TABLE SILVER.employee_clean AS
SELECT
    employee_id,
    TRIM(INITCAP(name))                         AS name,
    date_of_birth,
    hire_date,
    DATEDIFF('year', hire_date, CURRENT_DATE()) AS years_of_service,
    TRIM(INITCAP(department))                   AS department,
    TRIM(job_title)                             AS job_title,
    CASE WHEN salary > 0 THEN salary ELSE NULL END AS salary,
    TRIM(INITCAP(region))                       AS region,
    TRIM(INITCAP(country))                      AS country,
    LOWER(TRIM(email))                          AS email
FROM (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY hire_date) AS rn
    FROM BRONZE.employee_records
    WHERE employee_id IS NOT NULL
      AND salary > 0
)
WHERE rn = 1;


-- SILVER 10 : inventory_clean 

CREATE OR REPLACE TABLE SILVER.inventory_clean AS
SELECT
    raw_json:product_id::STRING             AS product_id,
    raw_json:product_category::STRING       AS product_category,
    raw_json:region::STRING                 AS region,
    raw_json:country::STRING                AS country,
    raw_json:warehouse::STRING              AS warehouse,
    raw_json:current_stock::NUMBER          AS current_stock,
    raw_json:reorder_point::NUMBER          AS reorder_point,
    raw_json:lead_time::NUMBER              AS lead_time_days,
    raw_json:last_restock_date::DATE        AS last_restock_date,
    -- Indicateur de rupture imminente
    CASE
        WHEN raw_json:current_stock::NUMBER <= raw_json:reorder_point::NUMBER
        THEN TRUE ELSE FALSE
    END AS reorder_needed
FROM BRONZE.inventory
WHERE raw_json:product_id IS NOT NULL;

-- SILVER 11 : store_locations_clean 

CREATE OR REPLACE TABLE SILVER.store_locations_clean AS
SELECT
    raw_json:store_id::STRING           AS store_id,
    raw_json:store_name::STRING         AS store_name,
    raw_json:store_type::STRING         AS store_type,
    raw_json:region::STRING             AS region,
    raw_json:country::STRING            AS country,
    raw_json:city::STRING               AS city,
    raw_json:address::STRING            AS address,
    raw_json:postal_code::VARCHAR       AS postal_code,
    raw_json:square_footage::NUMBER     AS square_footage,
    raw_json:employee_count::NUMBER     AS employee_count
FROM BRONZE.store_locations
WHERE raw_json:store_id IS NOT NULL;

-- VÉRIFICATION FINALE : Récapitulatif des tables SILVER

SELECT 'customer_demographics_clean'    AS table_silver, COUNT(*) AS nb_lignes FROM SILVER.customer_demographics_clean
UNION ALL
SELECT 'customer_service_clean',         COUNT(*) FROM SILVER.customer_service_clean
UNION ALL
SELECT 'financial_transactions_clean',   COUNT(*) FROM SILVER.financial_transactions_clean
UNION ALL
SELECT 'promotions_clean',               COUNT(*) FROM SILVER.promotions_clean
UNION ALL
SELECT 'marketing_campaigns_clean',      COUNT(*) FROM SILVER.marketing_campaigns_clean
UNION ALL
SELECT 'product_reviews_clean',          COUNT(*) FROM SILVER.product_reviews_clean
UNION ALL
SELECT 'logistics_clean',                COUNT(*) FROM SILVER.logistics_clean
UNION ALL
SELECT 'supplier_clean',                 COUNT(*) FROM SILVER.supplier_clean
UNION ALL
SELECT 'employee_clean',                 COUNT(*) FROM SILVER.employee_clean
UNION ALL
SELECT 'inventory_clean',                COUNT(*) FROM SILVER.inventory_clean
UNION ALL
SELECT 'store_locations_clean',          COUNT(*) FROM SILVER.store_locations_clean
ORDER BY table_silver;
