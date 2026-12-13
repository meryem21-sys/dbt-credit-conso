-- Encours : un contrat actif par fin de mois, avec sa tranche de retard
with situation as (
    select * from {{ ref('int_situation_contrat_mensuelle') }}
),

contrats as (
    select id_contrat, id_client, code_produit, code_agence, canal
    from {{ ref('stg_contrats') }}
)

select
    s.id_contrat || '-' || strftime(s.fin_mois, '%Y%m') as id_encours,
    s.fin_mois,
    s.id_contrat,
    c.id_client,
    c.code_produit,
    c.code_agence,
    c.canal,
    s.capital_restant_du                                 as encours,
    s.jours_retard,
    {{ tranche_retard('s.jours_retard') }}               as tranche_retard,
    s.jours_retard > 90                                  as est_en_defaut
from situation s
join contrats c using (id_contrat)
