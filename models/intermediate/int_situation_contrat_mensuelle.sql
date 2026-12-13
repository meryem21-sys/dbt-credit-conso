-- Situation de chaque contrat à chaque fin de mois : capital restant dû et retard maximal.
-- C'est la base des indicateurs de risque (encours, taux de défaut).
with contrats as (
    select * from {{ ref('stg_contrats') }}
),

echeances as (
    select * from {{ ref('stg_echeances') }}
),

fins_de_mois as (
    select cast(last_day(m) as date) as fin_mois
    from range(date '2024-01-01', date '{{ var("date_arrete") }}' + interval 1 day, interval 1 month) as t(m)
),

contrat_mois as (
    select c.id_contrat, c.montant_finance, f.fin_mois
    from contrats c
    join fins_de_mois f on f.fin_mois >= c.date_signature
),

capital as (
    -- capital restant dû après la dernière échéance tombée avant la fin du mois
    select
        cm.id_contrat,
        cm.fin_mois,
        coalesce(
            arg_max(e.capital_restant_du, e.date_echeance),
            any_value(cm.montant_finance)
        ) as capital_restant_du
    from contrat_mois cm
    left join echeances e
        on e.id_contrat = cm.id_contrat
       and e.date_echeance <= cm.fin_mois
    group by cm.id_contrat, cm.fin_mois
),

retard as (
    -- plus ancienne échéance non réglée à la fin du mois
    select
        cm.id_contrat,
        cm.fin_mois,
        coalesce(max(date_diff('day', e.date_echeance, cm.fin_mois)), 0) as jours_retard
    from contrat_mois cm
    left join echeances e
        on e.id_contrat = cm.id_contrat
       and e.date_echeance <= cm.fin_mois
       and (e.date_paiement is null or e.date_paiement > cm.fin_mois)
    group by cm.id_contrat, cm.fin_mois
)

select
    c.id_contrat,
    c.fin_mois,
    c.capital_restant_du,
    r.jours_retard
from capital c
join retard r using (id_contrat, fin_mois)
where c.capital_restant_du > 0
