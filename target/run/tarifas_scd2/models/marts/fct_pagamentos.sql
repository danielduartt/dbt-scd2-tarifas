
  
  create view "tarifas"."main"."fct_pagamentos__dbt_tmp" as (
    with pagamentos as (
    select * from "tarifas"."main"."stg_pagamentos"
),
tarifas as (
    select * from "tarifas"."main"."dim_tarifas"
),
final as (
    select
        p.id_pagamento,
        p.tarifa_key,
        t.tarifa_versao_key,
        p.empresa,
        p.banco,
        p.meio_pagamento,
        p.data_pagamento,
        p.valor_pago,
        t.valor_tarifa                  as custo_tarifa,
        p.valor_pago - t.valor_tarifa   as valor_liquido
    from pagamentos p
    left join tarifas t
        on  p.tarifa_key      =  t.tarifa_key
        and p.data_pagamento  >= t.valido_de
        and p.data_pagamento  <  t.valido_ate
)
select * from final
  );
