-- Calendrier pour Power BI (une ligne par jour)
select
    cast(d as date)                       as date_jour,
    year(d)                               as annee,
    month(d)                              as mois,
    strftime(d, '%Y-%m')                  as annee_mois,
    'T' || quarter(d)                     as trimestre,
    cast(last_day(d) as date)             as fin_mois
from range(date '2024-01-01', date '{{ var("date_arrete") }}' + interval 1 day, interval 1 day) as t(d)
