
USE DATABASE FOOD_BEVERAGE;
USE SCHEMA SILVER;
USE WAREHOUSE FOOD_BEVERAGE_WH;

-- Vue d'ensemble des promotions par catégorie

SELECT
    product_category,
    COUNT(*)                                AS nb_promotions,
    ROUND(AVG(discount_pct_display), 1)     AS remise_moyenne_pct,
    MIN(discount_pct_display)               AS remise_min_pct,
    MAX(discount_pct_display)               AS remise_max_pct,
    ROUND(AVG(duration_days), 0)            AS duree_moyenne_jours
FROM SILVER.promotions_clean
GROUP BY product_category
ORDER BY nb_promotions DESC;

-- Promotions actives par région

SELECT
    region,
    COUNT(DISTINCT promotion_id)            AS nb_promotions,
    COUNT(DISTINCT product_category)        AS nb_categories_couvertes,
    ROUND(AVG(discount_pct_display), 1)     AS remise_moyenne_pct,
    ROUND(AVG(duration_days), 0)            AS duree_moyenne_jours
FROM SILVER.promotions_clean
GROUP BY region
ORDER BY nb_promotions DESC;


-- Comparaison ventes avec / sans promotion active

WITH transactions_avec_promo AS (
    SELECT
        t.transaction_id,
        t.transaction_date,
        t.amount,
        t.region,
        -- Flag : au moins une promo active ce jour-là dans cette région
        MAX(CASE
            WHEN t.transaction_date BETWEEN p.start_date AND p.end_date
             AND t.region = p.region
            THEN 1 ELSE 0
        END) AS avec_promo
    FROM SILVER.financial_transactions_clean t
    LEFT JOIN SILVER.promotions_clean p
           ON t.region = p.region
    WHERE t.transaction_type = 'Sale'
    GROUP BY t.transaction_id, t.transaction_date, t.amount, t.region
)
SELECT
    CASE WHEN avec_promo = 1 THEN 'Avec promotion' ELSE 'Sans promotion' END AS contexte,
    COUNT(*)                    AS nb_transactions,
    ROUND(SUM(amount), 2)       AS ca_total,
    ROUND(AVG(amount), 2)       AS panier_moyen,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_transactions
FROM transactions_avec_promo
GROUP BY avec_promo
ORDER BY avec_promo DESC;

-- Sensibilité par région – CA moyen avec/sans promo

WITH transactions_avec_promo AS (
    SELECT
        t.transaction_id,
        t.amount,
        t.region,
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
    region,
    ROUND(AVG(CASE WHEN avec_promo = 1 THEN amount END), 2)  AS panier_avec_promo,
    ROUND(AVG(CASE WHEN avec_promo = 0 THEN amount END), 2)  AS panier_sans_promo,
    -- Uplift = différence de panier moyen
    ROUND(
        AVG(CASE WHEN avec_promo = 1 THEN amount END)
      - AVG(CASE WHEN avec_promo = 0 THEN amount END)
    , 2) AS uplift_absolu,
    COUNT(*) AS total_transactions
FROM transactions_avec_promo
WHERE region IS NOT NULL
GROUP BY region
ORDER BY uplift_absolu DESC NULLS LAST;

-- Efficacité des types de promotion

SELECT
    p.promotion_type,
    p.product_category,
    p.discount_pct_display              AS remise_pct,
    p.duration_days,
    COUNT(t.transaction_id)             AS nb_ventes_pendant_promo,
    ROUND(SUM(t.amount), 2)             AS ca_pendant_promo,
    ROUND(AVG(t.amount), 2)             AS panier_moyen
FROM SILVER.promotions_clean p
LEFT JOIN SILVER.financial_transactions_clean t
       ON t.region = p.region
      AND t.transaction_date BETWEEN p.start_date AND p.end_date
      AND t.transaction_type = 'Sale'
GROUP BY p.promotion_type, p.product_category, p.discount_pct_display, p.duration_days
ORDER BY ca_pendant_promo DESC NULLS LAST;

-- Calendrier des promotions (densité mensuelle) identifier les périodes de sur/sous-promotions

SELECT
    YEAR(start_date)    AS annee,
    MONTH(start_date)   AS mois,
    COUNT(*)            AS nb_promotions_lancees,
    ROUND(AVG(discount_pct_display), 1) AS remise_moy_pct
FROM SILVER.promotions_clean
GROUP BY YEAR(start_date), MONTH(start_date)
ORDER BY annee, mois;