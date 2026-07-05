# 📊 Business Insights — Food & Beverage

> **Synthèse stratégique fondée sur les données réelles** : constats chiffrés issus des dashboards Streamlit, interprétations métier et plan d'action concret pour reconquérir 10 points de part de marché.

---

## Table des matières

1. [Le défi à relever](#1-le-défi-à-relever)
2. [Le diagnostic sans complaisance](#2-le-diagnostic-sans-complaisance)
3. [Constat n°1 — Le ROI marketing est en alerte critique](#3-constat-n1--le-roi-marketing-est-en-alerte-critique)
4. [Constat n°2 — Les promotions globales détruisent de la valeur (mais pas partout)](#4-constat-n2--les-promotions-globales-détruisent-de-la-valeur-mais-pas-partout)
5. [Constat n°3 — Les petits budgets battent les gros](#5-constat-n3--les-petits-budgets-battent-les-gros)
6. [Constat n°4 — La saisonnalité est inversée](#6-constat-n4--la-saisonnalité-est-inversée)
7. [Constat n°5 — Le portefeuille promotionnel est trop concentré](#7-constat-n5--le-portefeuille-promotionnel-est-trop-concentré)
8. [Constat n°6 — La répartition régionale est saine, à exploiter](#8-constat-n6--la-répartition-régionale-est-saine-à-exploiter)
9. [Plan d'action — 4 leviers pour reconquérir 10 points](#9-plan-daction--4-leviers-pour-reconquérir-10-points)
10. [Roadmap d'exécution sur 6 mois](#10-roadmap-dexécution-sur-6-mois)
11. [Indicateurs de succès](#11-indicateurs-de-succès)
12. [Conclusion](#12-conclusion)

---

## 1. Le défi à relever

| Indicateur | Situation |
|---|---|
| Part de marché actuelle | **22 %** (perdue 6 points en 8 mois) |
| Objectif T4 2025 | **32 %** |
| Budget marketing | **−30 %** par rapport à l'année précédente |
| Concurrence | Marques digitales agressives, prix 5 à 15 % inférieurs |

**La question stratégique :** comment reconquérir 10 points de part de marché en dépensant 30 % de moins ?

La réponse ne peut venir que d'une **meilleure allocation** de chaque euro. Et la bonne nouvelle révélée par les données, c'est que les leviers existent — ils sont simplement mal activés aujourd'hui.

---

## 2. Le diagnostic 

![Le diagnostic chiffré](streamlit/assets/01_diagnostic_chiffre.svg)

L'analyse des dashboards livre **trois signaux forts** qu'il faut regarder en face avant de bâtir un plan :

- Le **ROI marketing moyen est de x 0,01** sur 1,23 milliard € investis. Autrement dit, 1 € dépensé en marketing génère aujourd'hui **1 centime** de chiffre d'affaires.
- L'**uplift promotionnel moyen est de −0,2 %**. En moyenne, faire une promotion ne change rien — voire dégrade légèrement le panier moyen.
- Mais **les meilleures campagnes existent** : Mcbride PLC affiche un ROI de **x 1,73**, sur un budget modeste de 5 720 €. Le modèle gagnant est dans nos données — il suffit de le reproduire.

Le constat est sévère mais structurant. Il signifie qu'**aucun plan ne peut commencer par "investir plus"** : il faut commencer par couper l'inefficacité, identifier ce qui marche, et n'investir qu'ensuite.

---

## 3. Constat n°1 — Le ROI marketing est en alerte critique

### Ce que montrent les données

![KPIs marketing globaux](streamlit/assets/kpi_globaux.png)

Les chiffres consolidés sont sans appel :

- **4 861 campagnes** lancées
- **1,23 milliard €** de budget total cumulé
- **5,52 %** de taux de conversion moyen — chiffre apparemment correct
- **135 102 399** conversions au total
- **ROI moyen : x 0,01**

### L'analyse par canal confirme l'inefficience généralisée

![Performance par canal](streamlit/assets/performance_par_canal.png)

Aucun canal ne tire son épingle du jeu : **Print, TV, Radio, Email, Content Marketing, Social Media, Influencer** affichent tous des ROI proches de zéro et des taux de conversion homogènes (~5 %). Le scatter "Budget moyen vs ROI" montre tous les canaux alignés sur la ligne ROI = 0, dans une fourchette budgétaire étroite (240-265 k€).

### Interprétation métier

Cela ne veut pas dire que **tous** les canaux sont mauvais — cela veut dire qu'**à l'échelle moyenne, aucun n'est correctement opéré**. Les écarts de performance internes à chaque canal sont énormes (voir constat n°3) mais ils sont noyés dans la moyenne par un grand nombre de campagnes peu performantes.

### Évolution du budget par canal — un autre signal d'alerte

![Évolution annuelle du budget par canal](streamlit/assets/evolution_annuelle_du_budget_par_canal.png)

Le budget est **réparti à parts quasi égales entre 7 canaux** (Social Media, Radio, Influencer, Email, TV, Print, Content Marketing), de 2010 à 2017. Cette répartition est **stable dans le temps** — ce qui signifie qu'**aucun apprentissage** n'a été tiré année après année : on continue d'investir dans des canaux qui ne sortent pas du lot.

### Conséquence

Une part majoritaire des dépenses marketing actuelles ne crée pas de valeur. **Couper drastiquement avant de réinvestir** est la première priorité — c'est mécaniquement la voie la plus rapide pour libérer du budget sans aucun risque.

---

## 4. Constat n°2 — Les promotions globales détruisent de la valeur (mais pas partout)

### Le constat brut, à l'échelle globale

![Comparaison KPIs Avec vs Sans promotion](streamlit/assets/comparaison_kpIs_avec_vs_sans_promotion.png)

- **Panier moyen avec promotion : 5 000,75 €**
- **Panier moyen sans promotion : 5 009,16 €**
- **Uplift : −0,2 %** ❌
- Seulement **3,75 % des transactions** sont sous promotion (96,2 % sans)

À première vue, la conclusion est sévère : faire une promotion ne génère **strictement aucun gain mesurable** sur le panier moyen, et représente pourtant un coût évident en marge cédée.

### La vérité cachée par la moyenne

![Sensibilité régionale aux promotions](streamlit/assets/02_uplift_regional.svg)

Mais la moyenne globale masque **des disparités régionales spectaculaires** :

| Région | Panier avec promo | Panier sans promo | Uplift |
|---|---|---|---|
| 🟢 **Oceania** | ~7 300 € | ~5 000 € | **+46 %** |
| 🟢 **North America** | ~6 500 € | ~5 200 € | **+25 %** |
| 🟡 **Asia** | ~5 200 € | ~4 900 € | +6 % |
| 🟡 **MENA** | ~4 900 € | ~4 700 € | +5 % |
| 🔴 **Europe** | ~4 500 € | ~4 800 € | **−6 %** |
| 🔴 **South America** | ~4 500 € | ~5 300 € | **−15 %** |
| 🔴 **Africa** | ~2 700 € | ~5 100 € | **−47 %** |

![Sensibilité par région](streamlit/assets/sensibilite_par_region.png)

### Interprétation métier

Ce tableau change tout. Il montre que :

- **Oceania et North America fonctionnent comme des marchés "promo-driven"** — la remise déclenche un volume d'achat très supérieur, et le client achète plus en valeur quand il achète sous promo.
- **Africa, South America et Europe fonctionnent à l'inverse** — la promotion attire des acheteurs de plus petits paniers, ou cannibalise des ventes qui auraient eu lieu plein tarif.
- **Le scénario africain (−47 %) est particulièrement coûteux** : non seulement on cède de la marge, mais on dégrade aussi le panier moyen.

### Conséquence

Faire des promotions au niveau global est une **erreur de stratégie**. La promotion doit être **un levier régional** — activé là où le marché y répond, désactivé ailleurs. Cette simple rectification supprime des pertes et concentre la dépense sur les régions à fort retour.

---

## 5. Constat n°3 — Les petits budgets battent les gros

### Le top 10 des meilleures campagnes

![Top 10 campagnes par ROI](streamlit/assets/top_10_campagnes.png)

L'analyse du top 10 par ROI révèle un **paradoxe contre-intuitif** :

| Campagne | Canal | Région | Année | Budget | ROI |
|---|---|---|---|---|---|
| Mcbride PLC | Radio | Europe | 2014 | **5 720 €** | **1,73** |
| Hunter-Holland | Influencer | Oceania | 2016 | 5 884 € | 1,46 |
| Gutierrez-Dudley | TV | North America | 2014 | 5 512 € | 1,29 |
| Mcpherson-Smith | Influencer | Europe | 2011 | 6 907 € | 1,12 |
| Galvan PLC | Content Marketing | Asia | 2010 | 17 056 € | 1,01 |

Les **5 meilleures campagnes ont des budgets entre 5 500 et 7 000 €** — soit **40× moins** que le budget moyen actuel (~250 k€). Dès qu'on monte en budget, le ROI s'effondre.

### Le paradoxe expliqué

![Le paradoxe des budgets](streamlit/assets/04_paradoxe_budgets.svg)

L'explication métier est probable : **les gros budgets achètent du reach indifférencié**, alors que les petits budgets sont **forcément ciblés** (un canal, une région, une catégorie, une audience précise). Le ciblage bat la puissance.

Autre signal préoccupant : sur le top 10, **5 campagnes ont déjà un ROI < 1**. Si le top 10 contient déjà des campagnes à perte, on imagine la queue de distribution.

### Conséquence

Le modèle actuel "**few big campaigns**" doit céder la place au modèle "**many small targeted campaigns**". Concrètement : **fragmenter** chaque budget de 250 k€ en **40 campagnes pilotes de 5-10 k€**, A/B testées et géolocalisées. C'est exactement la mécanique qui produit les ROI > 1 dans nos données.

---

## 6. Constat n°4 — La saisonnalité est inversée

### Ce que montre le calendrier

![Saisonnalité réelle](streamlit/assets/saisonnalite.png)

L'analyse mensuelle révèle un **schéma saisonnier surprenant** :

- **Pics : Janvier (~470 k€) et Mai (~470 k€)**
- **Creux : Octobre (~320 k€) — minimum absolu**
- **Septembre (~350 k€)** également en sous-régime

![Calendrier de pression marketing](streamlit/assets/03_saisonnalite_reelle.svg)

### Interprétation métier

Le réflexe naturel serait de concentrer la pression marketing en T4 (octobre-décembre), comme dans la grande distribution traditionnelle. **Les données montrent l'inverse** :

- **Octobre est le creux absolu** — investir massivement à ce moment, c'est dépenser pour pas grand-chose
- **Le pic de janvier** suggère un comportement "post-fêtes / nouvelle année" (résolutions, retour des bons d'achat)
- **Le pic de mai** est plus surprenant et mérite une analyse complémentaire (fête des mères ? saisonnalité produit ?)

### Évolution mensuelle du CA

![Évolution mensuelle du CA](streamlit/assets/evolution_mensuelle_du_CA.png)

L'évolution mensuelle sur 14 ans (2010-2024) confirme la **forte volatilité** mois après mois, sans tendance baissière franche, mais avec des amplitudes mensuelles de 1 à 5 (de ~10 k€ à ~60 k€).

### Conséquence

Le calendrier marketing doit être **inversé par rapport à l'intuition** :

- **Pression maximale en novembre-décembre-janvier** pour préparer et accompagner le pic de janvier
- **Réduction nette de la dépense en septembre-octobre** (rendement insuffisant)
- **Préparation d'une 2ème vague en avril-mai** (souvent oubliée des plannings annuels)

---

## 7. Constat n°5 — Le portefeuille promotionnel est trop concentré

### La photographie actuelle

![Vue d'ensemble par catégorie](streamlit/assets/vue_ensemble_par_categorie.png)

L'analyse des promotions par catégorie montre que **toutes les promotions actuelles concernent le segment Organic** :

- **Organic Meal Solutions** : ~45 promotions
- **Organic Beverages** : ~28 promotions
- **Organic Snacks** : ~15 promotions

Aucune promotion sur les autres catégories du portefeuille (Beverages standard, Personal Care, Snacks classiques, Baby Food, Household, etc.).

### Le détail des types de promotion

![Filtre interactif sur les promotions](streamlit/assets/filtre_interactif.png)

Le filtre interactif révèle que les remises sont stables (typiquement entre 8 % et 23 %) et durent **environ 16-18 jours**. La mécanique est cohérente — c'est le **périmètre catégoriel** qui est trop étroit.

### Interprétation métier

Cette **mono-spécialisation Organic** crée trois angles morts :

1. On ne **mesure pas l'élasticité-prix** des autres catégories — on n'a aucune idée de leur réactivité aux promotions
2. On laisse **toutes les autres catégories sans levier promotionnel** alors qu'elles représentent l'essentiel des volumes
3. On **rend la marque "Organic" prévisible** : les clients attendent les promotions, ce qui peut habituer à ne plus acheter à plein tarif

### Conséquence

**Diversifier le portefeuille promotionnel** est un chantier à part entière : tester des mécaniques sur 3-4 nouvelles catégories, mesurer l'uplift sur 90 jours, et ne déployer largement que sur celles qui montrent un effet positif (en s'inspirant de la méthode régionale du constat n°2).

---

## 8. Constat n°6 — La répartition régionale est saine, à exploiter

### Une diversification géographique solide

![Performance par région](streamlit/assets/performance_par_region.png)

Contrairement à ce qu'on aurait pu craindre, **aucune région ne représente un risque de concentration** :

| Région | CA total | Nb ventes |
|---|---|---|
| North America | 833 570 € | 156 |
| South America | 820 938 € | 156 |
| Europe | 706 235 € | 148 |
| Oceania | 668 243 € | 134 |
| Asia | 656 762 € | 134 |
| MENA | 634 683 € | 135 |
| Africa | 608 263 € | 121 |

L'écart entre la 1ère et la dernière région est de seulement **+37 %** — répartition très homogène pour une activité internationale.

### Les méthodes de paiement confirment la maturité du marché

![Méthodes de paiement](streamlit/assets/paiement.png)

Le mix de paiement est **équilibré sur 5 méthodes** : Cash 21,6 %, Bank Transfer 20,4 %, PayPal 19,5 %, Debit Card 19,3 %, Credit Card 19,1 %. Aucun moyen ne domine — l'entreprise est bien équipée pour la diversité des préférences clients.

### KPIs ventes — une activité de gros volume

![KPI cards ventes](streamlit/assets/KPI_cards.png)

- **CA total : ~4,9 M€**
- **984 transactions**
- **Panier moyen : ~5 008 €** → activité B2B / gros comptes, pas du retail
- **7 régions actives**

Le panier moyen de **5 000 €** confirme une activité orientée **B2B / professionnels / distributeurs**, et non du retail à l'unité. Cela change la nature des leviers — la fidélisation et la rétention par compte client deviennent encore plus stratégiques.

### Conséquence

La diversification géographique est un **atout à mieux exploiter**, pas un risque à corriger. La priorité n'est pas d'aller chercher de nouveaux marchés, mais d'**optimiser ceux qui existent déjà** — chaque région étant une cible à traiter avec sa propre logique promotionnelle (cf. constat n°2).

---

## 9. Plan d'action — 4 leviers pour reconquérir 10 points

![Plan d'action en 4 piliers](streamlit/assets/05_plan_action.svg)

### Levier 1 — Géofencer les promotions

**Constat :** −0,2 % d'uplift en moyenne, mais +46 % en Oceania.
**Action :**
- **Stop immédiat** des promotions en Afrique (uplift −47 %)
- **Pilote intensifié** en Oceania et North America (uplift > +25 %)
- **Test contrôlé** en Europe et South America avant tout déploiement
- Reconcevoir le calendrier promo **par région** plutôt qu'au niveau groupe

**Cible :** uplift moyen positif d'ici 3 mois sur les régions retenues.

### Levier 2 — Fragmenter les budgets

**Constat :** les meilleurs ROI (>1) se trouvent sur des budgets de 5-8 k€.
**Action :**
- Diviser chaque méga-campagne (~250 k€) en **30-40 campagnes pilotes** de 5-10 k€
- **Reproduire le modèle Mcbride PLC** (Radio Europe Electronics, ROI 1,73) avec déclinaisons
- A/B tester par région × canal × catégorie avant de scaler
- Mettre en place un **scoring temps réel** des campagnes en cours pour couper rapidement les non-performantes

**Cible :** ROI moyen passe de **x 0,01 à x 1,2** minimum.

### Levier 3 — Inverser le calendrier marketing

**Constat :** pic en janvier-mai, creux en septembre-octobre.
**Action :**
- **Pression marketing maximale en novembre-décembre-janvier** pour amplifier le pic de janvier
- **Réduction des dépenses en septembre-octobre** (creux de saison)
- Préparer une **2ème vague en avril-mai** (pic de mai souvent ignoré)
- Caler le sourcing et le stock sur ce nouveau calendrier

**Cible :** **+15 % de CA sur la fenêtre Q1 2026** vs Q1 année précédente.

### Levier 4 — Diversifier le portefeuille promotionnel

**Constat :** 88 promotions sur 88 sont sur le segment Organic uniquement.
**Action :**
- Lancer des **pilotes promotionnels sur 3 nouvelles catégories** (Beverages standard, Personal Care, Snacks)
- Mesurer l'uplift sur 90 jours avant tout déploiement large
- Tester **d'autres mécaniques** que la simple remise % : bundles, cross-sell, paliers de volume
- Surveiller le risque d'**accoutumance promo** sur les catégories Organic

**Cible :** **couverture catégorielle des promotions × 3** d'ici 6 mois.

---

## 10. Roadmap d'exécution sur 6 mois

![Roadmap 6 mois](streamlit/assets/06_roadmap.svg)

| Échéance | Actions clés | Bénéfice attendu |
|---|---|---|
| **M+1** | Stop promotions Afrique • Audit campagnes ROI < 1 | Pertes stoppées immédiatement |
| **M+2** | Pilotes Oceania boost (+46 %) • 10 mini-campagnes ciblées | Mesure de ROI par cluster |
| **M+3** | Plan media Nov-Janvier • Diversification 3 nouvelles catégories promo | Budget réorienté vers la haute saison |
| **M+4 / M+5** | Exécution du pic Q1 (Janvier 470 k€) • Pression maximale | CA Q1 +15 % vs N-1 |
| **M+6** | Bilan complet • Refresh des modèles • Calibration pour le pic de Mai | Cible **27 % de part de marché** (mi-objectif) |

> **Aucun investissement supplémentaire** : la roadmap repose intégralement sur la **réallocation** du budget existant.

---

## 11. Indicateurs de succès

Cinq indicateurs principaux à suivre **mensuellement** via les dashboards Streamlit :

| Indicateur | Aujourd'hui | Cible 6 mois |
|---|---|---|
| **Part de marché** | 22 % | **27 %** (mi-objectif) |
| **ROI marketing moyen** | x 0,01 | **x 1,2** minimum |
| **Uplift promo (régions retenues)** | −0,2 % global | **+25 %** sur Oceania / North America |
| **% campagnes ROI > 1** | < 5 % du top 10 | **> 50 %** du top 50 |
| **Couverture catégorielle promo** | 3 catégories Organic | **9 catégories** |

---

## 12. Conclusion

On constate après analyse des données fournies que la stratégie marketing actuelle ne crée pas plus de valeur; en effet le ROI est quasiment nul et les promotions ne permettent pas d'augmenter les ventes. Les budgets alloués ne sont pas ciblés sur un canal précis mais plutôt sur des canaux différents ce qui ne donne pas des résultats positifs.

**les leviers gagnants sont déjà visibles dans nos propres données** :  Comme en témoigne les résultats ci-dessous 

- Une promotion bien ciblée en Oceania crée **+46 % de panier moyen**
- Une campagne radio européenne à 5 720 € génère un **ROI de 1,73**
- Le pic de janvier représente **+47 %** vs le creux d'octobre

On remarque que l'objectif de **22 % → 32 % de part de marché** n'a pas demandé plus de moyens lorsque les mésures suivantes sont mises en oeuvre :  

1. **Arrêter les campagnes dont le ROI est inferieur à 1** (pour les promotions Afrique, Europe, South America)
2. **Reproduire les modèles gagnants** identifiés dans les données 
3. **Aligner le calendrier sur la saisonnalité réelle** (pic Q1, pas T4)
4. **Diversifier intelligemment** le portefeuille promotionnel au-delà de l'Organic

C'est la définition même d'une transformation **data-driven** : laisser les données dicter la stratégie, plutôt que reconduire les habitudes par défaut.

---

