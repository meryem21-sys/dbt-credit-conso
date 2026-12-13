-- Rapprochement : le montant financé de la table de faits doit égaler celui des contrats bruts.
-- Le test échoue s'il renvoie une ligne.
with brut as (
    select sum(cast(montant_finance as decimal(14,2))) as total from {{ ref('raw_contrats') }}
),
fait as (
    select sum(montant_finance) as total from {{ ref('fct_contrats') }}
)
select brut.total as total_brut, fait.total as total_fait
from brut, fait
where abs(brut.total - fait.total) > 0.01
