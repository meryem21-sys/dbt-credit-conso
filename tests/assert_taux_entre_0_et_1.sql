-- Les taux du tableau de bord risque doivent rester entre 0 et 1.
select *
from {{ ref('mart_kpi_risque_mensuel') }}
where taux_defaut not between 0 and 1
   or taux_retard_30j not between 0 and 1
   or taux_defaut > taux_retard_30j
