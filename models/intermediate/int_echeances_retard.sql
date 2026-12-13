-- Jours de retard de chaque échéance, vus à la date d'arrêté
with echeances as (
    select * from {{ ref('stg_echeances') }}
)

select
    *,
    case
        when date_paiement is not null
            then greatest(date_diff('day', date_echeance, date_paiement), 0)
        else greatest(date_diff('day', date_echeance, date '{{ var("date_arrete") }}'), 0)
    end                               as jours_retard,
    date_paiement is null             as est_impayee
from echeances
