select
    upper(code_produit) as code_produit,
    libelle_produit,
    famille_produit
from {{ ref('raw_produits') }}
