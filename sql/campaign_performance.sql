
USE DATABASE FOOD_BEVERAGE;
USE SCHEMA SILVER;
USE WAREHOUSE FOOD_BEVERAGE_WH;

-- Performance globale des campagnes marketing

SELECT
    campaign_id,
    campaign_name,
    campaign_type,
    product_category,
    target_audience,
    region,
    campaign_year,
    duration_days,
    ROUND(budget, 2)                    AS budget_usd,
    reach,
    ROUND(conversion_rate * 100, 2)     AS taux_conversion_pct,
    estimated_conversions,
    ROUND(cost_per_conversion, 2)       AS cout_par_conversion,
    -- Classement de l'efficacité par taux de conversion
    RANK() OVER (ORDER BY conversion_rate DESC) AS rang_conversion,
    -- Classement par coût par conversion (plus bas = plus efficient)
    RANK() OVER (ORDER BY cost_per_conversion ASC NULLS LAST) AS rang_cout
FROM SILVER.marketing_campaigns_clean
ORDER BY conversion_rate DESC;


-- ANALYSE 2 : Meilleur canal par ROI (reach per dollar)
SELECT
    campaign_type,
    COUNT(*)                            AS nb_campagnes,
    ROUND(AVG(budget), 2)               AS budget_moyen,
    ROUND(AVG(reach), 0)                AS reach_moyen,
    ROUND(AVG(conversion_rate) * 100, 2) AS taux_conversion_moyen_pct,
    ROUND(AVG(cost_per_conversion), 2)  AS cout_moyen_par_conversion,
    ROUND(AVG(reach_per_dollar), 4)     AS reach_par_dollar
FROM SILVER.marketing_campaigns_clean
GROUP BY campaign_type
ORDER BY reach_par_dollar DESC NULLS LAST;

-- Performance par catégorie de produit

SELECT
    product_category,
    COUNT(*)                                AS nb_campagnes,
    ROUND(SUM(budget), 2)                   AS budget_total_investi,
    ROUND(AVG(conversion_rate) * 100, 2)    AS taux_conv_moyen_pct,
    SUM(estimated_conversions)              AS conversions_totales,
    ROUND(AVG(cost_per_conversion), 2)      AS cout_moyen_par_conversion
FROM SILVER.marketing_campaigns_clean
GROUP BY product_category
ORDER BY conversions_totales DESC NULLS LAST;

-- Performance par audience cible

SELECT
    target_audience,
    COUNT(*)                                AS nb_campagnes,
    ROUND(AVG(conversion_rate) * 100, 2)    AS taux_conv_moyen_pct,
    ROUND(AVG(cost_per_conversion), 2)      AS cout_moyen_par_conversion,
    ROUND(SUM(budget), 2)                   AS budget_total
FROM SILVER.marketing_campaigns_clean
GROUP BY target_audience
ORDER BY taux_conv_moyen_pct DESC NULLS LAST;


-- Lien campagnes ↔ ventes (même région, même période)

WITH campagnes_ventes AS (
    SELECT
        c.campaign_id,
        c.campaign_name,
        c.campaign_type,
        c.product_category,
        c.region,
        c.budget,
        c.conversion_rate,
        -- CA généré pendant la campagne dans la même région
        SUM(t.amount)       AS ca_pendant_campagne,
        COUNT(t.transaction_id) AS nb_ventes_pendant
    FROM SILVER.marketing_campaigns_clean c
    LEFT JOIN SILVER.financial_transactions_clean t
           ON t.region       = c.region
          AND t.transaction_date BETWEEN c.start_date AND c.end_date
          AND t.transaction_type = 'Sale'
    GROUP BY c.campaign_id, c.campaign_name, c.campaign_type,
             c.product_category, c.region, c.budget, c.conversion_rate
)
SELECT
    campaign_id,
    campaign_name,
    campaign_type,
    product_category,
    region,
    ROUND(budget, 2)                    AS budget,
    ROUND(conversion_rate * 100, 2)     AS taux_conv_pct,
    ROUND(ca_pendant_campagne, 2)       AS ca_total_region_pendant_campagne,
    nb_ventes_pendant,
    -- ROI simplifié : CA / Budget
    CASE
        WHEN budget > 0
        THEN ROUND(ca_pendant_campagne / budget, 2)
        ELSE NULL
    END AS roi_estime
FROM campagnes_ventes
ORDER BY roi_estime DESC NULLS LAST;

-- Corrélation avis produits et performance marketing

SELECT
    c.product_category,
    ROUND(AVG(r.rating), 2)                     AS note_moyenne,
    COUNT(DISTINCT r.review_id)                 AS nb_avis,
    COUNT(DISTINCT c.campaign_id)               AS nb_campagnes,
    ROUND(AVG(c.conversion_rate) * 100, 2)      AS taux_conv_moyen_pct,
    ROUND(AVG(c.cost_per_conversion), 2)        AS cout_moyen_par_conversion
FROM SILVER.marketing_campaigns_clean c
LEFT JOIN SILVER.product_reviews_clean r
       ON LOWER(c.product_category) = LOWER(r.product_category)
GROUP BY c.product_category
ORDER BY note_moyenne DESC NULLS LAST;

-- Évolution de l'investissement marketing par an

SELECT
    campaign_year,
    campaign_type,
    COUNT(*)                    AS nb_campagnes,
    ROUND(SUM(budget), 2)       AS budget_total,
    ROUND(AVG(budget), 2)       AS budget_moyen,
    ROUND(AVG(conversion_rate) * 100, 2) AS taux_conv_moyen_pct
FROM SILVER.marketing_campaigns_clean
GROUP BY campaign_year, campaign_type
ORDER BY campaign_year, budget_total DESC;

-- Segments démographiques et réponse aux campagnes
-- Démographie clients et campagnes par région

SELECT
    c.target_audience,
    c.region,
    COUNT(DISTINCT c.campaign_id)               AS nb_campagnes,
    ROUND(AVG(c.conversion_rate) * 100, 2)      AS taux_conv_pct,
    COUNT(DISTINCT d.customer_id)               AS nb_clients_region
FROM SILVER.marketing_campaigns_clean c
LEFT JOIN SILVER.customer_demographics_clean d ON d.region = c.region
GROUP BY c.target_audience, c.region
ORDER BY taux_conv_pct DESC NULLS LAST;

show tables;

-- breack Analytics 

USE DATABASE FOOD_BEVERAGE;
USE WAREHOUSE FOOD_BEVERAGE_WH;

-- Création du schéma ANALYTICS (Gold Layer)
CREATE SCHEMA IF NOT EXISTS ANALYTICS
    COMMENT = 'Couche Gold – tables enrichies prêtes pour BI et ML';

USE SCHEMA ANALYTICS;

--  Table des ventes enrichies avec contexte promotionnel et marketing

CREATE OR REPLACE TABLE ANALYTICS.fact_sales_enriched AS
WITH sales AS (
    SELECT * FROM SILVER.financial_transactions_clean
    WHERE transaction_type = 'Sale'
),
-- Récupérer la promotion active au moment de la vente 

promo_context AS (
    SELECT DISTINCT
        t.transaction_id,
        p.promotion_id,
        p.product_category  AS promo_product_category,
        p.promotion_type,
        p.discount_pct_display
    FROM SILVER.financial_transactions_clean t
    JOIN SILVER.promotions_clean p
      ON t.region = p.region
     AND t.transaction_date BETWEEN p.start_date AND p.end_date
    WHERE t.transaction_type = 'Sale'
    QUALIFY ROW_NUMBER() OVER (PARTITION BY t.transaction_id ORDER BY p.discount_pct_display DESC) = 1
),
-- Récupérer la campagne marketing active au moment de la vente
campaign_context AS (
    SELECT DISTINCT
        t.transaction_id,
        c.campaign_id,
        c.campaign_name,
        c.campaign_type,
        c.product_category  AS campaign_product_category,
        c.conversion_rate,
        c.budget
    FROM SILVER.financial_transactions_clean t
    JOIN SILVER.marketing_campaigns_clean c
      ON t.region = c.region
     AND t.transaction_date BETWEEN c.start_date AND c.end_date
    WHERE t.transaction_type = 'Sale'
    QUALIFY ROW_NUMBER() OVER (PARTITION BY t.transaction_id ORDER BY c.conversion_rate DESC) = 1
)
SELECT
    -- Clés
    s.transaction_id,
    s.transaction_date,
    s.transaction_year,
    s.transaction_month,
    s.transaction_month_date,
    s.region,
    s.entity,
    s.payment_method,
    s.account_code,
    -- Métriques de vente
    s.amount,
    -- Contexte promotionnel
    CASE WHEN pc.promotion_id IS NOT NULL THEN TRUE ELSE FALSE END AS has_promotion,
    pc.promotion_id,
    pc.promotion_type,
    pc.discount_pct_display     AS promo_discount_pct,
    -- Contexte marketing
    CASE WHEN cc.campaign_id IS NOT NULL THEN TRUE ELSE FALSE END AS has_campaign,
    cc.campaign_id,
    cc.campaign_name,
    cc.campaign_type,
    cc.conversion_rate          AS campaign_conversion_rate,
    cc.budget                   AS campaign_budget,
    -- Métadonnées temporelles
    DAYOFWEEK(s.transaction_date)   AS day_of_week,
    QUARTER(s.transaction_date)     AS quarter
FROM sales s
LEFT JOIN promo_context  pc ON s.transaction_id = pc.transaction_id
LEFT JOIN campaign_context cc ON s.transaction_id = cc.transaction_id;

-- Dimension clients enrichie avec indicateurs RFM (Récence, Fréquence, Montant)

CREATE OR REPLACE TABLE ANALYTICS.dim_customer_enriched AS
WITH customer_transactions AS (
    SELECT
        t.entity                                AS customer_entity,
        t.region,
        COUNT(*)                                AS nb_achats,
        ROUND(SUM(t.amount), 2)                 AS ca_total,
        ROUND(AVG(t.amount), 2)                 AS panier_moyen,
        MIN(t.transaction_date)                 AS premier_achat,
        MAX(t.transaction_date)                 AS dernier_achat,
        DATEDIFF('day', MAX(t.transaction_date), CURRENT_DATE()) AS jours_depuis_dernier_achat
    FROM SILVER.financial_transactions_clean t
    WHERE t.transaction_type = 'Sale'
    GROUP BY t.entity, t.region
),
customer_service AS (
    SELECT
        customer_id,
        COUNT(*)                    AS nb_interactions,
        ROUND(AVG(customer_satisfaction), 2) AS satisfaction_moyenne,
        SUM(CASE WHEN resolution_status = 'Resolved' THEN 1 ELSE 0 END) AS nb_resolved
    FROM SILVER.customer_service_clean
    GROUP BY customer_id
)
SELECT
    d.customer_id,
    d.name,
    d.date_of_birth,
    d.age,
    -- Tranche d'âge
    CASE
        WHEN d.age < 25                 THEN '18-24'
        WHEN d.age BETWEEN 25 AND 34    THEN '25-34'
        WHEN d.age BETWEEN 35 AND 44    THEN '35-44'
        WHEN d.age BETWEEN 45 AND 54    THEN '45-54'
        WHEN d.age BETWEEN 55 AND 64    THEN '55-64'
        ELSE '65+'
    END AS age_group,
    d.gender,
    d.region,
    d.country,
    d.city,
    d.marital_status,
    d.annual_income,
    -- Segment revenu
    CASE
        WHEN d.annual_income < 30000    THEN 'Low'
        WHEN d.annual_income < 80000    THEN 'Medium'
        WHEN d.annual_income < 150000   THEN 'High'
        ELSE 'Very High'
    END AS income_segment,
    -- Données service client
    cs.nb_interactions,
    cs.satisfaction_moyenne,
    cs.nb_resolved
FROM SILVER.customer_demographics_clean d
LEFT JOIN customer_service cs ON d.customer_id = cs.customer_id;

-- Tableau de bord ROI marketing par campagne et région


CREATE OR REPLACE TABLE ANALYTICS.analytics_marketing_roi AS
SELECT
    c.campaign_id,
    c.campaign_name,
    c.campaign_type,
    c.product_category,
    c.target_audience,
    c.region,
    c.campaign_year,
    c.start_date,
    c.end_date,
    c.duration_days,
    ROUND(c.budget, 2)                          AS budget_usd,
    c.reach,
    ROUND(c.conversion_rate * 100, 2)           AS conversion_rate_pct,
    c.estimated_conversions,
    ROUND(c.cost_per_conversion, 2)             AS cost_per_conversion,
    -- Ventes réalisées pendant la campagne (même région)
    COALESCE(s.ca_pendant_campagne, 0)          AS ca_pendant_campagne,
    COALESCE(s.nb_ventes, 0)                    AS nb_ventes_pendant_campagne,
    -- ROI = CA / Budget
    CASE
        WHEN c.budget > 0 AND s.ca_pendant_campagne > 0
        THEN ROUND(s.ca_pendant_campagne / c.budget, 2)
        ELSE 0
    END AS roi,
    -- Avis produits de la catégorie
    COALESCE(r.note_moyenne_categorie, 0)       AS note_produits_categorie,
    COALESCE(r.nb_avis_categorie, 0)            AS nb_avis_categorie
FROM SILVER.marketing_campaigns_clean c
LEFT JOIN (
    -- Agrégation des ventes pendant la campagne par région
    SELECT
        camp.campaign_id,
        ROUND(SUM(t.amount), 2)  AS ca_pendant_campagne,
        COUNT(t.transaction_id)  AS nb_ventes
    FROM SILVER.marketing_campaigns_clean camp
    JOIN SILVER.financial_transactions_clean t
      ON t.region = camp.region
     AND t.transaction_date BETWEEN camp.start_date AND camp.end_date
     AND t.transaction_type = 'Sale'
    GROUP BY camp.campaign_id
) s ON c.campaign_id = s.campaign_id
LEFT JOIN (
    -- Note moyenne des avis par catégorie
    SELECT
        product_category,
        ROUND(AVG(rating), 2)   AS note_moyenne_categorie,
        COUNT(*)                AS nb_avis_categorie
    FROM SILVER.product_reviews_clean
    GROUP BY product_category
) r ON LOWER(c.product_category) = LOWER(r.product_category);

--  Analyse du risque de rupture de stock par région/produit

CREATE OR REPLACE TABLE ANALYTICS.analytics_inventory_risk AS
SELECT
    i.product_id,
    i.product_category,
    i.region,
    i.country,
    i.warehouse,
    i.current_stock,
    i.reorder_point,
    i.lead_time_days,
    i.last_restock_date,
    i.reorder_needed,
    -- Stock restant en jours (estimation)
    DATEDIFF('day', i.last_restock_date, CURRENT_DATE()) AS jours_depuis_restock,
    -- Fournisseurs disponibles pour cette catégorie
    COUNT(DISTINCT s.supplier_id)       AS nb_fournisseurs_disponibles,
    ROUND(AVG(s.reliability_score), 2)  AS fiabilite_moy_fournisseurs,
    -- Statut de risque
    CASE
        WHEN i.reorder_needed = TRUE AND COUNT(DISTINCT s.supplier_id) = 0 THEN 'CRITIQUE'
        WHEN i.reorder_needed = TRUE THEN 'URGENT'
        WHEN i.current_stock < i.reorder_point * 1.5 THEN 'ATTENTION'
        ELSE 'OK'
    END AS statut_stock
FROM SILVER.inventory_clean i
LEFT JOIN SILVER.supplier_clean s ON LOWER(i.product_category) = LOWER(s.product_category)
GROUP BY
    i.product_id, i.product_category, i.region, i.country,
    i.warehouse, i.current_stock, i.reorder_point, i.lead_time_days,
    i.last_restock_date, i.reorder_needed;


-- -- VUES ANALYTIQUES (pour faciliter l'accès Streamlit / BI)

-- Vue : KPIs marketing globaux
CREATE OR REPLACE VIEW ANALYTICS.v_kpi_marketing AS
SELECT
    campaign_year                                   AS annee,
    COUNT(DISTINCT campaign_id)                     AS nb_campagnes,
    ROUND(SUM(budget_usd), 2)                       AS budget_total,
    ROUND(AVG(conversion_rate_pct), 2)              AS taux_conv_moyen,
    SUM(estimated_conversions)                      AS conversions_totales,
    ROUND(SUM(ca_pendant_campagne), 2)              AS ca_total_campagnes,
    ROUND(AVG(roi), 2)                              AS roi_moyen
FROM ANALYTICS.analytics_marketing_roi
GROUP BY campaign_year
ORDER BY campaign_year;

-- Vue : Répartition des clients par segment

CREATE OR REPLACE VIEW ANALYTICS.v_client_segments AS
SELECT
    age_group,
    income_segment,
    region,
    gender,
    COUNT(*)                            AS nb_clients,
    ROUND(AVG(satisfaction_moyenne), 2) AS satisfaction_moy
FROM ANALYTICS.dim_customer_enriched
GROUP BY age_group, income_segment, region, gender
ORDER BY nb_clients DESC;

-- Vue : alertes stock

CREATE OR REPLACE VIEW ANALYTICS.v_stock_alerts AS
SELECT *
FROM ANALYTICS.analytics_inventory_risk
WHERE statut_stock IN ('CRITIQUE', 'URGENT')
ORDER BY statut_stock, current_stock;

