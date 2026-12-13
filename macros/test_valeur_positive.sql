{#- Test générique : la colonne ne contient aucune valeur strictement négative. -#}
{% test valeur_positive(model, column_name) %}
select {{ column_name }}
from {{ model }}
where {{ column_name }} < 0
{% endtest %}
