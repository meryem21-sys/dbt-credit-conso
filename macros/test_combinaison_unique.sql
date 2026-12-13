{#- Test générique : la combinaison de colonnes est unique (équivalent de dbt_utils.unique_combination_of_columns, sans dépendance). -#}
{% test dbt_utils_like_unique_combination(model, columns) %}
select {{ columns | join(', ') }}, count(*) as nb
from {{ model }}
group by {{ columns | join(', ') }}
having count(*) > 1
{% endtest %}
