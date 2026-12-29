
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select id_tarifa
from 'data/tarifas_atual.parquet'
where id_tarifa is null



  
  
      
    ) dbt_internal_test