
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        empresa, banco, meio_pagamento, data_inicio
    from 'data/tarifas_contrato.parquet'
    group by empresa, banco, meio_pagamento, data_inicio
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test