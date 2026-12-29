
    
    

select
    tarifa_key as unique_field,
    count(*) as n_records

from (select * from "tarifas"."main"."dim_tarifas" where is_ultima_versao) dbt_subquery
where tarifa_key is not null
group by tarifa_key
having count(*) > 1


