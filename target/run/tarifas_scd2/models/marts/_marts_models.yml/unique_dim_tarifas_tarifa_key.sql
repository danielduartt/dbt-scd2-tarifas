
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  
    
    

select
    tarifa_key as unique_field,
    count(*) as n_records

from (select * from "tarifas"."main"."dim_tarifas" where is_ultima_versao) dbt_subquery
where tarifa_key is not null
group by tarifa_key
having count(*) > 1



  
  
      
    ) dbt_internal_test