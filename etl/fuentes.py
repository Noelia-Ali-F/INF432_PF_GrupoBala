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
    with path.open(encoding="utf-8-sig", newline="") as source, (OUT / "aeropuertos.csv").open("w", encoding="utf-8", newline="") as result:
        reader = csv.DictReader(source)
        writer = csv.DictWriter(result, fieldnames=AIRPORT)
        writer.writeheader()
        total = selected = 0
        for row in reader:
            total += 1
            if row["iso_country"] in {"US", "PR", "VI", "GU", "AS", "MP"} and row["iata_code"]:
                writer.writerow({key: row[key] for key in AIRPORT})
                selected += 1
        airports.update(columnas=reader.fieldnames, conservadas=AIRPORT, filas=total, alcance=selected)
    path, climate = download("USW00024127.dly", NOAA)
    lines = path.read_text(encoding="ascii").splitlines()
    if not lines or any(len(line) != 269 or line[:11] != "USW00024127" for line in lines):
        raise ValueError("No se reconoce el formato fijo de NOAA")
    selected = [line for line in lines if int(line[11:15]) >= 2019 and line[17:21] in {"PRCP", "SNOW", "SNWD", "TMAX", "TMIN", "AWND"}]
    (OUT / "clima.dly").write_text("\n".join(selected) + "\n", encoding="ascii")
    climate.update(formato="ASCII, ancho fijo de 269 caracteres", filas=len(lines), alcance=len(selected))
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
    columns = [
        f"trimRight(toString({name}), char(0)) AS {name}"
        if name in {"Origin", "Dest", "CancellationCode", "OriginState", "DestState"} else name
        for name in FLIGHT
    ]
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
            if None in row or None in row.values() or "SLC" not in (row["Origin"], row["Dest"]) or not start <= row["FlightDate"] < end:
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
