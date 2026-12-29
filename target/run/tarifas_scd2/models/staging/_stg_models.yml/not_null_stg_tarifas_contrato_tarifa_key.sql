
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select tarifa_key
from "tarifas"."main"."stg_tarifas_contrato"
where tarifa_key is null



  
  
      
    ) dbt_internal_test