# Crédit à la consommation : pipeline dbt de la donnée brute au pilotage du risque

Projet dbt de bout en bout sur un portefeuille de **crédits à la consommation fictif** : production commerciale, encours et suivi du risque (retards, défaut à plus de 90 jours).

> Toutes les données sont **fictives**, générées par `scripts/generer_donnees.py` avec une graine fixe. Aucune donnée réelle d'établissement n'est utilisée.

**Stack** : dbt Core · DuckDB · SQL · Python · GitHub Actions · Power BI (couche de restitution)

[![dbt build](https://github.com/meryem21-sys/dbt-credit-conso/actions/workflows/dbt_ci.yml/badge.svg)](https://github.com/meryem21-sys/dbt-credit-conso/actions/workflows/dbt_ci.yml)

![Encours et taux de défaut](docs/img/encours_defaut.png)

## Ce que fait le projet

| Question métier | Table finale |
|---|---|
| Combien produit-on, sur quels produits, par quel canal ? | `fct_contrats` |
| Quel est l'encours à chaque fin de mois, et quelle part est en retard ? | `fct_encours_mensuel` |
| Comment évoluent le taux de retard à 30 jours et le taux de défaut par produit ? | `mart_kpi_risque_mensuel` |
| Qui sont les clients (âge, revenu, taux d'effort) ? | `dim_clients` |

## Architecture

```mermaid
flowchart LR
    subgraph Sources["seeds (CSV fictifs)"]
        A[raw_clients]
        B[raw_contrats]
        C[raw_echeances]
        D[raw_produits / raw_agences]
    end
    subgraph Staging["staging : nettoyage et typage"]
        E[stg_clients]
        F[stg_contrats]
        G[stg_echeances]
        H[stg_produits / stg_agences]
    end
    subgraph Intermediate["intermediate : règles de gestion"]
        I[int_echeances_retard]
        J[int_situation_contrat_mensuelle]
    end
    subgraph Marts["marts : modèle en étoile"]
        K[fct_contrats]
        L[fct_encours_mensuel]
        M[mart_kpi_risque_mensuel]
        N[dim_clients / dim_produits / dim_agences / dim_date]
    end
    A --> E --> N
    B --> F --> K
    C --> G --> I
    G --> J
    F --> J --> L --> M
    D --> H --> N
    E --> K
```

- **Staging** : une vue par source. Typage, normalisation, et traitement des défauts de qualité laissés volontairement dans les données brutes (doublon client, revenu manquant, CSP mal saisie).
- **Intermediate** : les règles de gestion. Jours de retard par échéance ; situation de chaque contrat à chaque fin de mois (capital restant dû, retard de la plus ancienne échéance impayée).
- **Marts** : modèle en étoile prêt pour Power BI (2 tables de faits, 4 dimensions) et une table d'indicateurs de risque.

## Qualité des données : 52 tests

- **Tests génériques** : unicité, non-nullité, intégrité référentielle entre tables, valeurs autorisées.
- **Tests personnalisés** (dossier `macros/`) : `valeur_positive` et unicité d'une combinaison de colonnes (sans dépendance externe).
- **Tests de rapprochement** (dossier `tests/`) :
  - le montant financé de la table de faits égale celui des contrats bruts ;
  - pour chaque contrat soldé, le capital remboursé égale le montant financé (à 1 € près) ;
  - les taux du tableau de bord restent entre 0 et 1, et le taux de défaut ne dépasse jamais le taux de retard à 30 jours.

La chaîne complète (chargement, modèles, tests, documentation) est rejouée par **GitHub Actions** à chaque modification.

## Lancer le projet

```bash
pip install -r requirements.txt
python scripts/generer_donnees.py      # (re)génère les CSV fictifs
export DBT_PROFILES_DIR=.              # Windows : set DBT_PROFILES_DIR=.
dbt build                              # charge, construit et teste tout
dbt docs generate && dbt docs serve    # documentation et lignage
```

## Restitution Power BI

```bash
python scripts/exporter_pour_powerbi.py   # exporte les tables finales en CSV
```

Le guide [`docs/powerbi.md`](docs/powerbi.md) décrit le modèle en étoile, les relations et les mesures DAX (encours en fin de période, taux de défaut, taux moyen pondéré).

![Rapport Power BI construit sur les tables du projet](docs/img/rapport_powerbi.png)

*Rapport Power BI Desktop construit sur les tables finales du projet : modèle en étoile (2 tables de faits, 4 dimensions), mesures DAX, données fictives.*

Le fichier du rapport est disponible dans [`powerbi/Credit_conso_dbt.pbix`](powerbi/Credit_conso_dbt.pbix) (Power BI Desktop). Pour l'ouvrir sur un autre poste, mettre à jour le chemin du dossier CSV dans *Transformer les données → Paramètres de la source de données*.

## Choix de modélisation

- **L'encours est un stock, pas un flux** : il ne s'additionne pas dans le temps. La table `fct_encours_mensuel` est au grain contrat × fin de mois, et la mesure DAX prend la dernière fin de mois de la période.
- **Le retard est mesuré sur la plus ancienne échéance impayée** à la fin de chaque mois, comme dans le suivi des impayés d'un établissement de crédit.
- **Le défaut** correspond à plus de 90 jours de retard.
- **Date d'arrêté paramétrable** : variable `date_arrete` dans `dbt_project.yml`.

---
Meryem Lachgar · [Portfolio](https://meryem21-sys.github.io/portfolio) · [LinkedIn](https://www.linkedin.com/in/meryem-lachgar/)
