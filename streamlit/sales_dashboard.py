"""
============================================================
PROJET : Food & Beverage – Data-Driven Marketing
PHASE 2 : Visualisations Streamlit
FICHIER : sales_dashboard.py
AUTEUR  : Équipe Data Analyst
DATE    : 2025
============================================================
DESCRIPTION :
  Dashboard principal des ventes.
  Visualise l'évolution du CA, la performance par région
  et les tendances saisonnières.

LANCEMENT :
  streamlit run sales_dashboard.py
============================================================
"""

import streamlit as st
import snowflake.connector
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from datetime import datetime
from snowflake.snowpark.context import get_active_session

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

# EN-TÊTE DU DASHBOARD
col_logo, col_title = st.columns([1, 5])
with col_logo:
    st.markdown("## 🥤")
with col_title:
    st.title("AnyCompany Food & Beverage")
    st.markdown("### 📊 Sales Performance Dashboard")

st.markdown("---")

# KPI CARDS – Métriques clés en temps réel
st.subheader("📌 Indicateurs clés")

kpi_query = """
SELECT
    COUNT(*)                    AS nb_transactions,
    ROUND(SUM(amount), 0)       AS ca_total,
    ROUND(AVG(amount), 2)       AS panier_moyen,
    COUNT(DISTINCT region)      AS nb_regions
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
"""
kpi_df = run_query(kpi_query)

col1, col2, col3, col4 = st.columns(4)
col1.metric("💰 CA Total", f"${kpi_df['ca_total'].iloc[0]:,.0f}")
col2.metric("🛒 Transactions",    f"{kpi_df['nb_transactions'].iloc[0]:,}")
col3.metric("🧺 Panier Moyen",   f" €{kpi_df['panier_moyen'].iloc[0]:,.2f}")
col4.metric("🌍 Régions",        f"{kpi_df['nb_regions'].iloc[0]}")

st.markdown("---")


# SECTION 1 : ÉVOLUTION MENSUELLE DU CA
st.subheader("📈 Évolution mensuelle du Chiffre d'Affaires")

monthly_query = """
SELECT
    TO_CHAR(transaction_month_date, 'YYYY-MM')  AS mois_label,
    transaction_month_date                       AS mois,
    ROUND(SUM(amount), 2)                        AS ca_total,
    COUNT(*)                                     AS nb_transactions,
    ROUND(AVG(amount), 2)                        AS panier_moyen
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
GROUP BY transaction_month_date
ORDER BY transaction_month_date
"""
monthly_df = run_query(monthly_query)
monthly_df["mois"] = pd.to_datetime(monthly_df["mois"])

fig_monthly = go.Figure()
fig_monthly.add_trace(go.Bar(
    x=monthly_df["mois_label"],
    y=monthly_df["ca_total"],
    name="CA Total",
    marker_color="#2196F3"
))
fig_monthly.add_trace(go.Scatter(
    x=monthly_df["mois_label"],
    y=monthly_df["nb_transactions"],
    name="Nb Transactions",
    yaxis="y2",
    line=dict(color="#FF9800", width=2)
))
fig_monthly.update_layout(
    yaxis  = dict(title="CA Total (USD)"),
    yaxis2 = dict(title="Nb Transactions", overlaying="y", side="right"),
    legend = dict(orientation="h"),
    height = 400,
    hovermode="x unified"
)
st.plotly_chart(fig_monthly, use_container_width=True)

# SECTION 2 : PERFORMANCE PAR RÉGION
st.subheader("🌍 Performance par Région")

region_query = """
SELECT
    region,
    COUNT(*)                AS nb_transactions,
    ROUND(SUM(amount), 2)   AS ca_total,
    ROUND(AVG(amount), 2)   AS panier_moyen
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale' AND region IS NOT NULL
GROUP BY region
ORDER BY ca_total DESC
"""
region_df = run_query(region_query)

col_map, col_table = st.columns([3, 2])

with col_map:
    fig_region = px.bar(
        region_df,
        x="ca_total",
        y="region",
        orientation="h",
        color="ca_total",
        color_continuous_scale="Blues",
        labels={"ca_total": "CA Total (USD)", "region": "Région"},
        title="CA par Région"
    )
    fig_region.update_layout(height=350, coloraxis_showscale=False)
    st.plotly_chart(fig_region, use_container_width=True)

with col_table:
    st.markdown("**Détail par région**")
    st.dataframe(
        region_df.rename(columns={
            "region":          "Région",
            "nb_transactions": "Nb Ventes",
            "ca_total":        "CA Total ($)",
            "panier_moyen":    "Panier Moyen ($)"
        }),
        use_container_width=True,
        hide_index=True
    )
    
# SECTION 3 : SAISONNALITÉ
st.subheader("📅 Saisonnalité – CA moyen par mois de l'année")

seasonal_query = """
SELECT
    transaction_month  AS mois_num,
    DECODE(transaction_month,
        1,'Jan', 2,'Fév', 3,'Mar', 4,'Avr',
        5,'Mai', 6,'Jun', 7,'Jul', 8,'Aoû',
        9,'Sep', 10,'Oct', 11,'Nov', 12,'Déc'
    ) AS mois_nom,
    ROUND(AVG(amount), 2)   AS panier_moyen,
    ROUND(SUM(amount), 2)   AS ca_cumule,
    COUNT(*)                AS nb_transactions
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale'
GROUP BY transaction_month
ORDER BY transaction_month
"""
seasonal_df = run_query(seasonal_query)

fig_seasonal = px.bar(
    seasonal_df,
    x="mois_nom",
    y="ca_cumule",
    color="panier_moyen",
    color_continuous_scale="RdYlGn",
    labels={"mois_nom": "Mois", "ca_cumule": "CA Cumulé", "panier_moyen": "Panier Moyen"},
    title="CA cumulé par mois de l'année (toutes années confondues)"
)
fig_seasonal.update_layout(height=350)
st.plotly_chart(fig_seasonal, use_container_width=True)


# SECTION 4 : MÉTHODES DE PAIEMENT
st.subheader("💳 Répartition des méthodes de paiement")

payment_query = """
SELECT
    payment_method,
    COUNT(*)                AS nb_transactions,
    ROUND(SUM(amount), 2)   AS ca_total
FROM SILVER.financial_transactions_clean
WHERE transaction_type = 'Sale' AND payment_method IS NOT NULL
GROUP BY payment_method
ORDER BY nb_transactions DESC
"""
payment_df = run_query(payment_query)

col_pie, col_bar = st.columns(2)
with col_pie:
    fig_pie = px.pie(payment_df, values="nb_transactions", names="payment_method",
                     title="Part des transactions par méthode de paiement")
    st.plotly_chart(fig_pie, use_container_width=True)

with col_bar:
    fig_pay = px.bar(payment_df, x="payment_method", y="ca_total",
                     color="payment_method",
                     title="CA par méthode de paiement",
                     labels={"ca_total": "CA Total ($)", "payment_method": "Méthode"})
    st.plotly_chart(fig_pay, use_container_width=True)

st.markdown("---")
st.caption(f"🔄 Données mises à jour via Snowflake | AnyCompany Lab 2025 | {datetime.now().strftime('%Y-%m-%d %H:%M')}")
