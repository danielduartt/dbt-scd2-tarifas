
    -- Build actual result given inputs
with dbt_internal_unit_test_actual as (
  select
    "id_pagamento","tarifa_versao_key","custo_tarifa","valor_liquido", 'actual' as "actual_or_expected"
  from (
    with  __dbt__cte__stg_pagamentos as (

-- Fixture for stg_pagamentos
select try_cast('t1' as character varying) as "tarifa_key", try_cast(1 as BIGINT) as "id_pagamento", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast('2026-02-28' as DATE) as "data_pagamento", try_cast(100.0 as DECIMAL(10,2)) as "valor_pago"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(2 as BIGINT) as "id_pagamento", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast('2026-03-01' as DATE) as "data_pagamento", try_cast(100.0 as DECIMAL(10,2)) as "valor_pago"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(3 as BIGINT) as "id_pagamento", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast('2026-03-02' as DATE) as "data_pagamento", try_cast(100.0 as DECIMAL(10,2)) as "valor_pago"
),  __dbt__cte__dim_tarifas as (

-- Fixture for dim_tarifas
select try_cast('t1-v1' as character varying) as "tarifa_versao_key", try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(null as BIGINT) as "versao", try_cast(1.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast(null as DECIMAL(10,2)) as "valor_anterior", try_cast(null as character varying(256)) as "tipo_mudanca", try_cast('2026-01-01' as DATE) as "valido_de", try_cast('2026-03-01' as DATE) as "valido_ate", try_cast(null as BOOLEAN) as "is_ultima_versao"
union all
select try_cast('t1-v2' as character varying) as "tarifa_versao_key", try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(null as BIGINT) as "versao", try_cast(2.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast(null as DECIMAL(10,2)) as "valor_anterior", try_cast(null as character varying(256)) as "tipo_mudanca", try_cast('2026-03-01' as DATE) as "valido_de", try_cast('9999-12-31' as DATE) as "valido_ate", try_cast(null as BOOLEAN) as "is_ultima_versao"
), pagamentos as (
    select * from __dbt__cte__stg_pagamentos
),
tarifas as (
    select * from __dbt__cte__dim_tarifas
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
  ) _dbt_internal_unit_test_actual
),
-- Build expected result
dbt_internal_unit_test_expected as (
  select
    "id_pagamento", "tarifa_versao_key", "custo_tarifa", "valor_liquido", 'expected' as "actual_or_expected"
  from (
    select try_cast(1 as BIGINT) as "id_pagamento", try_cast('t1-v1' as character varying) as "tarifa_versao_key", try_cast(1.0 as DECIMAL(10,2)) as "custo_tarifa", try_cast(99.0 as DECIMAL(11,2)) as "valor_liquido"
union all
select try_cast(2 as BIGINT) as "id_pagamento", try_cast('t1-v2' as character varying) as "tarifa_versao_key", try_cast(2.0 as DECIMAL(10,2)) as "custo_tarifa", try_cast(98.0 as DECIMAL(11,2)) as "valor_liquido"
union all
select try_cast(3 as BIGINT) as "id_pagamento", try_cast('t1-v2' as character varying) as "tarifa_versao_key", try_cast(2.0 as DECIMAL(10,2)) as "custo_tarifa", try_cast(98.0 as DECIMAL(11,2)) as "valor_liquido"
  ) _dbt_internal_unit_test_expected
)
-- Union actual and expected results
select * from dbt_internal_unit_test_actual
union all
select * from dbt_internal_unit_test_expected