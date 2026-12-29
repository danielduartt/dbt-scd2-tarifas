





with validation_errors as (

    select
        empresa, banco, meio_pagamento, data_inicio
    from 'data/tarifas_contrato.parquet'
    group by empresa, banco, meio_pagamento, data_inicio
    having count(*) > 1

)

select *
from validation_errors


