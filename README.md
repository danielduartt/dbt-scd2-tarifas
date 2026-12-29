# dbt-scd2-tarifas

Como modelar **tarifas que mudam ao longo do tempo** com dbt: duas abordagens de
**SCD Tipo 2** (Slowly Changing Dimension) lado a lado, testadas e documentadas,
rodando 100% local com DuckDB.

> Os dados são **fictícios**, gerados por script. Nenhum dado real de empresa é usado.

---

## O problema

Cada combinação de **empresa + banco + meio de pagamento** tem uma tarifa que muda
com o tempo: aumenta, diminui e às vezes zera. O custo de cada pagamento precisa
usar a tarifa que valia **no dia do pagamento**, e não a de hoje.

Se a tabela guarda só o valor atual, todo o histórico de custo é recalculado com o
preço de hoje, e o relatório passa a mentir sobre o passado.

A solução é uma dimensão **SCD Tipo 2**: cada mudança vira uma nova linha, com duas
colunas de vigência.

| valor | valido_de  | valido_ate |                    |
|------:|------------|------------|--------------------|
|  0,80 | 2026-01-01 | 2026-03-01 |                    |
|  0,60 | 2026-03-01 | 2026-05-01 |                    |
|  0,00 | 2026-05-01 | 9999-12-31 | ← versão vigente   |

O custo de cada pagamento vem de um **join por vigência**:

```sql
data_pagamento >= valido_de and data_pagamento < valido_ate
```

---

## As duas abordagens

O projeto implementa as duas formas de construir um SCD2 no dbt. A escolha depende
de **como a fonte se comporta**.

|                         | 1. Model com `lead()`                         | 2. Snapshot do dbt                              |
|-------------------------|-----------------------------------------------|-------------------------------------------------|
| Fonte                   | `tarifas_contrato`: já informa a vigência     | `tarifas_atual`: só guarda o valor de hoje      |
| Resultado               | `dim_tarifas`                                 | `snp_tarifas_atual`                             |
| O que as datas mostram  | Quando a tarifa **passou a valer** (negócio)  | Quando o dbt **viu** a mudança (execução)       |
| Mudanças entre execuções| Todas aparecem                                | Podem se perder                                 |
| Recriável do zero?      | Sim, `dbt build` recria igual                 | Não: o histórico só existe na tabela            |
| Quando usar             | A fonte tem data de início de cada versão     | A fonte sobrescreve o valor e não guarda passado|

**Regra prática:** se a fonte tem a vigência, use um model. Use snapshot só quando
ele for a única forma de guardar o histórico.

---

## Linhagem

![Gráfico de linhagem do dbt docs](docs/img/linhagem.png)

```txt
raw.tarifas_contrato → stg_tarifas_contrato → dim_tarifas ─┐
raw.pagamentos       → stg_pagamentos ─────────────────────┴→ fct_pagamentos
raw.tarifas_atual    → snp_tarifas_atual
```

---

## Estrutura do projeto

```txt
dbt-scd2-tarifas/
├── scripts/
│   └── gerar_dados.py            # gera os Parquet fictícios em data/
├── models/
│   ├── overview.md               # página inicial do dbt docs
│   ├── staging/
│   │   ├── _sources.yml          # 3 fontes (Parquet) com testes
│   │   ├── _stg_models.yml
│   │   ├── stg_tarifas_contrato.sql
│   │   └── stg_pagamentos.sql
│   └── marts/
│       ├── _marts_models.yml     # testes de dados + unit tests
│       ├── _marts_docs.md        # doc blocks
│       ├── dim_tarifas.sql       # abordagem 1: SCD2 com lead()
│       └── fct_pagamentos.sql    # join por vigência
├── snapshots/
│   └── snp_tarifas_atual.yml     # abordagem 2: snapshot (strategy: check)
├── tests/
│   └── assert_dia_da_troca_usa_tarifa_nova.sql
├── dbt_project.yml
├── profiles.yml                  # conexão local com DuckDB (sem credenciais)
├── packages.yml                  # dbt_utils
└── pyproject.toml / uv.lock      # ambiente Python (uv)
```

---

## Modelos

| Objeto                 | Tipo     | O que faz |
|------------------------|----------|-----------|
| `stg_tarifas_contrato` | view     | Limpa e tipa as tarifas e gera a `tarifa_key` (empresa + banco + meio) |
| `stg_pagamentos`       | view     | Limpa e tipa os pagamentos e gera a `tarifa_key` |
| `dim_tarifas`          | table    | Uma linha por **versão** da tarifa. `lead()` calcula o fim da vigência; `lag()` classifica a mudança (`inicial`, `aumento`, `reducao`, `zerada`, `sem_alteracao`) |
| `fct_pagamentos`       | table    | Um pagamento por linha, com a versão da tarifa vigente no dia e o custo |
| `snp_tarifas_atual`    | snapshot | Histórico da fonte que sobrescreve, com `strategy: check` em `valor_tarifa` |

---

## Testes

**34 testes de dados + 2 unit tests.**

| Onde | Principais testes | O que garantem |
|------|-------------------|----------------|
| Fontes | `unique_combination_of_columns`, `accepted_values`, `accepted_range` | O dado bruto chega íntegro: sem versões duplicadas, meios de pagamento válidos, tarifa ≥ 0 (zero é válido) e pagamento > 0 |
| Staging | `relationships` | Todo pagamento tem uma tarifa cadastrada |
| `dim_tarifas` | `mutually_exclusive_ranges` (`gaps: not_allowed`) | As vigências de cada tarifa **não se sobrepõem e não têm buracos** |
| `dim_tarifas` | `unique` com `where: is_ultima_versao` | Cada tarifa tem exatamente uma última versão |
| `fct_pagamentos` | `equal_rowcount`, `unique`, `not_null` | O join não perde nem duplica pagamentos, e todos encontram uma versão |
| `snp_tarifas_atual` | `mutually_exclusive_ranges` | O histórico do snapshot também é contínuo |
| Teste singular | `assert_dia_da_troca_usa_tarifa_nova` | Pagamentos feitos no dia da troca recebem a tarifa **nova** |

**Unit tests** (testam a lógica com dados inventados, antes de criar a tabela):

- `dim_tarifas_calcula_vigencia_e_tipo_de_mudanca`: uma tarifa com 4 versões cobre
  todos os ramos do `case`, inclusive "zero depois de zero" (`sem_alteracao`).
- `fct_pagamentos_usa_tarifa_vigente_no_dia_da_troca`: três pagamentos em volta de
  uma troca (dia anterior, dia da troca e dia seguinte) provam o intervalo `[de, até)`.

### O erro de um caractere

Trocar `<` por `<=` no join da `fct_pagamentos` faz os pagamentos do dia da troca
encaixarem em **duas** versões. Quatro testes pegam o erro:

| Teste | Por que falha |
|-------|---------------|
| Unit test da `fct_pagamentos` | 4 linhas no lugar de 3 |
| `equal_rowcount` | A fato fica com mais linhas que o staging |
| `unique` em `id_pagamento` | Pagamentos duplicados |
| `assert_dia_da_troca_usa_tarifa_nova` | Uma das duplicatas tem a versão antiga |

---

## Como rodar

Pré-requisitos: [uv](https://docs.astral.sh/uv/) e Git. O uv instala o Python
e as dependências.

```bash
# 1. Clonar e instalar
git clone https://github.com/danielduartt/dbt-scd2-tarifas.git
cd dbt-scd2-tarifas
uv sync
uv run dbt deps

# 2. Gerar os dados fictícios
uv run python scripts/gerar_dados.py

# 3. Rodar tudo: testes das fontes, models, snapshot, unit tests e testes de dados
uv run dbt build

# 4. Abrir a documentação
uv run dbt docs generate
uv run dbt docs serve      # http://localhost:8080
```

Os comandos funcionam igual no Windows (PowerShell), no Linux e no macOS.

### Comandos úteis

| Comando | O que roda |
|---------|------------|
| `uv run dbt build --select +fct_pagamentos` | A fato e tudo de que ela depende |
| `uv run dbt test --select "test_type:unit"` | Só os unit tests |
| `uv run dbt test --select "source:raw"` | Só os testes das fontes |
| `uv run dbt build --exclude-resource-type unit_test` | Tudo, menos os unit tests (como em produção) |

---

## Demonstração do snapshot

O script tem um parâmetro `--data-ref` que gera a fonte `tarifas_atual` como ela
estaria em uma data. Rodando duas "fotos" com um snapshot entre elas, o projeto
simula um sistema que sobrescreve o valor:

```bash
# Foto de 1º de março + primeira carga
uv run python scripts/gerar_dados.py --data-ref 2026-03-01
uv run dbt snapshot

# Foto de 1º de maio + segunda carga
uv run python scripts/gerar_dados.py --data-ref 2026-05-01
uv run dbt snapshot
```

### Resultado: as duas limitações do snapshot

**1. O snapshot registra quando viu, não quando a tarifa mudou.**

| Norte / Alfa / pix  | Zerou em |
|---------------------|----------|
| `dim_tarifas`       | **2026-05-01** (data do contrato) |
| `snp_tarifas_atual` | **data e hora em que o `dbt snapshot` rodou** |

**2. O que muda entre duas execuções se perde para sempre.**

| Sul / Gama / débito automático | Versões |
|--------------------------------|---------|
| `dim_tarifas`                  | 1,10 → **1,30** → 1,00 |
| `snp_tarifas_atual`            | 1,10 → 1,00 |

A tarifa de 1,30 valeu de 20/03 a 01/05, entre as duas fotos. Como a fonte
sobrescreve, ela não pode ser recuperada. Por isso, a frequência do snapshot é
uma decisão de negócio.

**Atenção:** o snapshot não diferencia uma mudança real de uma recarga de dados
antigos. Se você gerar a foto de março de novo e rodar o snapshot, ele registra
que a tarifa "voltou". Para refazer a demonstração do zero, apague a tabela do
snapshot antes:

```bash
uv run python -c "import duckdb; duckdb.connect('tarifas.duckdb').execute('drop table if exists snp_tarifas_atual')"
```

---

## Decisões de projeto

- **Intervalo `[valido_de, valido_ate)`.** O fim é exclusivo, então o fim de uma
  versão é igual ao início da próxima, sem ambiguidade no dia da troca.
- **`9999-12-31` em vez de `NULL` na versão vigente.** O join e os filtros do BI
  ficam mais simples. No snapshot, isso é feito com `dbt_valid_to_current`.
- **`left join` na fato.** Um pagamento sem tarifa continua na tabela com valores
  nulos, e os testes apontam o problema, em vez de ele sumir em silêncio.
- **Duas chaves na dimensão.** `tarifa_key` identifica a tarifa; `tarifa_versao_key`
  identifica cada versão e é a chave que a fato guarda.
- **Snapshot lê a fonte direto, sem staging.** Se uma transformação anterior
  mudasse, o snapshot registraria mudanças que não aconteceram.
- **`strategy: check`.** A fonte não tem coluna de última atualização, então o
  snapshot compara o `valor_tarifa`.
- **Fontes em Parquet, e não seeds.** Seeds são para tabelas pequenas e estáveis;
  aqui os arquivos simulam sistemas de origem.
- **`profiles.yml` no repositório.** Ele não tem credenciais, só aponta para um
  arquivo local, e deixa o projeto reproduzível. Em um projeto com senhas, ele
  fica fora do Git.
- **`hard_deletes` não foi usado.** O DuckDB não está entre os adaptadores
  suportados; no Snowflake ou no Postgres, `hard_deletes: invalidate` fecharia
  as versões de tarifas removidas da fonte.

---

## Próximos passos

- [ ] CI com GitHub Actions rodando `dbt build` a cada push
- [ ] Publicar o `dbt docs` no GitHub Pages
- [ ] Materializar a `fct_pagamentos` como `incremental`
- [ ] Versão do projeto no Snowflake, com `hard_deletes`

---

## Stack

dbt-core 1.12 · dbt-duckdb 1.12 · dbt_utils 1.x · DuckDB · Python 3.12 · uv

## Autor

**Daniel Nunes Duarte**
[GitHub](https://github.com/danielduartt) · [LinkedIn](https://www.linkedin.com/in/daniel-duarte-101517289)