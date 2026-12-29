
  
  create view "tarifas"."main"."dim_tarifas__dbt_tmp" as (
    with tarifas as (
    select * from "tarifas"."main"."stg_tarifas_contrato"
),
com_vizinhos as (
    select
        tarifa_key,
        empresa,
        banco,
        meio_pagamento,
        valor_tarifa,
        data_inicio as valido_de,
        lead(data_inicio) over (
            partition by tarifa_key order by data_inicio
        ) as inicio_proxima_versao,
        lag(valor_tarifa) over (
            partition by tarifa_key order by data_inicio
        ) as valor_anterior,
        row_number() over (
            partition by tarifa_key order by data_inicio
        ) as versao
    from tarifas
),
final as (
    select
        md5(cast(coalesce(cast(tarifa_key as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(valido_de as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT))
            as tarifa_versao_key,
        tarifa_key,
        empresa,
        banco,
        meio_pagamento,
        versao,
        valor_tarifa,
        valor_anterior,
        case
            when valor_anterior is null          then 'inicial'
            when valor_tarifa = valor_anterior   then 'sem_alteracao'
            when valor_tarifa = 0                then 'zerada'
            when valor_tarifa > valor_anterior   then 'aumento'
            else                                      'reducao'
        end as tipo_mudanca,
        valido_de,
        coalesce(inicio_proxima_versao, cast('9999-12-31' as date)) as valido_ate,
        inicio_proxima_versao is null as is_ultima_versao
    from com_vizinhos
)
select * from final
  );
