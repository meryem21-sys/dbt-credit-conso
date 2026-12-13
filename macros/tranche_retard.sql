{#- Classe un nombre de jours de retard dans les tranches de suivi du risque. -#}
{% macro tranche_retard(jours) -%}
    case
        when {{ jours }} <= 0  then '0 - À jour'
        when {{ jours }} <= 30 then '1 - 1 à 30 j'
        when {{ jours }} <= 90 then '2 - 31 à 90 j'
        else '3 - Plus de 90 j (défaut)'
    end
{%- endmacro %}
