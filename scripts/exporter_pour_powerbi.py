"""
Exporte les tables finales (schéma marts) en CSV, prêtes à être chargées dans Power BI.

Usage (après `dbt build`) : python scripts/exporter_pour_powerbi.py
Les fichiers sont écrits dans le dossier exports/.
"""
from pathlib import Path

import duckdb

RACINE = Path(__file__).resolve().parent.parent
SORTIE = RACINE / "exports"
SORTIE.mkdir(exist_ok=True)

con = duckdb.connect(str(RACINE / "credit_conso.duckdb"), read_only=True)
tables = [r[0] for r in con.sql(
    "select table_name from information_schema.tables where table_schema = 'marts' order by 1"
).fetchall()]

for table in tables:
    fichier = SORTIE / f"{table}.csv"
    con.sql(f"copy marts.{table} to '{fichier.as_posix()}' (header, delimiter ';')")
    print(f"{fichier.name} exporté")
