-- Pour les contrats entièrement remboursés dans l'échéancier, la somme du capital remboursé
-- doit égaler le montant financé (à 1 € près, pour les arrondis).
with remboursement as (
    select id_contrat, sum(part_capital) as capital_rembourse, min(capital_restant_du) as reste
    from {{ ref('stg_echeances') }}
    group by id_contrat
)
select c.id_contrat, c.montant_finance, r.capital_rembourse
from {{ ref('stg_contrats') }} c
join remboursement r using (id_contrat)
where r.reste = 0
  and abs(c.montant_finance - r.capital_rembourse) > 1
