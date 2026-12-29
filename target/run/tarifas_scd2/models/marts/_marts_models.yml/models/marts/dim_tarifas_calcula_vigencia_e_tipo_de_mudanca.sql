
    -- Build actual result given inputs
with dbt_internal_unit_test_actual as (
  select
    "versao","tipo_mudanca","valido_de","valido_ate","is_ultima_versao", 'actual' as "actual_or_expected"
  from (
    with  __dbt__cte__stg_tarifas_contrato as (

-- Fixture for stg_tarifas_contrato
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(1.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-01-01' as DATE) as "data_inicio"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(1.5 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-02-01' as DATE) as "data_inicio"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(0.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-03-01' as DATE) as "data_inicio"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(0.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-04-01' as DATE) as "data_inicio"
), tarifas as (
    select * from __dbt__cte__stg_tarifas_contrato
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
  ) _dbt_internal_unit_test_actual
),
-- Build expected result
dbt_internal_unit_test_expected as (
  select
    "versao", "tipo_mudanca", "valido_de", "valido_ate", "is_ultima_versao", 'expected' as "actual_or_expected"
  from (
    select try_cast(1 as BIGINT) as "versao", try_cast('inicial' as character varying) as "tipo_mudanca", try_cast('2026-01-01' as DATE) as "valido_de", try_cast('2026-02-01' as DATE) as "valido_ate", try_cast(False as BOOLEAN) as "is_ultima_versao"
union all
select try_cast(2 as BIGINT) as "versao", try_cast('aumento' as character varying) as "tipo_mudanca", try_cast('2026-02-01' as DATE) as "valido_de", try_cast('2026-03-01' as DATE) as "valido_ate", try_cast(False as BOOLEAN) as "is_ultima_versao"
union all
select try_cast(3 as BIGINT) as "versao", try_cast('zerada' as character varying) as "tipo_mudanca", try_cast('2026-03-01' as DATE) as "valido_de", try_cast('2026-04-01' as DATE) as "valido_ate", try_cast(False as BOOLEAN) as "is_ultima_versao"
union all
select try_cast(4 as BIGINT) as "versao", try_cast('sem_alteracao' as character varying) as "tipo_mudanca", try_cast('2026-04-01' as DATE) as "valido_de", try_cast('9999-12-31' as DATE) as "valido_ate", try_cast(True as BOOLEAN) as "is_ultima_versao"
  ) _dbt_internal_unit_test_expected
)
-- Union actual and expected results
select * from dbt_internal_unit_test_actual
union all
select * from dbt_internal_unit_test_expected