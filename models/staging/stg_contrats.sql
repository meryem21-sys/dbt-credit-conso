with source as (
    select * from {{ ref('raw_contrats') }}
)

select
    id_contrat,
    id_client,
    upper(code_produit)                    as code_produit,
    upper(canal)                           as canal,
    code_agence,
    cast(date_signature as date)           as date_signature,
    cast(montant_finance as decimal(12,2)) as montant_finance,
    cast(taux_nominal as decimal(5,2))     as taux_nominal_pct,
    cast(duree_mois as integer)            as duree_mois
from source
