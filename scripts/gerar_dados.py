""" 
Uso:
    uv run python scripts/gerar_dados.py
    uv run python scripts/gerar_dados.py --data-ref 2026-05-01
"""
import argparse
from pathlib import Path
import duckdb

PASTA_DADOS = Path(__file__).resolve().parent.parent / "data"

TARIFAS_CONTRATO = [
    # Diminui duas vezes e depois zera
    ("Distribuidora Norte", "Banco Alfa", "pix", 0.80, "2026-01-01"),
    ("Distribuidora Norte", "Banco Alfa", "pix", 0.60, "2026-03-01"),
    ("Distribuidora Norte", "Banco Alfa", "pix", 0.00, "2026-05-01"),
    # Aumenta no meio do mês
    ("Distribuidora Norte", "Banco Alfa", "boleto", 2.50, "2026-01-01"),
    ("Distribuidora Norte", "Banco Alfa", "boleto", 2.90, "2026-04-15"),
    # Nunca muda
    ("Distribuidora Norte", "Banco Beta", "pix", 0.75, "2026-01-01"),
    # Diminui em junho
    ("Distribuidora Norte", "Banco Beta", "boleto", 2.40, "2026-01-01"),
    ("Distribuidora Norte", "Banco Beta", "boleto", 2.20, "2026-06-01"),
    # Diminui em fevereiro
    ("Distribuidora Sul", "Banco Alfa", "pix", 0.85, "2026-01-01"),
    ("Distribuidora Sul", "Banco Alfa", "pix", 0.70, "2026-02-10"),
    # Aumenta e depois diminui
    ("Distribuidora Sul", "Banco Gama", "debito_automatico", 1.10, "2026-01-01"),
    ("Distribuidora Sul", "Banco Gama", "debito_automatico", 1.30, "2026-03-20"),
    ("Distribuidora Sul", "Banco Gama", "debito_automatico", 1.00, "2026-05-01"),
    # Nunca muda
    ("Distribuidora Sul", "Banco Gama", "boleto", 2.60, "2026-01-01"),
]

def main() -> None:
    parser = argparse.ArgumentParser(description="Gera os dados fictícios do projeto.")
    parser.add_argument(
        "--data-ref",
        default="2026-03-01",
        help="Data da 'foto' da fonte tarifas_atual (formato AAAA-MM-DD).",
    )
    args = parser.parse_args()

    PASTA_DADOS.mkdir(exist_ok=True)

    con = duckdb.connect()               
    con.execute("set threads = 1")      
    con.execute("select setseed(0.42)")  

    # 1) Tarifas com vigência
    con.execute("""
        create table tarifas_contrato (
            empresa         varchar,
            banco           varchar,
            meio_pagamento  varchar,
            valor_tarifa    decimal(10, 2),
            data_inicio     date
        )
    """)
    con.executemany(
        "insert into tarifas_contrato values (?, ?, ?, ?, ?)", TARIFAS_CONTRATO
    )
    # 2) Pagamentos de jan a jun/2026: até 3 por dia para cada combinação.
    con.execute("""
        create table pagamentos as
        with chaves as (
            select distinct empresa, banco, meio_pagamento
            from tarifas_contrato
        ),
        dias as (
            select cast(dia as date) as dia
            from range(date '2026-01-01', date '2026-07-01', interval 1 day) t(dia)
        ),
        candidatos as (
            select
                c.empresa, c.banco, c.meio_pagamento, d.dia,
                random() as sorteio,
                random() as sorteio_valor
            from chaves c
            cross join dias d
            cross join range(3) r(n)
        )
        select
            row_number() over (
                order by dia, empresa, banco, meio_pagamento, sorteio
            )                                  as id_pagamento,
            empresa,
            banco,
            meio_pagamento,
            dia                                as data_pagamento,
            round(50 + sorteio_valor * 450, 2) as valor_pago
        from candidatos
        where sorteio < 0.6
           or dia in (select data_inicio from tarifas_contrato)
    """)
    # 3) Tarifas "atuais"
    con.execute(
        """
        create table tarifas_atual as
        select
            lower(empresa || '|' || banco || '|' || meio_pagamento) as id_tarifa,
            empresa,
            banco,
            meio_pagamento,
            valor_tarifa
        from tarifas_contrato
        where data_inicio <= cast(? as date)
        qualify row_number() over (
            partition by empresa, banco, meio_pagamento
            order by data_inicio desc
        ) = 1
        """,
        [args.data_ref],
    )
    # Exporta cada tabela para Parquet
    for tabela in ["tarifas_contrato", "pagamentos", "tarifas_atual"]:
        destino = (PASTA_DADOS / f"{tabela}.parquet").as_posix()
        con.execute(f"copy {tabela} to '{destino}' (format parquet)")
        qtd = con.execute(f"select count(*) from {tabela}").fetchone()[0]
        print(f"{tabela:<17} {qtd:>5} linhas -> {destino}")

    print(f"\ntarifas_atual gerada com a foto de {args.data_ref}")

if __name__ == "__main__":
    main()