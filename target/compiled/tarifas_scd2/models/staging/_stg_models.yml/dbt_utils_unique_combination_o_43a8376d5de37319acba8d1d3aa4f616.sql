





with validation_errors as (

    select
        tarifa_key, data_inicio
    from "tarifas"."main"."stg_tarifas_contrato"
    group by tarifa_key, data_inicio
    having count(*) > 1

)

select *
from validation_errors


