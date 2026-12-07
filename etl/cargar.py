"""Carga transaccional de Bronce, Plata y Oro en DW_INF432_Bala."""
import argparse
import csv
import hashlib
import json
import os
import sys
from itertools import batched, chain
from pathlib import Path

import pyodbc

ROOT = Path(os.environ.get("INF432_PROJECT_ROOT", str(Path(__file__).resolve().parents[1])))
EVIDENCE = ROOT / "docs" / "evidencias"


def connect():
    server = os.environ.get("INF432_SQL_SERVER", "lpc:.")
    database = os.environ.get("INF432_SQL_DATABASE", "DW_INF432_Bala")
    if server.lower() not in {"lpc:.", "lpc:localhost", "lpc:(local)"}:
        raise ValueError("Use la instancia local mediante memoria compartida.")
    return pyodbc.connect(
        f"DRIVER={{ODBC Driver 18 for SQL Server}};SERVER={server};UseFMTONLY=Yes;"
        f"DATABASE={database};Trusted_Connection=yes;TrustServerCertificate=yes;", timeout=10
    )


def csv_rows(paths):
    for path in paths:
        with path.open(encoding="utf-8-sig", newline="") as stream:
            yield from csv.DictReader(stream)


def rejection_rows(paths):
    fields = ("fuente", "archivo", "fila", "clave_negocio", "valor_original",
              "regla", "motivo", "clasificacion")
    for path in paths:
        if not path.exists():
            continue
        with path.open(encoding="utf-8-sig", newline="") as stream:
            for row in csv.DictReader(stream):
                yield tuple(row.get(field, "") for field in fields)


def load():
    manifest = json.loads((EVIDENCE / "fuentes-historia.json").read_text(encoding="utf-8"))
    processed = ROOT / "data" / "processed"
    flights = [row for row in manifest["fuentes"]
               if row["archivo"].startswith(("vuelos-", "bts-"))]
    paths = [processed / row.get("extracto", row["archivo"]) for row in flights]
    if len(paths) < 36:
        raise ValueError("Se requieren 36 archivos mensuales completos.")
    expected = sum(row["alcance"] for row in flights)
    for path, row in zip(paths, flights, strict=True):
        actual = hashlib.sha256(path.read_bytes()).hexdigest()
        if actual != row.get("sha256_extracto", row["sha256"]):
            raise ValueError(f"El extracto cambió: {path.name}")
    inventory = next(row for row in manifest["fuentes"] if row["archivo"] == "runways.csv")
    path = processed / "pistas.csv"
    if hashlib.sha256(path.read_bytes()).hexdigest() != inventory["sha256_extracto"]:
        raise ValueError("Cambió el extracto de pistas.")
    with connect() as db:
        cursor = db.cursor()
        cursor.execute("""
            SET XACT_ABORT ON;
            IF @@TRANCOUNT=0 BEGIN TRANSACTION;
            DECLARE @estado int;
            EXEC @estado=sys.sp_getapplock @Resource='INF432_ETL',@LockMode='Exclusive',
                @LockOwner='Transaction',@LockTimeout=10000;
            IF @estado<0 THROW 50002,'No se obtuvo el bloqueo ETL',1;
        """)
        cursor.execute("""
            CREATE TABLE #rechazo_fuente (
                ordinal bigint IDENTITY,
                fuente varchar(32), archivo nvarchar(260), fila bigint,
                clave_negocio nvarchar(200), valor_original nvarchar(4000),
                regla varchar(64), motivo nvarchar(500), clasificacion varchar(16)
            )
        """)
        rejection_files = [processed / "rechazos_aeropuertos.csv", processed / "rechazos_clima.csv"]
        bulk_rejections = db.cursor()
        bulk_rejections.fast_executemany = True
        bulk_rejections.setinputsizes([
            (pyodbc.SQL_VARCHAR, 32, 0), (pyodbc.SQL_WVARCHAR, 260, 0),
            (pyodbc.SQL_BIGINT, 8, 0), (pyodbc.SQL_WVARCHAR, 200, 0),
            (pyodbc.SQL_WVARCHAR, 4000, 0), (pyodbc.SQL_VARCHAR, 64, 0),
            (pyodbc.SQL_WVARCHAR, 500, 0), (pyodbc.SQL_VARCHAR, 16, 0),
        ])
        bulk_rejections.executemany(
            "INSERT #rechazo_fuente(fuente,archivo,fila,clave_negocio,valor_original,regla,motivo,clasificacion) VALUES (?,?,?,?,?,?,?,?)",
            rejection_rows(rejection_files),
        )
        climate = (processed / "clima.dly").read_text(encoding="ascii").splitlines()
        for table, rows in (
            ("vuelo", csv_rows(paths)),
            ("aeropuerto", csv_rows([processed / "aeropuertos.csv"])),
            ("clima", ({"linea": line} for line in climate)),
            ("pista", csv_rows([path])),
        ):
            print(f"Preparando Bronce: {table}", file=sys.stderr, flush=True)
            batches = batched(rows, 4000)
            first = next(batches)
            columns = list(first[0])
            quoted = ", ".join(f"[{column}]" for column in columns)
            lengths = [300 if column == "linea" else 200 for column in columns]
            ddl = ", ".join(f"[{column}] nvarchar({length})" for column, length in zip(columns, lengths))
            markers = ", ".join("?" for _ in columns)
            cursor.execute(f"CREATE TABLE #lote_{table} (ordinal bigint IDENTITY, {ddl})")
            bulk = db.cursor()
            bulk.fast_executemany = True
            bulk.setinputsizes([(pyodbc.SQL_WVARCHAR, length, 0) for length in lengths])
            sql = f"INSERT #lote_{table} ({quoted}) VALUES ({markers})"
            for batch in chain((first,), batches):
                bulk.executemany(sql, [tuple(row[column] for column in columns) for row in batch])
        print("Cargando Bronce, Plata y Oro", file=sys.stderr, flush=True)
        for key, value in (
            ("inf432_vuelos_esperados", expected),
            ("inf432_pistas_esperadas", inventory["alcance"]),
            ("inf432_fecha_inventario", inventory["fecha_inventario"]),
        ):
            cursor.execute("EXEC sys.sp_set_session_context @key=?,@value=?", key, value)
        report = cursor.execute((ROOT / "sql" / "ejecutar_todo.sql").read_text(encoding="utf-8-sig"))
        while report.description is None:
            if not report.nextset():
                raise RuntimeError("La carga no devolvió sus cifras de control.")
        result = dict(zip((col[0] for col in report.description), report.fetchone()))
    print(json.dumps(result, ensure_ascii=False, default=str), flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cargas", type=int, choices=[1, 2], default=1)
    for _ in range(parser.parse_args().cargas):
        load()
