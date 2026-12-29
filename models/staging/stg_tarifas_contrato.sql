with origem as (
    select * from {{ source('raw', 'tarifas_contrato') }}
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
        {{ dbt_utils.generate_surrogate_key(['empresa', 'banco', 'meio_pagamento']) }}
            as tarifa_key,
        *
    from tratado
)
select * from final