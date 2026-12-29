
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select valor_tarifa
from 'data/tarifas_contrato.parquet'
where valor_tarifa is null



  
  
      
    ) dbt_internal_test