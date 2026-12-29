
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  





with validation_errors as (

    select
        tarifa_key, data_inicio
    from "tarifas"."main"."stg_tarifas_contrato"
    group by tarifa_key, data_inicio
    having count(*) > 1

)

select *
from validation_errors



  
  
      
    ) dbt_internal_test