with source as (
    select * from {{ ref('raw_echeances') }}
)

select
    id_contrat || '-' || lpad(cast(num_echeance as varchar), 3, '0') as id_echeance,
    id_contrat,
    cast(num_echeance as integer)               as num_echeance,
    cast(date_echeance as date)                 as date_echeance,
    cast(montant_echeance as decimal(12,2))     as montant_echeance,
    cast(part_capital as decimal(12,2))         as part_capital,
    cast(part_interets as decimal(12,2))        as part_interets,
    cast(capital_restant_du as decimal(12,2))   as capital_restant_du,
    try_cast(nullif(date_paiement, '') as date) as date_paiement
from source
