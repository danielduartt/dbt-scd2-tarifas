
-- Fixture for stg_pagamentos
select try_cast('t1' as character varying) as "tarifa_key", try_cast(1 as BIGINT) as "id_pagamento", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast('2026-02-28' as DATE) as "data_pagamento", try_cast(100.0 as DECIMAL(10,2)) as "valor_pago"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(2 as BIGINT) as "id_pagamento", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast('2026-03-01' as DATE) as "data_pagamento", try_cast(100.0 as DECIMAL(10,2)) as "valor_pago"
union all
select try_cast('t1' as character varying) as "tarifa_key", try_cast(3 as BIGINT) as "id_pagamento", try_cast(null as character varying(256)) as "empresa", try_cast(null as character varying(256)) as "banco", try_cast(null as character varying(256)) as "meio_pagamento", try_cast('2026-03-02' as DATE) as "data_pagamento", try_cast(100.0 as DECIMAL(10,2)) as "valor_pago"