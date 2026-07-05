"""
============================================================
PROJET : Food & Beverage – Data-Driven Marketing
PHASE 2 : Visualisations Streamlit
FICHIER : promotion_analysis.py
AUTEUR  : Équipe Data Analyst
DATE    : 2025
============================================================
DESCRIPTION :
  Analyse de l'impact des promotions sur les ventes.
  Comparaison avec/sans promotion, sensibilité par région
  et efficacité des types de promotions.

LANCEMENT :
  streamlit run promotion_analysis.py
============================================================
"""

import streamlit as st
import snowflake.connector
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from snowflake.snowpark.context import get_active_session

st.set_page_config(
    page_title="Food & Beverage – Promotion Analysis",
    page_icon="🎯",
    layout="wide"
)


# SESSION SNOWFLAKE
@st.cache_resource
def get_snowflake_session():
    return get_active_session()

# REQUÊTES
@st.cache_data(ttl=600)
def run_query(query: str) -> pd.DataFrame:
    session = get_snowflake_session()
    df = session.sql(query).to_pandas()
    df.columns = [c.lower() for c in df.columns]
    return df

# EN-TÊTE
st.title("🎯 Analyse de l'Impact Promotionnel")
st.markdown("Évaluation de l'effet des promotions sur le chiffre d'affaires et le panier moyen.")
st.markdown("---")


# SECTION 1 : VUE D'ENSEMBLE DES PROMOTIONS
st.subheader("📋 Vue d'ensemble des promotions par catégorie")

overview_query = """
SELECT
    product_category,
    COUNT(*)                                AS nb_promotions,
    ROUND(AVG(discount_pct_display), 1)     AS remise_moy_pct,
    MIN(discount_pct_display)               AS remise_min,
    MAX(discount_pct_display)               AS remise_max,
    ROUND(AVG(duration_days), 0)            AS duree_moy_jours
FROM SILVER.promotions_clean
GROUP BY product_category
ORDER BY nb_promotions DESC
"""
overview_df = run_query(overview_query)

col1, col2 = st.columns(2)
with col1:
    fig_nb = px.bar(
        overview_df,
        x="product_category",
        y="nb_promotions",
        color="remise_moy_pct",
        color_continuous_scale="Oranges",
        title="Nombre de promotions par catégorie",
        labels={"product_category": "Catégorie", "nb_promotions": "Nb Promotions"}
    )
    fig_nb.update_layout(xaxis_tickangle=-30, height=380)
    st.plotly_chart(fig_nb, use_container_width=True)

with col2:
    fig_remise = px.scatter(
        overview_df,
        x="remise_moy_pct",
        y="duree_moy_jours",
        size="nb_promotions",
        color="product_category",
        title="Remise moyenne vs Durée (taille = nb promotions)",
        labels={"remise_moy_pct": "Remise Moy. (%)", "duree_moy_jours": "Durée Moy. (jours)"}
    )
    fig_remise.update_layout(height=380, showlegend=False)
    st.plotly_chart(fig_remise, use_container_width=True)


# SECTION 2 : COMPARAISON VENTES AVEC / SANS PROMOTION
st.subheader("⚖️ Impact promotion : Avec vs Sans")

# Requête de comparaison avec/sans promo (JOIN région + date)
compare_query = """
WITH transactions_avec_promo AS (
    SELECT
        t.transaction_id,
        t.amount,
        t.region,
        MAX(CASE
            WHEN t.transaction_date BETWEEN p.start_date AND p.end_date
             AND t.region = p.region THEN 1 ELSE 0
        END) AS avec_promo
    FROM SILVER.financial_transactions_clean t
    LEFT JOIN SILVER.promotions_clean p ON t.region = p.region
    WHERE t.transaction_type = 'Sale'
    GROUP BY t.transaction_id, t.amount, t.region
)
SELECT
    CASE WHEN avec_promo = 1 THEN 'Avec promotion' ELSE 'Sans promotion' END AS contexte,
    COUNT(*)                    AS nb_transactions,
    ROUND(SUM(amount), 2)       AS ca_total,
    ROUND(AVG(amount), 2)       AS panier_moyen
FROM transactions_avec_promo
GROUP BY avec_promo
ORDER BY avec_promo DESC
"""
compare_df = run_query(compare_query)

col_kpi1, col_kpi2, col_kpi3 = st.columns(3)

if len(compare_df) >= 2:
    avec_row = compare_df[compare_df["contexte"] == "Avec promotion"].iloc[0]
    sans_row = compare_df[compare_df["contexte"] == "Sans promotion"].iloc[0]
    uplift = ((avec_row["panier_moyen"] - sans_row["panier_moyen"]) / sans_row["panier_moyen"] * 100)

    col_kpi1.metric("Panier moyen AVEC promo",  f"€{avec_row['panier_moyen']:,.2f}")
    col_kpi2.metric("Panier moyen SANS promo",  f"€{sans_row['panier_moyen']:,.2f}")
    col_kpi3.metric("📈 Uplift panier moyen",   f"{uplift:+.1f}%",
                    delta_color="normal")

# Graphiques comparaison
col_bar, col_pie = st.columns(2)
with col_bar:
    fig_compare = px.bar(
        compare_df,
        x="contexte",
        y=["ca_total", "nb_transactions"],
        barmode="group",
        title="CA total et volume de transactions – Avec vs Sans promo",
        color_discrete_sequence=["#2196F3", "#FF9800"]
    )
    st.plotly_chart(fig_compare, use_container_width=True)

with col_pie:
    fig_pie = px.pie(
        compare_df,
        values="nb_transactions",
        names="contexte",
        color_discrete_sequence=["#4CAF50", "#9E9E9E"],
        title="Répartition des transactions"
    )
    st.plotly_chart(fig_pie, use_container_width=True)


# SECTION 3 : SENSIBILITÉ PAR RÉGION
st.subheader("🌍 Sensibilité aux promotions par région")

region_query = """
WITH tap AS (
    SELECT
        t.amount,
        t.region,
        MAX(CASE
            WHEN t.transaction_date BETWEEN p.start_date AND p.end_date
             AND t.region = p.region THEN 1 ELSE 0
        END) AS avec_promo
    FROM SILVER.financial_transactions_clean t
    LEFT JOIN SILVER.promotions_clean p ON t.region = p.region
    WHERE t.transaction_type = 'Sale'
    GROUP BY t.transaction_id, t.amount, t.region
)
SELECT
    region,
    ROUND(AVG(CASE WHEN avec_promo = 1 THEN amount END), 2) AS panier_avec_promo,
    ROUND(AVG(CASE WHEN avec_promo = 0 THEN amount END), 2) AS panier_sans_promo,
    ROUND(AVG(CASE WHEN avec_promo = 1 THEN amount END)
        - AVG(CASE WHEN avec_promo = 0 THEN amount END), 2) AS uplift
FROM tap
WHERE region IS NOT NULL
GROUP BY region
ORDER BY uplift DESC NULLS LAST
"""
region_df = run_query(region_query)

fig_region = go.Figure()
fig_region.add_trace(go.Bar(
    x=region_df["region"], y=region_df["panier_avec_promo"],
    name="Avec promotion", marker_color="#4CAF50"
))
fig_region.add_trace(go.Bar(
    x=region_df["region"], y=region_df["panier_sans_promo"],
    name="Sans promotion", marker_color="#9E9E9E"
))
fig_region.update_layout(
    barmode="group",
    title="Panier moyen avec vs sans promotion – par région",
    xaxis_tickangle=-20,
    height=400
)
st.plotly_chart(fig_region, use_container_width=True)


# SECTION 4 : FILTRE INTERACTIF – Types de promotions
st.subheader("🔍 Explorer les types de promotions")

# Chargement des types disponibles
types_query = "SELECT DISTINCT promotion_type FROM SILVER.promotions_clean ORDER BY 1"
types_df = run_query(types_query)
selected_types = st.multiselect(
    "Sélectionner un ou plusieurs types de promotion :",
    options=types_df["promotion_type"].tolist(),
    default=types_df["promotion_type"].tolist()[:5]
)

if selected_types:
    types_str = "', '".join(selected_types)
    detail_query = f"""
    SELECT
        promotion_type,
        product_category,
        region,
        discount_pct_display AS remise_pct,
        duration_days,
        start_date,
        end_date
    FROM SILVER.promotions_clean
    WHERE promotion_type IN ('{types_str}')
    ORDER BY start_date DESC
    """
    detail_df = run_query(detail_query)
    st.dataframe(
        detail_df.rename(columns={
            "promotion_type":    "Type",
            "product_category":  "Catégorie",
            "region":            "Région",
            "remise_pct":        "Remise (%)",
            "duration_days":     "Durée (j)",
            "start_date":        "Début",
            "end_date":          "Fin"
        }),
        use_container_width=True,
        hide_index=True
    )

st.markdown("---")
st.caption("🔄 AnyCompany Lab 2025 – Analyse promotionnelle")
