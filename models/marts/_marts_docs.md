{% docs dim_tarifas %}

Dimensão de tarifas no padrão **SCD Tipo 2**: cada linha é uma **versão** da tarifa.

- A vigência é o intervalo **`[valido_de, valido_ate)`**: inclui o início e
  exclui o fim. O `valido_ate` de uma versão é igual ao `valido_de` da próxima.
- A última versão vai até `9999-12-31`.
- O `valido_ate` é calculado com `lead()`: cada versão termina quando a
  próxima começa.

**Como usar em um join:**

    data_do_evento >= valido_de and data_do_evento < valido_ate

Com `<=` no lugar do `<`, um evento no dia da troca encaixaria em duas versões.

**Testes principais:** `mutually_exclusive_ranges` (sem sobreposição e sem
buracos), uma única última versão por tarifa e um unit test cobrindo todos
os ramos do `tipo_mudanca`.

{% enddocs %}


{% docs fct_pagamentos %}

Um pagamento por linha, com a **versão da tarifa vigente na data do pagamento**.

O join com a `dim_tarifas` é um `left join` de propósito: se um pagamento não
encontrar tarifa, ele continua na tabela com valores nulos, e os testes
`not_null` e `equal_rowcount` apontam o problema, em vez de o pagamento
sumir em silêncio.

{% enddocs %}


{% docs snp_tarifas_atual %}

Histórico da fonte `tarifas_atual`, que só guarda o valor vigente.

**Duas limitações importantes:**

1. `dbt_valid_from` e `dbt_valid_to` registram **quando o dbt viu a mudança**,
   não quando a tarifa passou a valer.
2. Uma mudança que entra e sai da fonte **entre duas execuções** se perde.
   Exemplo: a tarifa de 1,30 de Sul / Gama / débito automático
   (20/03 a 01/05) não aparece aqui.

O snapshot não diferencia uma mudança real de uma recarga de dados antigos.
Esta tabela é tratada como **dado de origem**: apagá-la apaga o histórico.

{% enddocs %}