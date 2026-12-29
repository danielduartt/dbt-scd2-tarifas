
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        meio_pagamento as value_field,
        count(*) as n_records

    from 'data/tarifas_contrato.parquet'
    group by meio_pagamento

)

select *
from all_values
where value_field not in (
    'pix','boleto','debito_automatico'
)



  
  
      
    ) dbt_internal_test