
    
    

select
    id_tarifa as unique_field,
    count(*) as n_records

from 'data/tarifas_atual.parquet'
where id_tarifa is not null
group by id_tarifa
having count(*) > 1


