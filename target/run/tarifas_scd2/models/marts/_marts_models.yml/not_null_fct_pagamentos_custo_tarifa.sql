
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select custo_tarifa
from "tarifas"."main"."fct_pagamentos"
where custo_tarifa is null



  
  
      
    ) dbt_internal_test