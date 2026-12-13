# Rapport Power BI à partir des tables du projet

## 1. Préparer les données

```bash
dbt build
python scripts/exporter_pour_powerbi.py
```

Les fichiers CSV (séparateur `;`) sont créés dans `exports/`.

## 2. Charger dans Power BI Desktop

*Obtenir les données → Texte/CSV* pour chaque fichier, puis vérifier les types
(dates en `Date`, montants en `Nombre décimal fixe`).

## 3. Modèle en étoile

| Relation | De | Vers | Cardinalité |
|---|---|---|---|
| Client | `fct_contrats[id_client]`, `fct_encours_mensuel[id_client]` | `dim_clients[id_client]` | plusieurs à un |
| Produit | `fct_*[code_produit]` | `dim_produits[code_produit]` | plusieurs à un |
| Agence | `fct_*[code_agence]` | `dim_agences[code_agence]` | plusieurs à un |
| Date de signature | `fct_contrats[date_signature]` | `dim_date[date_jour]` | plusieurs à un (active) |
| Date d'arrêté | `fct_encours_mensuel[fin_mois]` | `dim_date[date_jour]` | plusieurs à un (inactive, activée par USERELATIONSHIP) |

Marquer `dim_date` comme table de dates.

## 4. Mesures DAX

```dax
Production (€) = SUM ( fct_contrats[montant_finance] )

Nb contrats = COUNTROWS ( fct_contrats )

Taux moyen pondéré =
DIVIDE (
    SUMX ( fct_contrats, fct_contrats[montant_finance] * fct_contrats[taux_nominal_pct] ),
    [Production (€)]
) / 100

-- L'encours est un stock : on prend la dernière fin de mois de la période filtrée
Encours (€) =
VAR _dernier_mois = MAX ( dim_date[fin_mois] )
RETURN
    CALCULATE (
        SUM ( fct_encours_mensuel[encours] ),
        fct_encours_mensuel[fin_mois] = _dernier_mois,
        USERELATIONSHIP ( fct_encours_mensuel[fin_mois], dim_date[date_jour] )
    )

Encours en défaut (€) =
CALCULATE ( [Encours (€)], fct_encours_mensuel[est_en_defaut] = TRUE () )

Taux de défaut = DIVIDE ( [Encours en défaut (€)], [Encours (€)] )
```

## 5. Pages suggérées

1. **Production** : production par mois et par produit, répartition par canal, taux moyen pondéré.
2. **Risque** : encours et taux de défaut par mois, répartition par tranche de retard, top agences.
3. **Clients** : production par tranche d'âge et de revenu, taux d'effort médian.
