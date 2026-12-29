
    
    

select
    tarifa_versao_key as unique_field,
    count(*) as n_records

from "tarifas"."main"."dim_tarifas"
where tarifa_versao_key is not null
group by tarifa_versao_key
having count(*) > 1


