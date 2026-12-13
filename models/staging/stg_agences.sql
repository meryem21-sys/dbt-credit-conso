select
    code_agence,
    libelle_agence,
    region
from {{ ref('raw_agences') }}
