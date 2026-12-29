
-- Fixture for stg_tarifas_contrato
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(1.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-01-01' as DATE) as "data_inicio"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(1.5 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-02-01' as DATE) as "data_inicio"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(0.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-03-01' as DATE) as "data_inicio"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast(0.0 as DECIMAL(10,2)) as "valor_tarifa", try_cast('2026-04-01' as DATE) as "data_inicio"