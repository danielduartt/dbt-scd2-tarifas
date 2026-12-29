
  
  create view "tarifas"."main"."stg_tarifas_contrato__dbt_tmp" as (
    with origem as (
    select * from 'data/tarifas_contrato.parquet'
),
tratado as (
    select
        trim(empresa)                        as empresa,
        trim(banco)                          as banco,
        lower(trim(meio_pagamento))          as meio_pagamento,
        cast(valor_tarifa as decimal(10, 2)) as valor_tarifa,
        cast(data_inicio as date)            as data_inicio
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
