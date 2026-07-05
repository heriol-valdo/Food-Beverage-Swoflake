"""
============================================================
PROJET : Food & Beverage – Data-Driven Marketing
PHASE 2 : Visualisations Streamlit
FICHIER : marketing_roi.py
AUTEUR  : Équipe Data Analyst
DATE    : 2025
============================================================
DESCRIPTION :
  Dashboard ROI Marketing.
  Analyse des campagnes marketing : efficacité par canal,
  catégorie produit, audience cible et ROI estimé.

LANCEMENT :
  streamlit run marketing_roi.py
============================================================
"""

import streamlit as st
import snowflake.connector
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from snowflake.snowpark.context import get_active_session

st.set_page_config(
    page_title="Food & Beverage – Marketing ROI",
    page_icon="💡",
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
st.title("💡 Marketing ROI Dashboard")
st.markdown("Pilotage de la performance marketing – ROI, conversions et efficacité par canal.")
st.markdown("---")


# FILTRES GLOBAUX
col_f1, col_f2, col_f3 = st.columns(3)

# Charger les valeurs disponibles pour les filtres
years_df = run_query("SELECT DISTINCT campaign_year FROM ANALYTICS.analytics_marketing_roi ORDER BY 1")
cats_df  = run_query("SELECT DISTINCT product_category FROM ANALYTICS.analytics_marketing_roi ORDER BY 1")
regs_df  = run_query("SELECT DISTINCT region FROM ANALYTICS.analytics_marketing_roi WHERE region IS NOT NULL ORDER BY 1")

with col_f1:
    selected_years = st.multiselect("📅 Années", years_df["campaign_year"].tolist(),
                                    default=years_df["campaign_year"].tolist())
with col_f2:
    selected_cats = st.multiselect("📦 Catégories", cats_df["product_category"].tolist(),
                                   default=cats_df["product_category"].tolist())
with col_f3:
    selected_regs = st.multiselect("🌍 Régions", regs_df["region"].tolist(),
                                   default=regs_df["region"].tolist())

# Construction des filtres SQL dynamiques
def sql_in(col, values):
    if not values:
        return "1=1"
    vals = "', '".join(str(v) for v in values)
    return f"{col} IN ('{vals}')"

filter_sql = f"""
    {sql_in('campaign_year', selected_years)}
AND {sql_in('product_category', selected_cats)}
AND {sql_in('region', selected_regs)}
"""


# SECTION 1 : KPI GLOBAUX
kpi_query = f"""
SELECT
    COUNT(DISTINCT campaign_id)         AS nb_campagnes,
    ROUND(SUM(budget_usd), 0)           AS budget_total,
    ROUND(AVG(conversion_rate_pct), 2)  AS taux_conv_moyen,
    SUM(estimated_conversions)          AS conversions_totales,
    ROUND(AVG(roi), 2)                  AS roi_moyen
FROM ANALYTICS.analytics_marketing_roi
WHERE {filter_sql}
"""
kpi_df = run_query(kpi_query)

if not kpi_df.empty:
    c1, c2, c3, c4, c5 = st.columns(5)
    c1.metric("📊 Campagnes",       f"{kpi_df['nb_campagnes'].iloc[0]:,}")
    c2.metric("💰 Budget Total",    f"€{kpi_df['budget_total'].iloc[0]:,.0f}")
    c3.metric("🎯 Taux Conversion", f"{kpi_df['taux_conv_moyen'].iloc[0]:.2f}%")
    c4.metric("✅ Conversions",     f"{kpi_df['conversions_totales'].iloc[0]:,}")
    c5.metric("📈 ROI Moyen",       f"x{kpi_df['roi_moyen'].iloc[0]:.2f}")

st.markdown("---")


# SECTION 2 : PERFORMANCE PAR CANAL
st.subheader("📡 Performance par type de canal")

canal_query = f"""
SELECT
    campaign_type,
    COUNT(DISTINCT campaign_id)             AS nb_campagnes,
    ROUND(AVG(budget_usd), 2)               AS budget_moyen,
    ROUND(AVG(conversion_rate_pct), 2)      AS taux_conv_moyen,
    ROUND(SUM(ca_pendant_campagne), 2)      AS ca_total,
    ROUND(AVG(roi), 2)                      AS roi_moyen
FROM ANALYTICS.analytics_marketing_roi
WHERE {filter_sql}
GROUP BY campaign_type
ORDER BY roi_moyen DESC NULLS LAST
"""
canal_df = run_query(canal_query)

col_a, col_b = st.columns(2)
with col_a:
    fig_canal = px.bar(
        canal_df, x="campaign_type", y="taux_conv_moyen",
        color="roi_moyen",
        color_continuous_scale="RdYlGn",
        title="Taux de conversion par canal (couleur = ROI)",
        labels={"campaign_type": "Canal", "taux_conv_moyen": "Taux Conversion (%)"}
    )
    fig_canal.update_layout(height=380)
    st.plotly_chart(fig_canal, use_container_width=True)

with col_b:
    fig_roi = px.scatter(
        canal_df,
        x="budget_moyen",
        y="roi_moyen",
        size="nb_campagnes",
        color="campaign_type",
        title="Budget moyen vs ROI par canal",
        labels={"budget_moyen": "Budget Moyen ($)", "roi_moyen": "ROI"}
    )
    fig_roi.update_layout(height=380)
    st.plotly_chart(fig_roi, use_container_width=True)


# SECTION 3 : TOP 10 CAMPAGNES PAR ROI
st.subheader("🏆 Top 10 campagnes par ROI")

top10_query = f"""
SELECT
    campaign_name,
    campaign_type,
    product_category,
    region,
    campaign_year,
    ROUND(budget_usd, 0)                AS budget,
    ROUND(conversion_rate_pct, 2)       AS taux_conv_pct,
    estimated_conversions,
    ROUND(ca_pendant_campagne, 0)       AS ca_genere,
    ROUND(roi, 2)                       AS roi
FROM ANALYTICS.analytics_marketing_roi
WHERE {filter_sql}
  AND roi > 0
ORDER BY roi DESC
LIMIT 10
"""
top10_df = run_query(top10_query)

# Mise en forme avec couleur
st.dataframe(
    top10_df.rename(columns={
        "campaign_name":       "Campagne",
        "campaign_type":       "Canal",
        "product_category":    "Catégorie",
        "region":              "Région",
        "campaign_year":       "Année",
        "budget":              "Budget ($)",
        "taux_conv_pct":       "Conv. (%)",
        "estimated_conversions": "Conversions",
        "ca_genere":           "CA Généré ($)",
        "roi":                 "ROI"
    }),
    use_container_width=True,
    hide_index=True
)


# SECTION 4 : ÉVOLUTION DU BUDGET MARKETING
st.subheader("📊 Évolution du budget marketing par an")

evolution_query = f"""
SELECT
    campaign_year,
    campaign_type,
    COUNT(DISTINCT campaign_id)     AS nb_campagnes,
    ROUND(SUM(budget_usd), 2)       AS budget_total,
    ROUND(AVG(roi), 2)              AS roi_moyen
FROM ANALYTICS.analytics_marketing_roi
WHERE {filter_sql}
GROUP BY campaign_year, campaign_type
ORDER BY campaign_year, budget_total DESC
"""
evo_df = run_query(evolution_query)

fig_evo = px.bar(
    evo_df,
    x="campaign_year",
    y="budget_total",
    color="campaign_type",
    title="Budget marketing investi par année et par canal",
    labels={"campaign_year": "Année", "budget_total": "Budget Total ($)", "campaign_type": "Canal"},
    barmode="stack"
)
fig_evo.update_layout(height=380)
st.plotly_chart(fig_evo, use_container_width=True)


st.markdown("---")
st.caption("🔄 Food & Beverage Lab 2025 – Dashboard ROI Marketing | Données Snowflake en temps réel")
