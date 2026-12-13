-- Tableau de bord risque : indicateurs mensuels par produit
with encours as (
    select * from {{ ref('fct_encours_mensuel') }}
)

select
    fin_mois,
    code_produit,
    count(*)                                                       as nb_contrats_actifs,
    round(sum(encours), 2)                                         as encours_total,
    round(sum(case when jours_retard > 30 then encours else 0 end), 2) as encours_retard_30j,
    round(sum(case when est_en_defaut then encours else 0 end), 2)     as encours_defaut,
    round(sum(case when jours_retard > 30 then encours else 0 end)
          / nullif(sum(encours), 0), 4)                            as taux_retard_30j,
    round(sum(case when est_en_defaut then encours else 0 end)
          / nullif(sum(encours), 0), 4)                            as taux_defaut
from encours
group by fin_mois, code_produit
