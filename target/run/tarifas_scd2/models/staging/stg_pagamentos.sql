
  
  create view "tarifas"."main"."stg_pagamentos__dbt_tmp" as (
    with origem as (
    select * from 'data/pagamentos.parquet'
),
tratado as (
    select
        cast(id_pagamento as bigint)         as id_pagamento,
        trim(empresa)                        as empresa,
        trim(banco)                          as banco,
        lower(trim(meio_pagamento))          as meio_pagamento,
        cast(data_pagamento as date)         as data_pagamento,
        cast(valor_pago as decimal(10, 2))   as valor_pago
    from origem
),
final as (
    select
        md5(cast(coalesce(cast(empresa as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(banco as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(meio_pagamento as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))
            as tarifa_key,
        *
    from tratado
)
select * from final
  );
