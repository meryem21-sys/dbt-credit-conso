with clients as (
    select * from {{ ref('stg_clients') }}
)

select
    id_client,
    csp,
    code_agence,
    date_entree_relation,
    date_diff('year', date_naissance, date '{{ var("date_arrete") }}') as age,
    case
        when date_diff('year', date_naissance, date '{{ var("date_arrete") }}') < 30 then '18-29 ans'
        when date_diff('year', date_naissance, date '{{ var("date_arrete") }}') < 45 then '30-44 ans'
        when date_diff('year', date_naissance, date '{{ var("date_arrete") }}') < 60 then '45-59 ans'
        else '60 ans et plus'
    end as tranche_age,
    revenu_mensuel_net,
    case
        when revenu_mensuel_net is null then 'Non renseigné'
        when revenu_mensuel_net < 1500  then '< 1 500 €'
        when revenu_mensuel_net < 2500  then '1 500 - 2 499 €'
        when revenu_mensuel_net < 4000  then '2 500 - 3 999 €'
        else '4 000 € et plus'
    end as tranche_revenu
from clients
