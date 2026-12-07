# Mapeo de columnas · de las fuentes a Oro

La columna de origen identifica el contrato de la fuente y la de Bronce identifica el nombre físico conservado por el ETL. En vuelos, el origen analítico es el extracto mensual CSV de la réplica ClickHouse de BTS. El ZIP original de enero de 2022 se usó para contraste. La consulta conserva los `FixedString` tal como llegan; la eliminación de terminadores NUL ocurre en Plata. En OurAirports se utiliza una proyección de los CSV. En NOAA se conserva la línea completa de ancho fijo. Véanse `docs/evidencias/fuentes-historia.json` y `etl/fuentes.py` para la proyección y el alcance exactos.

## BTS Reporting Carrier On-Time Performance

| Origen BTS | Bronce `vuelo` | Plata `vuelo` | Regla de Plata | Consumo en Oro |
|---|---|---|---|---|
| FlightDate | FlightDate | fecha | `TRY_CONVERT(date, ..., 23)`; se excluye si no convierte. | `dim_fecha.fecha`, `fact_vuelo.fecha_key`, vigencia de aerolínea, prioridad de referencia aeroportuaria y ventana de clima. |
| Reporting_Airline | Reporting_Airline | aerolinea | `TRIM(NCHAR(0) FROM ...)`, mayúsculas y blanco a nulo; se excluye si queda nulo. | `dim_aerolinea.codigo` y `fact_vuelo.aerolinea_key` a fecha de vuelo. |
| DOT_ID_Reporting_Airline | DOT_ID_Reporting_Airline | aerolinea_dot | `TRY_CONVERT(int)`; se excluye si queda nulo. | `dim_aerolinea.dot_id` y detección SCD2. |
| IATA_CODE_Reporting_Airline | IATA_CODE_Reporting_Airline | aerolinea_iata | `TRIM`, mayúsculas y blanco a nulo. | `dim_aerolinea.iata` y detección SCD2. |
| Flight_Number_Reporting_Airline | Flight_Number_Reporting_Airline | numero | `TRIM` y blanco a nulo; se excluye si queda nulo. | `fact_vuelo.numero` (identificador degenerado). |
| OriginAirportID | OriginAirportID | origen_id | `TRY_CONVERT(int)`; debe ser positivo. | `dim_aeropuerto.dot_id` en rol origen, `fact_vuelo.origen_key`, `dim_ruta.origen_dot`. |
| Origin | Origin | origen | `TRIM(NCHAR(0) FROM ...)` y mayúsculas; código no vacío. | `dim_aeropuerto.iata`, `dim_ruta.origen`; cruce con OurAirports. |
| OriginCityName | OriginCityName | origen_ciudad | `TRIM`, conserva texto. | `dim_aeropuerto.ciudad` para el rol de origen y respaldo de `nombre` cuando la referencia no tiene nombre. |
| OriginState | OriginState | origen_estado | `TRIM` y mayúsculas. | `dim_aeropuerto.estado` para el rol de origen. |
| DestAirportID | DestAirportID | destino_id | `TRY_CONVERT(int)`; debe ser positivo. | `dim_aeropuerto.dot_id` en rol destino, `fact_vuelo.destino_key`, `dim_ruta.destino_dot`. |
| Dest | Dest | destino | `TRIM(NCHAR(0) FROM ...)` y mayúsculas; código no vacío. | `dim_aeropuerto.iata`, `dim_ruta.destino`; cruce con OurAirports. |
| DestCityName | DestCityName | destino_ciudad | `TRIM`, conserva texto. | `dim_aeropuerto.ciudad` para el rol de destino y respaldo de `nombre` cuando la referencia no tiene nombre. |
| DestState | DestState | destino_estado | `TRIM` y mayúsculas. | `dim_aeropuerto.estado` para el rol de destino. |
| CRSDepTime | CRSDepTime | salida | Blanco a nulo y `TRY_CONVERT(smallint)`; rango 0000–2400 con minutos 00–59. | `fact_vuelo.salida`, `fact_vuelo.hora_key`; 2400 se asigna a la hora 0 del día informado. |
| CRSArrTime | CRSArrTime | llegada_programada | Blanco a nulo y `TRY_CONVERT(smallint)`; se conserva como HHMM. | `fact_vuelo.llegada_programada`. |
| ArrTime | ArrTime | llegada_real (temporal) | Blanco a nulo y `TRY_CONVERT(smallint)`; sólo se usa al validar el retraso. | Sin columna física. Contribuye a decidir si `fact_vuelo.retraso` tiene un valor evaluable. |
| ArrDelay | ArrDelay | retraso | Blanco a nulo, decimal(10,2) y después smallint. Se usa si no hubo cancelación ni desvío, hay llegada real y se cumple `llegada_real <> 0 OR retraso <> 0`. | `fact_vuelo.retraso`, `vw_fact_vuelo.evaluable`, `vw_fact_vuelo.atrasado` y filtro de `fact_retraso_causa`. |
| Cancelled | Cancelled | cancelado | Blanco a nulo, decimal(3,2), int y, tras exigir 0 o 1, bit. | `dim_estado_vuelo.cancelado`, `fact_vuelo.estado_key`, elegibilidad de llegada y filtro/motivo de interrupción. |
| CancellationCode | CancellationCode | motivo | `TRIM(NCHAR(0) FROM ...)` y blanco a nulo. | En cancelados busca `dim_motivo_cancelacion.codigo`; `fact_interrupcion.motivo_key` queda en -1 sin coincidencia. |
| Diverted | Diverted | desviado | Blanco a nulo, decimal(3,2), int y, tras exigir 0 o 1, bit. | `dim_estado_vuelo.desviado`, `fact_vuelo.estado_key`, elegibilidad de llegada y presencia de interrupción. |
| Distance | Distance | distancia | Blanco a nulo, decimal(10,2) y después smallint; millas positivas. | `fact_vuelo.distancia` y `fact_vuelo.banda_key`. |
| CarrierDelay | CarrierDelay | causa_aerolinea | Blanco a nulo, decimal(10,2) y después smallint, en minutos. | Detalle del vuelo en `fact_retraso_causa.minutos`, causa 1 si aplica. |
| WeatherDelay | WeatherDelay | causa_clima | Blanco a nulo, decimal(10,2) y después smallint, en minutos. | Detalle del vuelo en `fact_retraso_causa.minutos`, causa 2 si aplica. |
| NASDelay | NASDelay | causa_nas | Blanco a nulo, decimal(10,2) y después smallint, en minutos. | Detalle del vuelo en `fact_retraso_causa.minutos`, causa 3 si aplica. |
| SecurityDelay | SecurityDelay | causa_seguridad | Blanco a nulo, decimal(10,2) y después smallint, en minutos. | Detalle del vuelo en `fact_retraso_causa.minutos`, causa 4 si aplica. |
| LateAircraftDelay | LateAircraftDelay | causa_rotacion | Blanco a nulo, decimal(10,2) y después smallint, en minutos. | Detalle del vuelo en `fact_retraso_causa.minutos`, causa 5 si aplica. |

El filtro de alcance exige origen o destino SLC. Plata registra una exclusión por clave/estado inválido y sólo deduplica filas válidas. Elige el primer `fila` por fecha, aerolínea, número, origen DOT, destino DOT y salida. En Oro, el detalle de causa requiere retraso de llegada evaluable ≥15 y minutos de la causa >0. Un vuelo cancelado o desviado genera como máximo una fila en `fact_interrupcion`. El catálogo del ZIP oficial contiene campos fuera de esta proyección. Sus encabezados quedan en `docs/evidencias/bts-original-2022-01.json`; no se cargan matrículas en Bronce.

## OurAirports · airports.csv

| Origen OurAirports | Bronce `aeropuerto` | Plata `aeropuerto` | Regla de Plata | Consumo en Oro |
|---|---|---|---|---|
| id | id | id | `TRY_CONVERT(int)` y positivo. | Validación de enlace con `silver.pista.aeropuerto_ref`; el identificador DOT de `dim_aeropuerto` procede de BTS. |
| ident | ident | — | Se conserva para contraste en Bronce. | Sin columna ni uso directo en Oro. |
| type | type | tipo | `TRIM`, almacena texto. | `dim_aeropuerto.tipo`. |
| name | name | nombre | `TRIM`, conserva texto Unicode. | `dim_aeropuerto.nombre`, con ciudad BTS de respaldo si falta la referencia. |
| latitude_deg | latitude_deg | lat | `TRY_CONVERT(decimal(9,6))`, grados decimales. | `dim_aeropuerto.lat`. |
| longitude_deg | longitude_deg | lon | `TRY_CONVERT(decimal(9,6))), grados decimales. | `dim_aeropuerto.lon`. |
| elevation_ft | elevation_ft | elevacion | `TRIM`, blanco a `NULL` y después `TRY_CONVERT(int)`, en pies. Las 56 ausencias se conservan como diagnóstico y no se imputan. | `dim_aeropuerto.elevacion`. |
| iso_country | iso_country | pais | Conserva código del extracto. | `dim_aeropuerto.pais`. |
| iso_region | iso_region | region | Conserva código del extracto. | `dim_aeropuerto.region`. |
| municipality | municipality | municipio | `TRIM`, conserva texto Unicode. | Se conserva en Plata; `dim_aeropuerto.ciudad` procede de BTS. |
| iata_code | iata_code | iata | `TRIM` y mayúsculas; longitud entre 1 y 5. | Clave de enlace para enriquecer `dim_aeropuerto`; valida referencia de pista de SLC. |

Antes de Bronce se seleccionan US, PR, VI, GU, AS y MP con IATA no vacío. Plata conserva el menor id numérico válido por IATA, con `fila` como desempate. En Oro, el aeropuerto está identificado por DOT y se toma la aparición BTS más reciente por fecha y ordinal antes del enlace por IATA. Los campos `continent`, `scheduled_service`, `icao_code`, `gps_code`, `local_code`, `home_link`, `wikipedia_link` y `keywords` del CSV original no se proyectan a Bronce.

## NOAA GHCN-Daily · USW00024127.dly

| Campo y posición ASCII (base 1) | Bronce `clima` | Plata `clima` | Regla de Plata | Consumo en Oro |
|---|---|---|---|---|
| ID de estación, 1–11 | linea | estacion | `LEFT(linea,11)`; la extracción verifica USW00024127. | `fact_clima_diario.estacion_key`, enlace con `dim_estacion_meteo.codigo`. |
| Año, 12–15 | linea | fecha | Junto con mes y número de posición diaria pasa a `TRY_CONVERT(date, AAAAMMDD, 112)`. | `fact_clima_diario.fecha_key`; sólo se incluyen fechas entre el mínimo y el máximo de los vuelos. |
| Mes, 16–17 | linea | fecha | Junto con año y número de posición diaria pasa a fecha. | `fact_clima_diario.fecha_key`. |
| Elemento, 18–21 | linea | elemento | `SUBSTRING(...,18,4)`; la extracción acota a PRCP, SNOW, SNWD, TMAX, TMIN y AWND. | Selección de la medida en `fact_clima_diario`. |
| Valor del día d, 22+8(d−1) a 26+8(d−1) | linea | valor | Convierte a entero, excluye -9999, fechas inválidas, QFLAG no vacío y línea de longitud anómala. Ante varias observaciones válidas, toma `MAX(valor)` por estación, fecha y elemento. | Pivot por estación y fecha. PRCP /10 a mm; SNOW y SNWD directos en mm; TMAX y TMIN /10 a °C; AWND /10 a m/s. |
| MFLAG del día d, 27+8(d−1) | linea | — | Conservado en la línea de Bronce. | No participa en la transformación. |
| QFLAG del día d, 28+8(d−1) | linea | — | Se exige espacio antes de considerar el valor. | Afecta elegibilidad, no persiste como atributo. |
| SFLAG del día d, 29+8(d−1) | linea | — | Conservado en la línea de Bronce. | No participa en la transformación. |

`d` va de 1 a 31. El día se deduce de la posición del bloque. `DATALENGTH(linea)=538` comprueba 269 caracteres ASCII conservados en NVARCHAR. La extracción mantiene los seis elementos desde 2019. La expansión y el pivot cambian de grano, por lo que sus conteos de fila requieren unidades distintas. Temperatura, viento y profundidad se interpretan como mediciones diarias no aditivas. Precipitación y nevada se pueden sumar para días y estación comparables, con cobertura explícita.

## OurAirports · runways.csv

| Origen OurAirports | Bronce `pista` | Plata `pista` | Regla de Plata | Consumo en Oro |
|---|---|---|---|---|
| id | id | id | `TRY_CONVERT(int)` y positivo; clave de deduplicación. | `dim_pista.ourairports_id`, `fact_inventario_pista.pista_key`. |
| airport_ref | airport_ref | aeropuerto_ref | `TRY_CONVERT(int)`; debe existir como `silver.aeropuerto.id` para IATA SLC. | Validación del enlace al aeropuerto; Oro resuelve `fact_inventario_pista.aeropuerto_key` por IATA SLC. |
| airport_ident | airport_ident | — | `TRIM` y mayúsculas; debe quedar KSLC. | Alcance del hecho, sin atributo físico directo en Plata u Oro. |
| length_ft | length_ft | largo_pies | `TRY_CONVERT(int)` y positivo, en pies. | `fact_inventario_pista.largo_pies`; cálculo de área aproximada en la vista. |
| width_ft | width_ft | ancho_pies | `TRY_CONVERT(int)` y positivo, en pies. | `fact_inventario_pista.ancho_pies`; cálculo de área aproximada en la vista. |
| surface | surface | superficie | `TRIM`, mayúsculas y blanco a nulo. | `dim_superficie_pista.codigo` y `fact_inventario_pista.superficie_key`; ASP se describe como Asfalto y CON como Concreto. |
| lighted | lighted | iluminada | Blanco a nulo y entero 0 o 1, luego bit. | `dim_estado_pista.iluminada`, `fact_inventario_pista.estado_pista_key`. |
| closed | closed | cerrada | Blanco a nulo y entero 0 o 1, luego bit. | `dim_estado_pista.cerrada`, `fact_inventario_pista.estado_pista_key`. |
| le_ident | le_ident | extremo_bajo | `TRIM`, mayúsculas y blanco a nulo; requerido. | `dim_pista.extremo_bajo`. |
| he_ident | he_ident | extremo_alto | `TRIM`, mayúsculas y blanco a nulo; opcional. | `dim_pista.extremo_alto`. |
| fecha_inventario del manifiesto | Metadato de lote | Parámetro de carga | Se toma de la fecha local de modificación del archivo de referencia al extraerlo. | `fact_inventario_pista.fecha_key`, fila por fecha y pista, y `etl.carga.fecha_inventario`. |

Las filas de otros aeropuertos no entran al extracto. Plata elige la primera fila válida por id y registra inválidas y duplicadas por separado. La proyección anterior a Bronce descarta `le_latitude_deg`, `le_longitude_deg`, `le_elevation_ft`, `le_heading_degT`, `le_displaced_threshold_ft`, `he_latitude_deg`, `he_longitude_deg`, `he_elevation_ft`, `he_heading_degT` y `he_displaced_threshold_ft`.

## Columnas técnicas y control

Cada tabla Bronce genera `fila` BIGINT IDENTITY, clave primaria del recambio. Los cuatro procedimientos Bronce insertan en orden de `ordinal` desde su tabla temporal de lote. En Plata, `vuelo.fila` conserva el ordinal y Oro lo usa como `fact_vuelo.vuelo_key`. El ordinal de Bronce identifica una fila dentro de una carga y puede reutilizarse en otra. Los rechazos combinan `run_id` y `fila`; una ejecución se registra en `etl.carga` al finalizar la etapa Bronce. Las PK y FK analíticas derivadas quedan en el diccionario. Las salidas de minería tienen orígenes en vistas de Oro y usan su propio UUID de ejecución.
