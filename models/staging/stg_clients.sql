-- Nettoyage des clients : typage, normalisation de la CSP, suppression des doublons
with source as (
    select * from {{ ref('raw_clients') }}
),

nettoye as (
    select
        trim(id_client)                                     as id_client,
        cast(date_naissance as date)                        as date_naissance,
        upper(left(trim(csp), 1)) || lower(substr(trim(csp), 2)) as csp,
        try_cast(nullif(trim(revenu_mensuel_net), '') as integer) as revenu_mensuel_net,
        trim(code_agence)                                   as code_agence,
        cast(date_entree_relation as date)                  as date_entree_relation
    from source
),

dedoublonne as (
    select *,
           row_number() over (partition by id_client order by date_entree_relation) as rang
    from nettoye
)

select
    id_client,
    date_naissance,
    csp,
    revenu_mensuel_net,
    code_agence,
    date_entree_relation
from dedoublonne
where rang = 1
