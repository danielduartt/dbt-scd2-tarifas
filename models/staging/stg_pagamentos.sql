with origem as (
    select * from {{ source('raw', 'pagamentos') }}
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
        {{ dbt_utils.generate_surrogate_key(['empresa', 'banco', 'meio_pagamento']) }}
            as tarifa_key,
        *
    from tratado
)
select * from final