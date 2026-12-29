
    
    select
      count(*) as failures,
      count(*) != 0 as should_warn,
      count(*) != 0 as should_error
    from (
      
    
  with trocas as (

    -- dias em que uma versão nova começa (a versão 1 não é "troca")
    select
        tarifa_key,
        tarifa_versao_key,
        valido_de as dia_da_troca
    from "tarifas"."main"."dim_tarifas"
    where versao > 1

)

select
    f.id_pagamento,
    f.data_pagamento,
    f.tarifa_versao_key as versao_recebida,
    t.tarifa_versao_key as versao_esperada
from "tarifas"."main"."fct_pagamentos" f
inner join trocas t
    on  f.tarifa_key     = t.tarifa_key
    and f.data_pagamento = t.dia_da_troca
where f.tarifa_versao_key is distinct from t.tarifa_versao_key
  
  
      
    ) dbt_internal_test