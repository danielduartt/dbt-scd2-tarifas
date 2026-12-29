
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select tarifa_versao_key
from "tarifas"."main"."fct_pagamentos"
where tarifa_versao_key is null



  
  
      
    ) dbt_internal_test