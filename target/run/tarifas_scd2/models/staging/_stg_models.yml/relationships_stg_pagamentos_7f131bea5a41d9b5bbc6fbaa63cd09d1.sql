
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

with child as (
    select tarifa_key as from_field
    from "tarifas"."main"."stg_pagamentos"
    where tarifa_key is not null
),

parent as (
    select tarifa_key as to_field
    from "tarifas"."main"."stg_tarifas_contrato"
)

select
    from_field

from child
left join parent
    on child.from_field = parent.to_field

where parent.to_field is null



  
  
      
    ) dbt_internal_test