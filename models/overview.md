{% docs __overview__ %}

# dbt-scd2-tarifas

Projeto de demonstração: como modelar **tarifas que mudam ao longo do tempo**
(SCD Tipo 2) com dbt e DuckDB, sem nenhuma infraestrutura em nuvem.

Os dados são **fictícios**, gerados pelo `scripts/gerar_dados.py`.

## O problema

Cada combinação de empresa + banco + meio de pagamento tem uma tarifa que
aumenta, diminui e às vezes zera. O custo de cada pagamento precisa usar a
tarifa que valia **no dia do pagamento**, não a de hoje.

## As duas abordagens

| | Model com `lead()` | Snapshot |
|---|---|---|
| Fonte | `tarifas_contrato` (já informa a vigência) | `tarifas_atual` (sobrescreve o valor) |
| Resultado | `dim_tarifas` | `snp_tarifas_atual` |
| Datas | Quando a tarifa **passou a valer** | Quando o dbt **viu** a mudança |
| Reproduzível do zero? | Sim | Não: o histórico só existe na tabela |

## Camadas

- **staging** (`stg_`): limpeza e padronização, uma view por fonte.
- **marts**: `dim_tarifas` (versões da tarifa) e `fct_pagamentos`
  (custo de cada pagamento, com o join por vigência `[valido_de, valido_ate)`).
- **snapshots**: histórico da fonte que sobrescreve.

## Como navegar

Clique em **View Lineage Graph**, no canto inferior direito, para ver
o caminho dos dados das fontes até a `fct_pagamentos`.

{% enddocs %}