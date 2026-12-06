"""Perfil agregado de archivos conservados. No publica registros de fuente."""
import argparse
import csv
import hashlib
import json
from collections import Counter
from datetime import date
from pathlib import Path



def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def blank(fields):
    return not fields.strip()


def profile_csv(paths, key, keep=lambda row: True):
    missing = Counter()
    keys = Counter()
    rows = selected = 0
    headers = None
    first = last = None
    replica_ambiguity = Counter(hora_y_demora_cero=0)
    for path in paths:
        with path.open(encoding="utf-8-sig", newline="") as stream:
            reader = csv.DictReader(stream)
            if headers is None:
                headers = reader.fieldnames
            if headers != reader.fieldnames:
                raise ValueError("Encabezados incompatibles")
            for row in reader:
                rows += 1
                if not keep(row):
                    continue
                selected += 1
                for name in headers:
                    missing[name] += blank(row[name])
                normalized = tuple(row[name].strip().upper() for name in key)
                if all(normalized):
                    keys[normalized] += 1
                if "FlightDate" in row:
                    day = date.fromisoformat(row["FlightDate"])
                    first = min(first, day) if first else day
                    last = max(last, day) if last else day
                    if row["Cancelled"] == "0" and row["Diverted"] == "0":
                        replica_ambiguity["no_cancelado_no_desviado"] += 1
                        if row["ArrTime"] == "0" and row["ArrDelay"] == "0":
                            replica_ambiguity["hora_y_demora_cero"] += 1
                    for name in ("ArrTime", "ArrDelay", "CarrierDelay", "WeatherDelay",
                                 "NASDelay", "SecurityDelay", "LateAircraftDelay"):
                        replica_ambiguity[name + "_codificado_cero"] += row[name] == "0"
    result = dict(columnas=headers, filas_archivos=rows, filas_perfiladas=selected,
                  faltantes_por_columna=dict(missing), clave_perfil=key,
                  filas_con_clave_completa=sum(keys.values()),
                  grupos_repetidos=sum(n > 1 for n in keys.values()),
                  excedentes_clave=sum(n - 1 for n in keys.values()))
    if first is not None:
        result.update(desde=first.isoformat(), hasta=last.isoformat(),
                      diagnostico_ceros=dict(replica_ambiguity))
    return result


def profile_climate(path):
    lines = path.read_text(encoding="ascii").splitlines()
    lengths = Counter(map(len, lines))
    assert set(lengths) == {269}
    assert all(line[:11] == "USW00024127" for line in lines)
    monthly_keys = Counter(line[:21] for line in lines)
    parsed = Counter(no_convertible_fecha_valida=0)
    years = set()
    for line in lines:
        year, month = int(line[11:15]), int(line[15:17])
        years.add(year)
        for offset in range(21, 269, 8):
            day = (offset - 21) // 8 + 1
            try:
                date(year, month, day)
            except ValueError:
                parsed["posiciones_no_calendario"] += 1
                continue
            try:
                value = int(line[offset:offset + 5])
            except ValueError:
                parsed["no_convertible_fecha_valida"] += 1
                continue
            parsed["posiciones_fecha_valida"] += 1
            parsed["centinela_fecha_valida"] += value == -9999
            parsed["qflag_no_vacia_fecha_valida"] += line[offset + 6] != " "
    return dict(lineas=len(lines), sha256=digest(path), primer_anio=min(years),
                ultimo_anio=max(years), ancho_frecuencias=lengths,
                duplicados_clave_mes_elemento=sum(n - 1 for n in monthly_keys.values()),
                posiciones_31_por_linea=31*len(lines), diagnostico=dict(parsed))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--raiz", default=".", type=Path)
    args = parser.parse_args()
    root = args.raiz
    raw, processed = root / "data/raw", root / "data/processed"
    evidence = root / "docs/evidencias"
    inventory = json.loads((evidence / "fuentes-historia.json").read_text(encoding="utf-8-sig"))
    repo_flights = [processed / f"vuelos-{period}.csv" for period in inventory["periodos"]]
    verified_by_name = {r["archivo"]: r["sha256"] for r in inventory["fuentes"]}
    for path in [*repo_flights, raw / "airports.csv", raw / "runways.csv", raw / "USW00024127.dly"]:
        if digest(path) != verified_by_name[path.name]:
            raise ValueError(f"No coincide el SHA-256 de {path.name} con el manifiesto")
    flight_key = ["FlightDate", "Reporting_Airline", "Flight_Number_Reporting_Airline",
                  "OriginAirportID", "DestAirportID", "CRSDepTime"]
    territories = {"US", "PR", "VI", "GU", "AS", "MP"}
    airport_raw = raw / "airports.csv"
    runway_raw = raw / "runways.csv"
    metrics = {
        "replica_bts_alcance_SLC": profile_csv(repo_flights, flight_key),
        "ourairports_aeropuertos_original": profile_csv([airport_raw], ["id"]),
        "ourairports_aeropuertos_ambito_pais": profile_csv(
            [airport_raw], ["iata_code"], lambda row: row["iso_country"] in territories),
        "ourairports_aeropuertos_extracto": profile_csv([processed / "aeropuertos.csv"], ["iata_code"]),
        "ourairports_pistas_original": profile_csv([runway_raw], ["id"]),
        "ourairports_pistas_extracto": profile_csv([processed / "pistas.csv"], ["id"]),
        "noaa_original": profile_climate(raw / "USW00024127.dly"),
        "noaa_extracto": profile_climate(processed / "clima.dly")
    }
    for label,name in (
        ("ourairports_aeropuertos_extracto", "aeropuertos.csv"),
        ("ourairports_pistas_extracto", "pistas.csv"),
    ):
        metrics[label]["sha256"] = digest(processed / name)
    metrics["replica_bts_alcance_SLC"]["archivos_mensuales_verificados"] = len(repo_flights)
    (evidence / "perfil_archivos.json").write_text(
        json.dumps(metrics,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    for label, stats in metrics.items():
        print(label, stats.get("filas_perfiladas", stats.get("lineas")))


if __name__ == "__main__":
    main()
