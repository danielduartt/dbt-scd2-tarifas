
    
    select
      coalesce(sum(diff_count), 0) as failures,
      coalesce(sum(diff_count), 0) != 0 as should_warn,
      coalesce(sum(diff_count), 0) != 0 as should_error
    from (
      
    
  




with a as (

    select 
      
      1 as id_dbtutils_test_equal_rowcount,
      count(*) as count_a 
    from "tarifas"."main"."fct_pagamentos"
    group by id_dbtutils_test_equal_rowcount


),
b as (

    select 
      
      1 as id_dbtutils_test_equal_rowcount,
      count(*) as count_b 
    from "tarifas"."main"."stg_pagamentos"
    group by id_dbtutils_test_equal_rowcount

),
final as (

    select
    
        a.id_dbtutils_test_equal_rowcount as id_dbtutils_test_equal_rowcount_a,
          b.id_dbtutils_test_equal_rowcount as id_dbtutils_test_equal_rowcount_b,
        

        coalesce(count_a, 0) as count_a,
        coalesce(count_b, 0) as count_b,
        abs(coalesce(count_a, 0) - coalesce(count_b, 0)) as diff_count

    from a
    full join b
    on
    a.id_dbtutils_test_equal_rowcount = b.id_dbtutils_test_equal_rowcount
    


)

select * from final


  
  
      
    ) dbt_internal_test