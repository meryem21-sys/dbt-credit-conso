-- Production : un contrat signé par ligne, avec la mensualité et le taux d'effort
with contrats as (
    select * from {{ ref('stg_contrats') }}
),

clients as (
    select id_client, revenu_mensuel_net from {{ ref('stg_clients') }}
),

premiere_echeance as (
    select id_contrat, montant_echeance as mensualite
    from {{ ref('stg_echeances') }}
    where num_echeance = 1
)

select
    c.id_contrat,
    c.id_client,
    c.code_produit,
    c.code_agence,
    c.canal,
    c.date_signature,
    c.montant_finance,
    c.taux_nominal_pct,
    c.duree_mois,
    p.mensualite,
    round(p.mensualite / nullif(cl.revenu_mensuel_net, 0), 3) as taux_effort
from contrats c
left join premiere_echeance p using (id_contrat)
left join clients cl using (id_client)
