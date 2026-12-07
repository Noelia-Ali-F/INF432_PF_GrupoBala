"""Descarga, valida y extrae el alcance SLC sin modificar los valores."""
import argparse
import csv
import hashlib
import io
import json
import subprocess
from concurrent.futures import ThreadPoolExecutor
from datetime import date
from pathlib import Path
from zipfile import ZipFile, is_zipfile

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "data" / "raw"
OUT = ROOT / "data" / "processed"
BTS = "https://transtats.bts.gov/PREZIP/On_Time_Reporting_Carrier_On_Time_Performance_1987_present"
AIRPORTS = "https://davidmegginson.github.io/ourairports-data/airports.csv"
NOAA = "https://www.ncei.noaa.gov/pub/data/ghcn/daily/all/USW00024127.dly"
RUNWAYS = "https://davidmegginson.github.io/ourairports-data/runways.csv"
FLIGHT = """FlightDate Reporting_Airline DOT_ID_Reporting_Airline IATA_CODE_Reporting_Airline
Flight_Number_Reporting_Airline OriginAirportID Origin OriginCityName OriginState
DestAirportID Dest DestCityName DestState CRSDepTime CRSArrTime ArrTime ArrDelay Cancelled
CancellationCode Diverted Distance CarrierDelay WeatherDelay NASDelay SecurityDelay
LateAircraftDelay""".split()
AIRPORT = "id ident type name latitude_deg longitude_deg elevation_ft iso_country iso_region municipality iata_code".split()
RUNWAY = "id airport_ref airport_ident length_ft width_ft surface lighted closed le_ident he_ident".split()


def download(name, url):
    path = RAW / name
    if not path.exists() or (path.suffix == ".zip" and not is_zipfile(path)):
        temp = path.with_suffix(path.suffix + ".part")
        subprocess.run(["curl.exe", "-fLsS", "--retry", "2", "--max-time", "240", url, "-o", str(temp)], check=True)
        if path.suffix == ".zip" and not is_zipfile(temp):
            raise ValueError(f"ZIP inválido: {url}")
        temp.replace(path)
    return path, {
        "archivo": path.name, "url": url, "bytes": path.stat().st_size,
        "sha256": hashlib.file_digest(path.open("rb"), "sha256").hexdigest(),
    }


def flight_month(period):
    year, month = map(int, period.split("-"))
    path, info = download(f"bts-{period}.zip", f"{BTS}_{year}_{month}.zip")
    target = OUT / "directo" / f"vuelos-{period}.csv"
    target.parent.mkdir(exist_ok=True)
    with ZipFile(path) as archive:
        name, = (name for name in archive.namelist() if name.lower().endswith(".csv"))
        with archive.open(name) as binary, target.open("w", encoding="utf-8", newline="") as result:
            reader = csv.DictReader(io.TextIOWrapper(binary, encoding="utf-8-sig"))
            if not set(FLIGHT) <= set(reader.fieldnames or []):
                raise ValueError(f"Columnas BTS faltantes: {set(FLIGHT) - set(reader.fieldnames or [])}")
            writer = csv.DictWriter(result, fieldnames=FLIGHT)
            writer.writeheader()
            total = selected = 0
            for row in reader:
                total += 1
                if "SLC" in (row["Origin"], row["Dest"]):
                    writer.writerow({key: row[key] for key in FLIGHT})
                    selected += 1
            info.update(columnas=reader.fieldnames, conservadas=FLIGHT, filas=total, alcance=selected,
                        extracto=str(target.relative_to(OUT)), sha256_extracto=hashlib.sha256(target.read_bytes()).hexdigest())
    print(period, total, selected, flush=True)
    return info


def reference_data():
    path, airports = download("airports.csv", AIRPORTS)
    rejection_fields = ["fuente", "archivo", "fila", "clave_negocio", "valor_original",
                        "regla", "motivo", "clasificacion"]
    airport_rejections = []
    with path.open(encoding="utf-8-sig", newline="") as source, (OUT / "aeropuertos.csv").open("w", encoding="utf-8", newline="") as result:
        reader = csv.DictReader(source)
        writer = csv.DictWriter(result, fieldnames=AIRPORT)
        writer.writeheader()
        total = selected = 0
        seen_iata = set()
        for line, row in enumerate(reader, start=2):
            total += 1
            in_scope = row["iso_country"] in {"US", "PR", "VI", "GU", "AS", "MP"}
            iata = row["iata_code"].strip().upper()
            if not in_scope:
                airport_rejections.append({"fuente": "OurAirports", "archivo": path.name, "fila": line,
                    "clave_negocio": row["id"], "valor_original": row["iso_country"],
                    "regla": "pais_fuera_alcance", "motivo": "País fuera del alcance territorial definido",
                    "clasificacion": "alcance"})
            elif not iata:
                airport_rejections.append({"fuente": "OurAirports", "archivo": path.name, "fila": line,
                    "clave_negocio": row["id"], "valor_original": row["iata_code"],
                    "regla": "iata_ausente_fuera_alcance", "motivo": "Sin código IATA; no se incorpora al catálogo operativo",
                    "clasificacion": "alcance"})
            elif not row["id"].strip().isdigit() or int(row["id"]) <= 0:
                airport_rejections.append({"fuente": "OurAirports", "archivo": path.name, "fila": line,
                    "clave_negocio": row["id"], "valor_original": row["id"],
                    "regla": "clave_aeropuerto_invalida", "motivo": "Identificador no entero positivo",
                    "clasificacion": "calidad"})
            elif iata in seen_iata:
                airport_rejections.append({"fuente": "OurAirports", "archivo": path.name, "fila": line,
                    "clave_negocio": row["id"], "valor_original": iata,
                    "regla": "aeropuerto_duplicado", "motivo": "Código IATA repetido en el extracto",
                    "clasificacion": "calidad"})
            else:
                seen_iata.add(iata)
                writer.writerow({key: row[key] for key in AIRPORT})
                selected += 1
                if not row["elevation_ft"].strip():
                    airport_rejections.append({"fuente": "OurAirports", "archivo": path.name, "fila": line,
                        "clave_negocio": row["id"], "valor_original": row["elevation_ft"],
                        "regla": "elevacion_vacia", "motivo": "Atributo faltante conservado como diagnóstico; no se rechaza",
                        "clasificacion": "diagnostico"})
        airports.update(columnas=reader.fieldnames, conservadas=AIRPORT, filas=total, alcance=selected,
                        rechazos="rechazos_aeropuertos.csv")
    with (OUT / "rechazos_aeropuertos.csv").open("w", encoding="utf-8", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rejection_fields)
        writer.writeheader()
        writer.writerows(airport_rejections)
    path, climate = download("USW00024127.dly", NOAA)
    lines = path.read_text(encoding="ascii").splitlines()
    if not lines or any(len(line) != 269 or line[:11] != "USW00024127" for line in lines):
        raise ValueError("No se reconoce el formato fijo de NOAA")
    climate_rejections = []
    elements = {"PRCP", "SNOW", "SNWD", "TMAX", "TMIN", "AWND"}
    selected = []
    for line_number, line in enumerate(lines, start=1):
        year, month, element = int(line[11:15]), int(line[15:17]), line[17:21]
        if year < 2019 or element not in elements:
            climate_rejections.append({"fuente": "NOAA", "archivo": path.name, "fila": line_number,
                "clave_negocio": f"{line[:11]}-{year:04}-{month:02}-{element}", "valor_original": line,
                "regla": "linea_fuera_alcance", "motivo": "Año o elemento fuera de la ventana seleccionada",
                "clasificacion": "alcance"})
            continue
        selected.append(line)
        for day in range(1, 32):
            # NOAA usa posiciones base 1: valor 22–26, MFLAG 27,
            # QFLAG 28 y SFLAG 29. En Python el valor comienza en índice 21.
            offset = 21 + 8 * (day - 1)
            raw_value = line[offset:offset + 5]
            qflag = line[offset + 6:offset + 7]
            try:
                date(year, month, day)
                valid_date = True
            except ValueError:
                valid_date = False
                climate_rejections.append({"fuente": "NOAA", "archivo": path.name, "fila": line_number,
                    "clave_negocio": f"{line[:11]}-{year:04}-{month:02}-{day:02}-{element}", "valor_original": raw_value,
                    "regla": "relleno_calendario", "motivo": "Posición de día inexistente en el mes",
                    "clasificacion": "diagnostico"})
            if valid_date and qflag.strip():
                climate_rejections.append({"fuente": "NOAA", "archivo": path.name, "fila": line_number,
                    "clave_negocio": f"{line[:11]}-{year:04}-{month:02}-{day:02}-{element}", "valor_original": raw_value,
                    "regla": "qflag_no_vacia", "motivo": f"Indicador QFLAG={qflag}",
                    "clasificacion": "calidad"})
            elif valid_date and raw_value.strip() == "-9999":
                climate_rejections.append({"fuente": "NOAA", "archivo": path.name, "fila": line_number,
                    "clave_negocio": f"{line[:11]}-{year:04}-{month:02}-{day:02}-{element}", "valor_original": raw_value,
                    "regla": "valor_centinela", "motivo": "Valor NOAA -9999 sin observación",
                    "clasificacion": "calidad"})
    (OUT / "clima.dly").write_text("\n".join(selected) + "\n", encoding="ascii")
    with (OUT / "rechazos_clima.csv").open("w", encoding="utf-8", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=rejection_fields)
        writer.writeheader()
        writer.writerows(climate_rejections)
    climate.update(formato="ASCII, ancho fijo de 269 caracteres", filas=len(lines), alcance=len(selected),
                   rechazos="rechazos_clima.csv")
    return airports, climate, runway_inventory()


def runway_inventory():
    path, info = download("runways.csv", RUNWAYS)
    with path.open(encoding="utf-8-sig", newline="") as source:
        reader = csv.DictReader(source)
        rows = list(reader)
    inventory = [{key: row[key] for key in RUNWAY} for row in rows if row["airport_ident"] == "KSLC"]
    with (OUT / "pistas.csv").open("w", encoding="utf-8", newline="") as result:
        writer = csv.DictWriter(result, fieldnames=RUNWAY)
        writer.writeheader()
        writer.writerows(inventory)
    if not inventory:
        raise ValueError("No hay inventario para KSLC.")
    info.update(columnas=reader.fieldnames, conservadas=RUNWAY, filas=len(rows), alcance=len(inventory),
                fecha_inventario=date.fromtimestamp(path.stat().st_mtime).isoformat(),
                sha256_extracto=hashlib.sha256((OUT / "pistas.csv").read_bytes()).hexdigest())
    return info


def replica_month(period):
    year, month = map(int, period.split("-"))
    start = f"{period}-01"
    end = f"{year + (month == 12)}-{month % 12 + 1:02}-01"
    # La consulta conserva los FixedString tal como los entrega la réplica.
    # La eliminación de terminadores NUL se realiza en Plata, no en Bronce.
    columns = FLIGHT
    query = (f"SELECT {', '.join(columns)} FROM ontime WHERE FlightDate >= '{start}' "
             f"AND FlightDate < '{end}' AND (Origin='SLC' OR Dest='SLC') FORMAT CSVWithNames")
    endpoint = "https://play.clickhouse.com/?user=play"
    path = OUT / f"vuelos-{period}.csv"
    temp = path.with_suffix(".part")
    subprocess.run(["curl.exe", "-fLsS", "--retry", "2", "--max-time", "120", "--get",
                    endpoint, "--data-urlencode", f"query={query}", "-o", str(temp)], check=True)
    with temp.open(encoding="utf-8", newline="") as source:
        reader = csv.DictReader(source)
        if reader.fieldnames != FLIGHT:
            raise ValueError(f"Esquema inesperado: {reader.fieldnames}")
        count = 0
        for row in reader:
            if (None in row or None in row.values()
                    or "SLC" not in (row["Origin"].rstrip("\x00"), row["Dest"].rstrip("\x00"))
                    or not start <= row["FlightDate"] < end):
                raise ValueError(f"Extracto incompleto o fuera de alcance: {period}")
            count += 1
    if count < 5000:
        raise ValueError(f"Volumen insuficiente: {period}: {count}")
    temp.replace(path)
    print(period, count, flush=True)
    return {"archivo": path.name, "url": endpoint, "consulta": query, "columnas": FLIGHT,
            "alcance": count, "bytes": path.stat().st_size,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--hasta", default="2024-12")
    parser.add_argument("--muestra", action="store_true")
    parser.add_argument("--replica", action="store_true")
    args = parser.parse_args()
    RAW.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    periods = [f"{year}-{month:02}" for year in range(2022, int(args.hasta[:4]) + 1)
               for month in range(1, 13) if f"{year}-{month:02}" <= args.hasta]
    if args.muestra:
        periods = periods[:1]
    if args.replica:
        periods = [f"{year}-{month:02}" for year in range(2019, 2023)
                   for month in range(1, 13) if "2019-04" <= f"{year}-{month:02}" <= "2022-03"]
        if args.muestra:
            periods = periods[:1]
    with ThreadPoolExecutor(max_workers=8) as pool:
        refs = pool.submit(reference_data)
        flights = list(pool.map(replica_month if args.replica else flight_month, periods))
    manifest = {"periodos": periods, "fuentes": [*flights, *refs.result()]}
    label = "muestra" if args.muestra else "historia"
    (ROOT / "docs" / "evidencias" / f"fuentes-{label}.json").write_text(
        json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")


if __name__ == "__main__":
    main()
