
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with all_values as (

    select
        tipo_mudanca as value_field,
        count(*) as n_records

    from "tarifas"."main"."dim_tarifas"
    group by tipo_mudanca

)

select *
from all_values
where value_field not in (
    'inicial','sem_alteracao','zerada','aumento','reducao'
)



  
  
      
    ) dbt_internal_test