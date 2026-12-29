
      update "tarifas"."main"."snp_tarifas_atual" as DBT_INTERNAL_TARGET
    set dbt_valid_to = DBT_INTERNAL_SOURCE.dbt_valid_to
    from "snp_tarifas_atual__dbt_tmp20261229115628740237" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_scd_id::text = DBT_INTERNAL_TARGET.dbt_scd_id::text
      and DBT_INTERNAL_SOURCE.dbt_change_type::text in ('update'::text, 'delete'::text)
      
        and (DBT_INTERNAL_TARGET.dbt_valid_to = cast('9999-12-31' as timestamp) or DBT_INTERNAL_TARGET.dbt_valid_to is null);
      

    insert into "tarifas"."main"."snp_tarifas_atual" ("id_tarifa", "empresa", "banco", "meio_pagamento", "valor_tarifa", "dbt_updated_at", "dbt_valid_from", "dbt_valid_to", "dbt_scd_id")
    select DBT_INTERNAL_SOURCE."id_tarifa",DBT_INTERNAL_SOURCE."empresa",DBT_INTERNAL_SOURCE."banco",DBT_INTERNAL_SOURCE."meio_pagamento",DBT_INTERNAL_SOURCE."valor_tarifa",DBT_INTERNAL_SOURCE."dbt_updated_at",DBT_INTERNAL_SOURCE."dbt_valid_from",DBT_INTERNAL_SOURCE."dbt_valid_to",DBT_INTERNAL_SOURCE."dbt_scd_id"
    from "snp_tarifas_atual__dbt_tmp20261229115628740237" as DBT_INTERNAL_SOURCE
    where DBT_INTERNAL_SOURCE.dbt_change_type::text = 'insert'::text;


  