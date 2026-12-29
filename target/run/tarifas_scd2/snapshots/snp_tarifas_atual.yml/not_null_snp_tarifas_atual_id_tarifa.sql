
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    



select id_tarifa
from "tarifas"."main"."snp_tarifas_atual"
where id_tarifa is null



  
  
      
    ) dbt_internal_test