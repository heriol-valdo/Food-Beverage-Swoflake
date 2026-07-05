
USE DATABASE FOOD_BEVERAGE;
USE SCHEMA SILVER;
USE WAREHOUSE FOOD_BEVERAGE_WH;

-- Évolution mensuelle du chiffre d'affaires : détecter les tendances, saisonnalités et ruptures

SELECT
    transaction_month_date                          AS mois,
    TO_CHAR(transaction_month_date, 'YYYY-MM')      AS mois_label,
    COUNT(*)                                        AS nb_transactions,
    ROUND(SUM(amount), 2)                           AS ca_total,
    ROUND(AVG(amount), 2)                           AS panier_moyen,
    ROUND(SUM(amount) / NULLIF(LAG(SUM(amount))
        OVER (ORDER BY transaction_month_date) , 0) - 1, 4) AS evolution_vs_mois_precedent
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
GROUP BY transaction_month_date
ORDER BY transaction_month_date;

-- Évolution annuelle du CA et growth rate

SELECT
    transaction_year                AS annee,
    COUNT(*)                        AS nb_ventes,
    ROUND(SUM(amount), 2)           AS ca_annuel,
    ROUND(AVG(amount), 2)           AS panier_moyen,
    -- Croissance vs année précédente (%)
    ROUND(
        (SUM(amount) - LAG(SUM(amount)) OVER (ORDER BY transaction_year))
        / NULLIF(LAG(SUM(amount)) OVER (ORDER BY transaction_year), 0) * 100
    , 2) AS growth_pct
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
GROUP BY transaction_year
ORDER BY transaction_year;

-- Performance par région

SELECT
    region,
    COUNT(*)                        AS nb_transactions,
    ROUND(SUM(amount), 2)           AS ca_total,
    ROUND(AVG(amount), 2)           AS panier_moyen,
    -- Part de marché de chaque région
    ROUND(SUM(amount) / SUM(SUM(amount)) OVER () * 100, 2) AS part_ca_pct
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
  AND region IS NOT NULL
GROUP BY region
ORDER BY ca_total DESC;

-- Répartition par type de transaction: identifier le poids des remboursements vs ventes

SELECT
    transaction_type,
    COUNT(*)                        AS nb_transactions,
    ROUND(SUM(amount), 2)           AS montant_total,
    ROUND(AVG(amount), 2)           AS montant_moyen
FROM SILVER.financial_transactions_clean
GROUP BY transaction_type
ORDER BY montant_total DESC;

-- Top 10 des entités par CA (clients/partenaires)

SELECT
    entity,
    region,
    COUNT(*)                    AS nb_achats,
    ROUND(SUM(amount), 2)       AS ca_total,
    ROUND(AVG(amount), 2)       AS panier_moyen
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
  AND entity IS NOT NULL
GROUP BY entity, region
ORDER BY ca_total DESC
LIMIT 10;


-- Saisonnalité – CA moyen par mois de l'année: détecter les pics saisonniers

SELECT
    transaction_month                                   AS numero_mois,
    DECODE(transaction_month,
        1,'Janvier', 2,'Février', 3,'Mars', 4,'Avril',
        5,'Mai', 6,'Juin', 7,'Juillet', 8,'Août',
        9,'Septembre', 10,'Octobre', 11,'Novembre', 12,'Décembre'
    )                                                   AS mois_nom,
    ROUND(AVG(amount), 2)                               AS panier_moyen,
    ROUND(SUM(amount), 2)                               AS ca_cumule,
    COUNT(*)                                            AS nb_transactions
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
GROUP BY transaction_month
ORDER BY transaction_month;

-- Méthodes de paiement les plus utilisées

SELECT
    payment_method,
    COUNT(*)                    AS nb_transactions,
    ROUND(SUM(amount), 2)       AS ca_total,
    ROUND(AVG(amount), 2)       AS panier_moyen,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_utilisation
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
  AND payment_method IS NOT NULL
GROUP BY payment_method
ORDER BY nb_transactions DESC;
