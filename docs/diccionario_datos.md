# Diccionario y matriz de bus implementados

| Proceso y grano | Dimensiones |
|---|---|
| fact_vuelo · vuelo programado, fecha × operador × número × aeropuerto DOT origen × aeropuerto DOT destino × hora programada | Fecha, hora, aerolínea, aeropuerto (dos roles), ruta, estado, banda de distancia |
| fact_retraso_causa · vuelo × causa positiva de llegada tardía | Causa y dimensiones del vuelo mediante vuelo_key |
| fact_interrupcion · vuelo cancelado o desviado | Motivo de cancelación y dimensiones del vuelo mediante vuelo_key |
| fact_clima_diario · estación × día | Fecha, estación |

## Dimensiones

| Tabla | Identidad de negocio y atributos | Regla de cambio |
|---|---|---|
| dim_fecha | fecha DATE, semana lunes DATE, mes inicio DATE, anio SMALLINT | Calendario generado, clave sustituta INT |
| dim_hora | hora local programada TINYINT | 0–23; 2400 se asigna a hora 0 del registro BTS |
| dim_aerolinea | código de operador BTS VARCHAR(12), DOT INT, IATA VARCHAR(8), vigencia DATE | SCD2 por cambio observado de DOT o IATA, hasta exclusiva |
| dim_aeropuerto | DOT ID INT, IATA, nombre, ciudad, estado, país, región, tipo, latitud/longitud DECIMAL y elevación en pies | SCD1. Atributos BTS y referencia OurAirports por IATA |
| dim_ruta | par dirigido de aeropuertos DOT y códigos IATA | Inserción por clave natural dupla |
| dim_estado_vuelo | flags BIT cancelado y desviado, nombre | Cuatro combinaciones; estática |
| dim_banda_distancia | umbrales 1–499, 500–999, 1000–1499 y 1500+ millas | Estática |
| dim_causa_retraso | cinco códigos derivados de las columnas BTS de atribución | Estática |
| dim_motivo_cancelacion | BTS A–D, nombre | Estática |
| dim_estacion_meteo | ID de estación GHCN CHAR(11), IATA asociado | Estática, estación del aeropuerto SLC |

Todas las dimensiones tienen una clave INT, miembro desconocido -1 y FK desde el hecho o detalle correspondiente. El catálogo en sql/03_gold contiene tipos y nulabilidad exactos. El identificador de vuelo BIGINT referencia el ordinal de Bronce de la carga; las predicciones de minería se identifican por clave de negocio y ejecución, y no dependen de ese ordinal.

## Medidas y reglas

- fact_vuelo: distancia en millas, retraso firmado en minutos y hora programada en HHMM. El retraso es nulo cuando no se puede evaluar. Puntualidad exige retraso menor a 15 minutos. Llegadas anticipadas conservan su signo.
- fact_retraso_causa: minutos positivos por causa; solo vuelos con retraso evaluable de 15 minutos o más. La suma por vuelo se interpreta como minutos asignados por BTS.
- fact_interrupcion: una fila por evento de interrupción. El tipo de evento está en el vuelo; solo las cancelaciones tienen motivo conocido.
- fact_clima_diario: PRCP y nevada en mm, profundidad en mm, temperaturas en °C y viento en m/s. PRCP, temperaturas y viento de NOAA vienen en décimas; nieve y profundidad, en mm. Temperatura, profundidad y viento no se suman. Fechas con valores ausentes permanecen con nulos. Fecha operativa BTS aproximada por fecha del vuelo; no implica exposición meteorológica del tramo completo.
- modelo_run, modelo_metrica, pronostico, riesgo_vuelo y segmento_ruta: resultados físicos persistentes. Cada registro se asocia al run_id; el ETL operativo no los elimina.
## Inventario de infraestructuras

| Proceso y grano | Dimensiones |
|---|---|
| fact_inventario_pista · fecha de captura × instalación registrada por OurAirports | Fecha, aeropuerto, pista, superficie de pista y estado de pista |

| Dimensión | Clave natural, atributos y vigencia |
|---|---|
| dim_pista | ID de registro de OurAirports y designadores de extremos, actualizados SCD1. Los registros sin segundo extremo se presentan aparte como helisuperficies en este extracto. |
| dim_superficie_pista | Código de material de OurAirports y descripción (ASP asfalto, CON concreto); inserción por código. |
| dim_estado_pista | Indicadores de iluminación y cierre publicado; dimensión combinada de cuatro estados. |

La clave del hecho tiene unicidad por fecha de captura e instalación. Conserva largo y ancho publicados en pies. El producto es un área rectangular aproximada y solo es sumable dentro de una fecha de inventario. No se arrastra ninguna medida actual al histórico de vuelos. La fecha de captura procede del archivo descargado y el identificador airport_ref valida el enlace de KSLC con silver.aeropuerto y de allí, por SLC, con la dimensión conformada de aeropuerto.

## Relaciones físicas de la constelación

```mermaid
erDiagram
  dim_fecha ||--o{ fact_vuelo : fecha_programada
  dim_hora ||--o{ fact_vuelo : hora_salida
  dim_aerolinea ||--o{ fact_vuelo : operadora_vigente
  dim_aeropuerto ||--o{ fact_vuelo : origen
  dim_aeropuerto ||--o{ fact_vuelo : destino
  dim_ruta ||--o{ fact_vuelo : ruta_dirigida
  dim_estado_vuelo ||--o{ fact_vuelo : estado
  dim_banda_distancia ||--o{ fact_vuelo : banda
  fact_vuelo ||--o{ fact_retraso_causa : vuelo
  dim_causa_retraso ||--o{ fact_retraso_causa : causa
  fact_vuelo ||--o| fact_interrupcion : vuelo
  dim_motivo_cancelacion ||--o{ fact_interrupcion : motivo
  dim_fecha ||--o{ fact_clima_diario : observacion
  dim_estacion_meteo ||--o{ fact_clima_diario : estacion
  dim_fecha ||--o{ fact_inventario_pista : fecha_captura
  dim_aeropuerto ||--o{ fact_inventario_pista : aeropuerto
  dim_pista ||--o{ fact_inventario_pista : instalacion
  dim_superficie_pista ||--o{ fact_inventario_pista : material
  dim_estado_pista ||--o{ fact_inventario_pista : iluminacion_y_cierre
```

## Catálogo de columnas y claves

El extracto SQL evidencias/catalogo-columnas-oro.csv enumera tabla, columna, tipo y longitud o precisión cuando corresponde, nulabilidad, IDENTITY, PK y FK de las tablas físicas de Oro. evidencias/indices-oro.csv registra índices y columnas clave o incluidas. evidencias/tamano-tablas-sql.csv registra el tamaño y filas en la instancia auditada. IX_vuelo_ruta_fecha apoya filtros por ruta y fecha con estado y retraso incluidos. IX_inventario_aeropuerto apoya el alcance por aeropuerto y fecha de captura. UX_aerolinea_actual garantiza una versión activa por código. El mapeo campo a campo desde los orígenes se desarrolla en docs/mapeo_columnas.md.

## Inventario dimensional consolidado

| Dimensión | Clave de negocio | Clave sustituta INT | Atributos | Tratamiento de cambio | Miembro desconocido | Origen |
|---|---|---|---|---|---|---|
| dim_fecha | fecha | fecha_key IDENTITY | Fecha, lunes de semana, primer día del mes, año | Calendario generado, inserción de fechas faltantes | -1, fecha centinela 1900-01-01 y resto nulo | Rango de silver.vuelo.fecha y parámetro del inventario. |
| dim_hora | hora 0–23 | hora_key asignada | Hora programada local | Catálogo fijo de horas | -1, hora nula | Calendario 0–23; enlace desde silver.vuelo.salida. |
| dim_aerolinea | codigo; codigo + desde identifica versión | aerolinea_key IDENTITY | Código BTS, DOT, IATA y rango de vigencia | SCD2 al detectar cambio posterior de DOT o IATA | -1, código ?, desde 1900-01-01 y resto nulo | silver.vuelo.aerolinea, aerolinea_dot, aerolinea_iata y fecha. |
| dim_aeropuerto | dot_id | aeropuerto_key IDENTITY | IATA, nombre, ciudad, estado, país, región, tipo, coordenadas y elevación | SCD1, actualización por DOT | -1, DOT -1, IATA ?, nombre Desconocido y resto nulo | Extremo BTS más reciente de silver.vuelo y enlace a silver.aeropuerto por IATA. |
| dim_ruta | origen_dot + destino_dot | ruta_key IDENTITY | DOT e IATA de los dos extremos | Inserta pares nuevos y conserva los existentes | -1, ambos DOT -1 y ambos IATA ? | silver.vuelo en roles de origen y destino. |
| dim_estado_vuelo | cancelado + desviado | estado_key asignada | Indicadores y nombre de estado | Catálogo fijo de combinaciones | -1, indicadores nulos, nombre Desconocido | Catálogo derivado de silver.vuelo.cancelado y desviado. |
| dim_banda_distancia | Intervalo de millas | banda_key asignada | Nombre del intervalo | Catálogo fijo con umbrales en el ETL | -1, nombre Desconocida | Regla sobre silver.vuelo.distancia. |
| dim_causa_retraso | Categoría BTS de atribución | causa_key asignada | Nombre de causa | Catálogo fijo | -1, nombre Desconocida | Las cinco columnas de causa de silver.vuelo. |
| dim_motivo_cancelacion | codigo A–D | motivo_key asignada | Código BTS y nombre | Catálogo fijo | -1, código nulo, nombre Desconocido | Catálogo BTS, enlace con silver.vuelo.motivo para cancelados. |
| dim_estacion_meteo | codigo de estación NOAA | estacion_key asignada | Código de estación e IATA asociado | Catálogo fijo | -1, código e IATA nulos | USW00024127 en silver.clima.estacion, con SLC como asignación registrada. |
| dim_pista | ourairports_id | pista_key IDENTITY | Identificador OurAirports y designadores de extremos | SCD1, actualización por id | -1, ID -1 y extremos nulos | silver.pista.id, extremo_bajo y extremo_alto. |
| dim_superficie_pista | codigo de superficie | superficie_key IDENTITY | Código y descripción de material | Inserta códigos nuevos y conserva los existentes | -1, código ?, descripción Desconocida | silver.pista.superficie y regla de etiquetas. |
| dim_estado_pista | iluminada + cerrada | estado_pista_key asignada | Indicadores de iluminación y cierre publicado | Catálogo fijo de combinaciones | -1, indicadores nulos | Catálogo derivado de silver.pista.iluminada y cerrada. |

## Diccionario físico por tabla y columna

Las menciones a `mineria/comun.py` describen el productor de los resultados de Oro. El módulo y los notebooks están en el ZIP de evidencias y corresponden al siguiente aporte de Alexander.

Tipos y nulabilidad cotejados por SELECT con el catálogo de DW_INF432_Bala. El detalle de entrada y descartes por fuente está en docs/mapeo_columnas.md. **Sí** indica que el esquema permite NULL.

### bronze.aeropuerto

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fila | BIGINT | No | Ordinal del lote y PK | IDENTITY | La inserción sigue el ordinal de la tabla temporal. Se reinicia al truncar Bronce. |
| id | NVARCHAR(200) | Sí | Identificador de registro OurAirports | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| ident | NVARCHAR(200) | Sí | Identificador público del aeropuerto | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| type | NVARCHAR(200) | Sí | Tipo de aeropuerto | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| name | NVARCHAR(200) | Sí | Nombre de aeropuerto | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| latitude_deg | NVARCHAR(200) | Sí | Latitud en grados | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| longitude_deg | NVARCHAR(200) | Sí | Longitud en grados | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| elevation_ft | NVARCHAR(200) | Sí | Elevación en pies | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| iso_country | NVARCHAR(200) | Sí | Código de país | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| iso_region | NVARCHAR(200) | Sí | Código de región | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| municipality | NVARCHAR(200) | Sí | Municipio publicado | OurAirports airports.csv | Conserva el texto del extracto de alcance. |
| iata_code | NVARCHAR(200) | Sí | Código IATA | OurAirports airports.csv | Conserva el texto del extracto de alcance. |

### bronze.clima

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fila | BIGINT | No | Ordinal del lote y PK | IDENTITY | La inserción sigue el ordinal de la tabla temporal. Se reinicia al truncar Bronce. |
| linea | NVARCHAR(300) | Sí | Línea de ancho fijo que representa un mes y un elemento de una estación | NOAA GHCN-Daily | Conserva el texto del extracto de alcance. |

### bronze.pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fila | BIGINT | No | Ordinal del lote y PK | IDENTITY | La inserción sigue el ordinal de la tabla temporal. Se reinicia al truncar Bronce. |
| id | NVARCHAR(200) | Sí | Identificador de registro OurAirports | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| airport_ref | NVARCHAR(200) | Sí | ID OurAirports del aeropuerto asociado | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| airport_ident | NVARCHAR(200) | Sí | Identificador público del aeropuerto asociado | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| length_ft | NVARCHAR(200) | Sí | Longitud en pies | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| width_ft | NVARCHAR(200) | Sí | Anchura en pies | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| surface | NVARCHAR(200) | Sí | Código de material de la superficie | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| lighted | NVARCHAR(200) | Sí | Indicador de iluminación | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| closed | NVARCHAR(200) | Sí | Indicador de cierre publicado | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| le_ident | NVARCHAR(200) | Sí | Designador de extremo bajo | OurAirports runways.csv | Conserva el texto del extracto de alcance. |
| he_ident | NVARCHAR(200) | Sí | Designador de extremo alto | OurAirports runways.csv | Conserva el texto del extracto de alcance. |

### bronze.vuelo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fila | BIGINT | No | Ordinal del lote y PK | IDENTITY | La inserción sigue el ordinal de la tabla temporal. Se reinicia al truncar Bronce. |
| FlightDate | NVARCHAR(200) | Sí | Fecha de vuelo | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Reporting_Airline | NVARCHAR(200) | Sí | Código reportante | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| DOT_ID_Reporting_Airline | NVARCHAR(200) | Sí | ID DOT del operador | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| IATA_CODE_Reporting_Airline | NVARCHAR(200) | Sí | Código IATA del operador | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Flight_Number_Reporting_Airline | NVARCHAR(200) | Sí | Número de vuelo | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| OriginAirportID | NVARCHAR(200) | Sí | ID DOT origen | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Origin | NVARCHAR(200) | Sí | Código de origen | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| OriginCityName | NVARCHAR(200) | Sí | Ciudad de origen | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| OriginState | NVARCHAR(200) | Sí | Estado de origen | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| DestAirportID | NVARCHAR(200) | Sí | ID DOT destino | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Dest | NVARCHAR(200) | Sí | Código de destino | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| DestCityName | NVARCHAR(200) | Sí | Ciudad de destino | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| DestState | NVARCHAR(200) | Sí | Estado de destino | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| CRSDepTime | NVARCHAR(200) | Sí | Salida programada local | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| CRSArrTime | NVARCHAR(200) | Sí | Llegada programada local | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| ArrTime | NVARCHAR(200) | Sí | Llegada real local | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| ArrDelay | NVARCHAR(200) | Sí | Retraso firmado de llegada (minutos) | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Cancelled | NVARCHAR(200) | Sí | Indicador de cancelación | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| CancellationCode | NVARCHAR(200) | Sí | Motivo de cancelación | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Diverted | NVARCHAR(200) | Sí | Indicador de desvío | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| Distance | NVARCHAR(200) | Sí | Distancia en millas | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| CarrierDelay | NVARCHAR(200) | Sí | Minutos atribuibles a aerolínea | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| WeatherDelay | NVARCHAR(200) | Sí | Minutos atribuibles a meteorología | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| NASDelay | NVARCHAR(200) | Sí | Minutos atribuibles a NAS | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| SecurityDelay | NVARCHAR(200) | Sí | Minutos atribuibles a seguridad | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |
| LateAircraftDelay | NVARCHAR(200) | Sí | Minutos atribuibles a rotación tardía | BTS On-Time por ClickHouse | Conserva el texto del extracto de alcance. |

### silver.aeropuerto

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| iata | VARCHAR(5) | No | Código IATA | bronze.aeropuerto.iata_code | `TRIM` y mayúsculas; longitud entre 1 y 5. |
| id | INT | No | Identificador de registro OurAirports | bronze.aeropuerto.id | `TRY_CONVERT(int)` y positivo. |
| nombre | NVARCHAR(200) | Sí | Nombre de aeropuerto | bronze.aeropuerto.name | `TRIM`, conserva texto Unicode. |
| tipo | VARCHAR(25) | Sí | Tipo de aeropuerto | bronze.aeropuerto.type | `TRIM`, almacena texto. |
| pais | VARCHAR(3) | Sí | Código de país | bronze.aeropuerto.iso_country | Conserva código del extracto. |
| region | VARCHAR(12) | Sí | Código de región | bronze.aeropuerto.iso_region | Conserva código del extracto. |
| municipio | NVARCHAR(150) | Sí | Municipio publicado | bronze.aeropuerto.municipality | `TRIM`, conserva texto Unicode. |
| lat | DECIMAL(9,6) | Sí | Latitud en grados | bronze.aeropuerto.latitude_deg | `TRY_CONVERT(decimal(9,6))`, grados decimales. |
| lon | DECIMAL(9,6) | Sí | Longitud en grados | bronze.aeropuerto.longitude_deg | `TRY_CONVERT(decimal(9,6))), grados decimales. |
| elevacion | INT | Sí | Elevación en pies | bronze.aeropuerto.elevation_ft | `TRIM`, blanco a `NULL` y `TRY_CONVERT(int)`; las 56 ausencias se conservan como diagnóstico. |

### silver.clima

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| estacion | CHAR(11) | No | Código de estación | bronze.clima.linea | `LEFT(linea,11)`; la extracción verifica USW00024127. |
| fecha | DATE | No | Fecha de la observación diaria | bronze.clima.linea | Junto con mes y número de posición diaria pasa a `TRY_CONVERT(date, AAAAMMDD, 112)`. |
| elemento | CHAR(4) | No | Variable diaria GHCN | bronze.clima.linea | `SUBSTRING(...,18,4)`; la extracción acota a PRCP, SNOW, SNWD, TMAX, TMIN y AWND. |
| valor | INT | No | Lectura entera en escala original | bronze.clima.linea | Convierte a entero, excluye -9999, fechas inválidas, QFLAG no vacío y línea de longitud anómala. Ante varias observaciones válidas, toma `MAX(valor)` por estación, fecha y elemento. |

### silver.pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| id | INT | No | Identificador de registro OurAirports | bronze.pista.id | `TRY_CONVERT(int)` y positivo; clave de deduplicación. |
| aeropuerto_ref | INT | No | ID OurAirports del aeropuerto asociado | bronze.pista.airport_ref | `TRY_CONVERT(int)`; debe existir como `silver.aeropuerto.id` para IATA SLC. |
| largo_pies | INT | No | Longitud en pies | bronze.pista.length_ft | `TRY_CONVERT(int)` y positivo, en pies. |
| ancho_pies | INT | No | Anchura en pies | bronze.pista.width_ft | `TRY_CONVERT(int)` y positivo, en pies. |
| superficie | VARCHAR(32) | Sí | Código de material de la superficie | bronze.pista.surface | `TRIM`, mayúsculas y blanco a nulo. |
| iluminada | BIT | No | Indicador de iluminación | bronze.pista.lighted | Blanco a nulo y entero 0 o 1, luego bit. |
| cerrada | BIT | No | Indicador de cierre publicado | bronze.pista.closed | Blanco a nulo y entero 0 o 1, luego bit. |
| extremo_bajo | VARCHAR(8) | No | Designador de extremo bajo | bronze.pista.le_ident | `TRIM`, mayúsculas y blanco a nulo; requerido. |
| extremo_alto | VARCHAR(8) | Sí | Designador de extremo alto | bronze.pista.he_ident | `TRIM`, mayúsculas y blanco a nulo; opcional. |

### silver.vuelo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fila | BIGINT | No | PK del vuelo tipado | bronze.vuelo.fila | Conserva el ordinal del registro aceptado. |
| fecha | DATE | No | Fecha de vuelo | bronze.vuelo.FlightDate | `TRY_CONVERT(date, ..., 23)`; se excluye si no convierte. |
| aerolinea | VARCHAR(12) | No | Código reportante | bronze.vuelo.Reporting_Airline | `TRIM`, mayúsculas y blanco a nulo; se excluye si queda nulo. |
| aerolinea_dot | INT | No | ID DOT del operador | bronze.vuelo.DOT_ID_Reporting_Airline | `TRY_CONVERT(int)`; se excluye si queda nulo. |
| aerolinea_iata | VARCHAR(8) | Sí | Código IATA del operador | bronze.vuelo.IATA_CODE_Reporting_Airline | `TRIM`, mayúsculas y blanco a nulo. |
| numero | VARCHAR(12) | No | Número de vuelo | bronze.vuelo.Flight_Number_Reporting_Airline | `TRIM` y blanco a nulo; se excluye si queda nulo. |
| origen_id | INT | No | ID DOT origen | bronze.vuelo.OriginAirportID | `TRY_CONVERT(int)`; debe ser positivo. |
| origen | VARCHAR(5) | No | Código de origen | bronze.vuelo.Origin | `TRIM` y mayúsculas; código no vacío. |
| origen_ciudad | NVARCHAR(100) | Sí | Ciudad de origen | bronze.vuelo.OriginCityName | `TRIM`, conserva texto. |
| origen_estado | VARCHAR(5) | Sí | Estado de origen | bronze.vuelo.OriginState | `TRIM` y mayúsculas. |
| destino_id | INT | No | ID DOT destino | bronze.vuelo.DestAirportID | `TRY_CONVERT(int)`; debe ser positivo. |
| destino | VARCHAR(5) | No | Código de destino | bronze.vuelo.Dest | `TRIM` y mayúsculas; código no vacío. |
| destino_ciudad | NVARCHAR(100) | Sí | Ciudad de destino | bronze.vuelo.DestCityName | `TRIM`, conserva texto. |
| destino_estado | VARCHAR(5) | Sí | Estado de destino | bronze.vuelo.DestState | `TRIM` y mayúsculas. |
| salida | SMALLINT | No | Salida programada local | bronze.vuelo.CRSDepTime | Blanco a nulo y `TRY_CONVERT(smallint)`; rango 0000–2400 con minutos 00–59. |
| llegada_programada | SMALLINT | Sí | Llegada programada local | bronze.vuelo.CRSArrTime | Blanco a nulo y `TRY_CONVERT(smallint)`; se conserva como HHMM. |
| retraso | SMALLINT | Sí | Retraso firmado de llegada (minutos) | bronze.vuelo.ArrDelay | Blanco a nulo, decimal(10,2) y después smallint. Se usa si no hubo cancelación ni desvío, hay llegada real y se cumple `llegada_real <> 0 OR retraso <> 0`. |
| cancelado | BIT | No | Indicador de cancelación | bronze.vuelo.Cancelled | Blanco a nulo, decimal(3,2), int y, tras exigir 0 o 1, bit. |
| desviado | BIT | No | Indicador de desvío | bronze.vuelo.Diverted | Blanco a nulo, decimal(3,2), int y, tras exigir 0 o 1, bit. |
| motivo | VARCHAR(1) | Sí | Motivo de cancelación | bronze.vuelo.CancellationCode | `TRIM` y blanco a nulo. |
| distancia | SMALLINT | No | Distancia en millas | bronze.vuelo.Distance | Blanco a nulo, decimal(10,2) y después smallint; millas positivas. |
| causa_aerolinea | SMALLINT | Sí | Minutos atribuibles a aerolínea | bronze.vuelo.CarrierDelay | Blanco a nulo, decimal(10,2) y después smallint, en minutos. |
| causa_clima | SMALLINT | Sí | Minutos atribuibles a meteorología | bronze.vuelo.WeatherDelay | Blanco a nulo, decimal(10,2) y después smallint, en minutos. |
| causa_nas | SMALLINT | Sí | Minutos atribuibles a NAS | bronze.vuelo.NASDelay | Blanco a nulo, decimal(10,2) y después smallint, en minutos. |
| causa_seguridad | SMALLINT | Sí | Minutos atribuibles a seguridad | bronze.vuelo.SecurityDelay | Blanco a nulo, decimal(10,2) y después smallint, en minutos. |
| causa_rotacion | SMALLINT | Sí | Minutos atribuibles a rotación tardía | bronze.vuelo.LateAircraftDelay | Blanco a nulo, decimal(10,2) y después smallint, en minutos. |

### gold.dim_aerolinea

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| aerolinea_key | INT | No | Clave sustituta y PK | IDENTITY | Se conserva al recargar para la misma versión. |
| codigo | VARCHAR(12) | No | Código reportante BTS | silver.vuelo.aerolinea | Clave natural. Único junto con desde. Índice único filtrado para la versión abierta. |
| dot_id | INT | Sí | Identificador federal de aerolínea | silver.vuelo.aerolinea_dot | Mínimo observado por operador y fecha para detectar cambios. |
| iata | VARCHAR(8) | Sí | Código IATA del operador | silver.vuelo.aerolinea_iata | Mínimo observado por operador y fecha para detectar cambios. |
| desde | DATE | No | Inicio de vigencia inclusivo | silver.vuelo.fecha | Primera observación o fecha de cambio posterior. |
| hasta | DATE | Sí | Fin de vigencia exclusivo | Fecha de cambio SCD2 | NULL indica versión abierta. |

### gold.dim_aeropuerto

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| aeropuerto_key | INT | No | Clave sustituta y PK | IDENTITY | Permanece fija al actualizar por DOT mediante SCD1. |
| dot_id | INT | No | Identificador DOT del aeropuerto | silver.vuelo.origen_id / destino_id | Clave de negocio única. |
| iata | VARCHAR(5) | Sí | Código BTS del aeropuerto | silver.vuelo.origen / destino | Se toma del extremo visto más recientemente por fecha y fila. |
| nombre | NVARCHAR(200) | Sí | Nombre de referencia o ciudad cuando falta el nombre | silver.aeropuerto.nombre y silver.vuelo.origen_ciudad / destino_ciudad | COALESCE sobre referencia por IATA y ciudad BTS. |
| ciudad | NVARCHAR(100) | Sí | Ciudad BTS del aeropuerto | silver.vuelo.origen_ciudad / destino_ciudad | Último extremo observado por DOT. |
| estado | VARCHAR(5) | Sí | Código de estado BTS | silver.vuelo.origen_estado / destino_estado | Último extremo observado por DOT. |
| pais | VARCHAR(3) | Sí | Código de país | silver.aeropuerto.pais | Cruce por IATA. |
| region | VARCHAR(12) | Sí | Código de región | silver.aeropuerto.region | Cruce por IATA. |
| tipo | VARCHAR(25) | Sí | Categoría de aeropuerto | silver.aeropuerto.tipo | Cruce por IATA. |
| lat | DECIMAL(9,6) | Sí | Latitud en grados decimales | silver.aeropuerto.lat | Cruce por IATA. |
| lon | DECIMAL(9,6) | Sí | Longitud en grados decimales | silver.aeropuerto.lon | Cruce por IATA. |
| elevacion | INT | Sí | Elevación en pies | silver.aeropuerto.elevacion | Cruce por IATA. |

### gold.dim_banda_distancia

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| banda_key | INT | No | Clave de catálogo y PK | Catálogo SQL | 1, 2, 3 y 4 para los intervalos; -1 para desconocido. |
| nombre | VARCHAR(20) | Sí | Etiqueta de intervalo de distancia | Catálogo SQL | 1–499, 500–999, 1000–1499 y 1500 o más millas. |

### gold.dim_causa_retraso

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| causa_key | INT | No | Clave de catálogo y PK | Catálogo SQL | Códigos 1–5 por el orden del detalle de causas; -1 para desconocido. |
| nombre | VARCHAR(30) | Sí | Nombre de la atribución BTS | Catálogo SQL | Aerolínea, meteorología, NAS, seguridad o rotación de aeronave. |

### gold.dim_estacion_meteo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| estacion_key | INT | No | Clave de catálogo y PK | Catálogo SQL | 1 para la estación seleccionada; -1 para desconocido. |
| codigo | CHAR(11) | Sí | Identificador de la estación | silver.clima.estacion y semilla SQL | USW00024127; se usa para enlazar el clima. |
| aeropuerto_iata | VARCHAR(5) | Sí | IATA de aeropuerto asociado | Semilla SQL | SLC. |

### gold.dim_estado_pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| estado_pista_key | INT | No | Clave de combinación y PK | Catálogo SQL | 1 + iluminada + 2 × cerrada. -1 para desconocido. |
| iluminada | BIT | Sí | Indicador de luces publicadas | Catálogo de flags de silver.pista | Bit 0/1 de la combinación. |
| cerrada | BIT | Sí | Indicador de cierre publicado | Catálogo de flags de silver.pista | Bit 0/1 de la combinación. No certifica disponibilidad actual. |

### gold.dim_estado_vuelo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| estado_key | INT | No | Clave de combinación y PK | Catálogo SQL | 1 + cancelado + 2 × desviado. -1 para desconocido. |
| cancelado | BIT | Sí | Indicador de cancelación | Catálogo de flags de silver.vuelo | Bit 0/1 de la combinación. |
| desviado | BIT | Sí | Indicador de desvío | Catálogo de flags de silver.vuelo | Bit 0/1 de la combinación. |
| nombre | NVARCHAR(40) | Sí | Etiqueta de la combinación | Catálogo SQL | Operado, cancelado, desviado o cancelado y desviado. |

### gold.dim_fecha

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fecha_key | INT | No | Clave sustituta y PK | IDENTITY | Se preserva al ampliar el calendario. |
| fecha | DATE | No | Día calendario único | Rango de vuelos y fecha del inventario | Genera días desde el 1 de enero del primer año de vuelo hasta el fin del siguiente año del último vuelo. Se extiende al fin del año del inventario si la fecha de éste supera el límite. |
| semana | DATE | Sí | Lunes de la semana | dim_fecha.fecha | Resta residuo del número de días respecto del lunes 1900-01-01. |
| mes | DATE | Sí | Primer día del mes | dim_fecha.fecha | DATEFROMPARTS(año, mes, 1). |
| anio | SMALLINT | Sí | Año calendario | dim_fecha.fecha | YEAR(fecha). |

### gold.dim_hora

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| hora_key | INT | No | Clave sustituta de catálogo y PK | Calendario fijo | Hora + 1 para 0–23, -1 para desconocido. |
| hora | TINYINT | Sí | Hora local programada | Calendario fijo | Entero 0–23, consultado desde hora programada de salida. |

### gold.dim_motivo_cancelacion

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| motivo_key | INT | No | Clave de catálogo y PK | Catálogo BTS | A–D se asignan a 1–4; -1 para desconocido o no aplicable. |
| codigo | VARCHAR(1) | Sí | Código BTS de cancelación | Semilla SQL | A, B, C o D. |
| nombre | VARCHAR(30) | Sí | Etiqueta del motivo | Semilla SQL | Aerolínea, meteorología, NAS y seguridad, respectivamente. |

### gold.dim_pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| pista_key | INT | No | Clave sustituta y PK | IDENTITY | Se mantiene al actualizar los extremos por id. |
| ourairports_id | INT | No | Identificador de instalación | silver.pista.id | Clave de negocio única. |
| extremo_bajo | VARCHAR(8) | Sí | Designador de extremo bajo | silver.pista.extremo_bajo | Atributo SCD1. |
| extremo_alto | VARCHAR(8) | Sí | Designador de extremo alto | silver.pista.extremo_alto | Atributo SCD1 y opcional. |

### gold.dim_ruta

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| ruta_key | INT | No | Clave sustituta y PK | IDENTITY | Se asigna a cada par DOT nuevo. |
| origen_dot | INT | No | DOT de aeropuerto origen | silver.vuelo.origen_id | Parte de la clave natural dirigida. |
| destino_dot | INT | No | DOT de aeropuerto destino | silver.vuelo.destino_id | Parte de la clave natural dirigida. |
| origen | VARCHAR(5) | Sí | Código BTS de origen | silver.vuelo.origen | MIN por par DOT al insertar. |
| destino | VARCHAR(5) | Sí | Código BTS de destino | silver.vuelo.destino | MIN por par DOT al insertar. |

### gold.dim_superficie_pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| superficie_key | INT | No | Clave sustituta y PK | IDENTITY | Se asigna al insertar un código nuevo. |
| codigo | VARCHAR(32) | No | Código de material | silver.pista.superficie | Clave de negocio única. NULL se resuelve con desconocido al relacionar el hecho. |
| descripcion | NVARCHAR(80) | Sí | Etiqueta de material | silver.pista.superficie | ASP → Asfalto, CON → Concreto, otros conservan su código. |

### gold.fact_clima_diario

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fecha_key | INT | No | Componente PK y FK a dim_fecha | silver.clima.fecha | Enlace exacto al calendario; grano estación y día. |
| estacion_key | INT | No | Componente PK y FK a dim_estacion_meteo | silver.clima.estacion | Enlace por código de estación. |
| precipitacion_mm | DECIMAL(8,1) | Sí | Precipitación diaria (mm) | silver.clima.valor para PRCP | Dividir por 10 y pivotear; NULL sin observación. |
| nieve_mm | INT | Sí | Nieve caída en el día (mm) | silver.clima.valor para SNOW | Pivotear sin cambiar escala; NULL sin observación. |
| profundidad_nieve_mm | INT | Sí | Profundidad de nieve (mm) | silver.clima.valor para SNWD | Pivotear sin cambiar escala; medida no aditiva. |
| temperatura_max_c | DECIMAL(8,1) | Sí | Temperatura máxima diaria (°C) | silver.clima.valor para TMAX | Dividir por 10 y pivotear; medida no aditiva. |
| temperatura_min_c | DECIMAL(8,1) | Sí | Temperatura mínima diaria (°C) | silver.clima.valor para TMIN | Dividir por 10 y pivotear; medida no aditiva. |
| viento_ms | DECIMAL(8,1) | Sí | Velocidad media diaria de viento (m/s) | silver.clima.valor para AWND | Dividir por 10 y pivotear; medida no aditiva. |

### gold.fact_interrupcion

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| vuelo_key | BIGINT | No | PK y FK a fact_vuelo | silver.vuelo.fila | Una fila cuando existe cancelación o desvío. |
| motivo_key | INT | No | FK a dim_motivo_cancelacion | silver.vuelo.motivo y cancelado | Enlace por A–D sólo en cancelados; -1 si no corresponde o falta código. |

### gold.fact_inventario_pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| fecha_key | INT | No | Componente PK y FK a dim_fecha | fecha de inventario del manifiesto | Identifica la instantánea exacta; se recarga únicamente su fecha. |
| pista_key | INT | No | Componente PK y FK a dim_pista | silver.pista.id | Enlace por identificador OurAirports. |
| aeropuerto_key | INT | No | FK a dim_aeropuerto | silver.pista.aeropuerto_ref validado para SLC | En Oro se selecciona la clave más alta con IATA SLC; -1 sin coincidencia. |
| superficie_key | INT | No | FK a dim_superficie_pista | silver.pista.superficie | Enlace por código; -1 si falta. |
| estado_pista_key | INT | No | FK a dim_estado_pista | silver.pista.iluminada y cerrada | 1 + iluminada + 2 × cerrada. |
| largo_pies | INT | No | Longitud publicada (pies) | silver.pista.largo_pies | Mayor que cero. |
| ancho_pies | INT | No | Anchura publicada (pies) | silver.pista.ancho_pies | Mayor que cero. |

### gold.fact_retraso_causa

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| vuelo_key | BIGINT | No | Componente PK y FK a fact_vuelo | silver.vuelo.fila | Sólo en llegadas con retraso evaluable ≥15 minutos. |
| causa_key | INT | No | Componente PK y FK a dim_causa_retraso | Columnas de cinco causas de silver.vuelo | CROSS APPLY de códigos 1–5 sobre los minutos. |
| minutos | SMALLINT | No | Minutos atribuidos a esa causa | silver.vuelo.causa_aerolinea, causa_clima, causa_nas, causa_seguridad o causa_rotacion | Se incluye cuando es positivo. |

### gold.fact_vuelo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| vuelo_key | BIGINT | No | PK del hecho | silver.vuelo.fila | Identificador interno del recambio; no se usa como identificador permanente de minería. |
| fecha_key | INT | No | FK a dim_fecha | silver.vuelo.fecha | Enlace exacto de fecha. |
| hora_key | INT | No | FK a dim_hora | silver.vuelo.salida | 2400 → clave 1; otras horas, división entera por 100 + 1. |
| aerolinea_key | INT | No | FK a dim_aerolinea | silver.vuelo.aerolinea y fecha | Vigencia desde inclusiva y hasta exclusiva. -1 si no coincide. |
| origen_key | INT | No | FK a dim_aeropuerto en rol de origen | silver.vuelo.origen_id | Busca el DOT origen; -1 si no coincide. |
| destino_key | INT | No | FK a dim_aeropuerto en rol de destino | silver.vuelo.destino_id | Busca el DOT destino; -1 si no coincide. |
| ruta_key | INT | No | FK a dim_ruta | silver.vuelo.origen_id y destino_id | Busca el par dirigido; -1 si no coincide. |
| estado_key | INT | No | FK a dim_estado_vuelo | silver.vuelo.cancelado y desviado | 1 + cancelado + 2 × desviado. |
| banda_key | INT | No | FK a dim_banda_distancia | silver.vuelo.distancia | Claves 1, 2 o 3 para <500, <1000 o <1500; 4 para el resto. |
| numero | VARCHAR(12) | No | Número de vuelo, identificador degenerado | silver.vuelo.numero | Conserva texto. |
| salida | SMALLINT | No | Hora local programada de salida (HHMM) | silver.vuelo.salida | Parte del grano junto con fecha, aerolínea, número y extremos. |
| llegada_programada | SMALLINT | Sí | Hora local programada de llegada (HHMM) | silver.vuelo.llegada_programada | Conserva valor tipado o nulo. |
| retraso | SMALLINT | Sí | Minutos firmados de retraso de llegada | silver.vuelo.retraso | NULL cuando el resultado no es evaluable. Un valor negativo indica llegada anticipada. |
| distancia | SMALLINT | No | Distancia de vuelo en millas | silver.vuelo.distancia | Positiva y aditiva sobre vuelos. |

### gold.modelo_metrica

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | CHAR(36) | No | Componente PK y FK a modelo_run | mineria/comun.py | Relaciona la métrica con el ajuste que la generó. |
| nombre | VARCHAR(80) | No | Nombre de métrica y componente PK | Notebook respectivo | Único dentro de la corrida. |
| valor | FLOAT | No | Valor numérico de la métrica | Evaluación del notebook respectivo | La utilidad de persistencia admite valores numéricos finitos. |

### gold.modelo_run

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | CHAR(36) | No | UUID de ejecución y PK | Notebook mediante mineria/comun.py | UUID4 nuevo por ejecución, transmitido a sus resultados. |
| modelo | VARCHAR(24) | No | Identificador del modelo | Notebook mediante mineria/comun.py | Prophet, ARIMA, Referencia, Arbol o KMeans. |
| creado | DATETIME2(7) | No | Fecha y hora UTC de persistencia | SYSUTCDATETIME() | Se asigna en el INSERT de control. |
| configuracion | NVARCHAR(MAX) | No | Configuración JSON de la corrida | Parámetros y cortes del notebook | Serializada por mineria/comun.py. |

### gold.pronostico

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | CHAR(36) | No | Componente PK y FK a modelo_run | mineria/comun.py | Prophet, ARIMA o referencia. |
| etapa | VARCHAR(8) | No | Etapa y componente PK | Notebooks de serie temporal | prueba o futuro. |
| fecha | DATE | No | Lunes de predicción y componente PK | gold.vw_serie_semanal o fechas futuras del notebook | Fechas comparables entre los tres métodos. |
| observado | FLOAT | Sí | Vuelos programados observados | gold.vw_serie_semanal.y | NULL en futuro. |
| estimado | FLOAT | No | Pronóstico puntual de vuelos programados | Resultado de Prophet, ARIMA o referencia | Estimación real almacenada en FLOAT. |
| inferior | FLOAT | Sí | Extremo inferior del intervalo 95 % | Resultado de Prophet o ARIMA | NULL en el modelo de referencia. |
| superior | FLOAT | Sí | Extremo superior del intervalo 95 % | Resultado de Prophet o ARIMA | NULL en el modelo de referencia. |

### gold.riesgo_vuelo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | CHAR(36) | No | Componente PK y FK a modelo_run | Notebook 03 | Vincula la predicción con el ajuste. |
| fecha | DATE | No | Fecha de vuelo y componente PK | gold.vw_arbol.fecha | Identificador de la fila retrospectiva. |
| aerolinea | VARCHAR(12) | No | Operador reportante y componente PK | gold.vw_arbol.aerolinea | Se conserva como código de negocio. |
| numero | VARCHAR(12) | No | Número de vuelo y componente PK | gold.vw_arbol.numero | Identificador de la fila retrospectiva. |
| origen | VARCHAR(5) | No | Código de origen y componente PK | gold.vw_arbol.origen | Se conserva como código de negocio. |
| destino | VARCHAR(5) | No | Código de destino y componente PK | gold.vw_arbol.destino | Se conserva como código de negocio. |
| salida | SMALLINT | No | Salida programada y componente PK | gold.vw_arbol.salida | Hora HHMM, parte de la clave del vuelo. |
| observado | BIT | No | Etiqueta verdadera de atraso | gold.vw_arbol.atrasado | 1 cuando retraso ≥15 minutos en el conjunto evaluable. |
| predicho | BIT | No | Clase pronosticada | Árbol de decisión, notebook 03 | Resultado binario del clasificador. |
| probabilidad | FLOAT | No | Puntuación para la clase positiva | Árbol de decisión, notebook 03 | Puntuación predictiva, sin calibración operativa garantizada. |

### gold.segmento_ruta

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | CHAR(36) | No | Componente PK y FK a modelo_run | Notebook 04 | Vincula la asignación con su ajuste. |
| ruta_key | INT | No | Componente PK y FK a dim_ruta | gold.vw_rutas.ruta_key | Ruta dirigida. |
| cluster | INT | No | Etiqueta numérica del grupo | k-means, notebook 04 | Etiqueta interna de la corrida. |
| vuelos | INT | No | Cantidad de vuelos de la ruta | gold.vw_rutas.vuelos | Volumen de la ruta. |
| tasa_atraso | FLOAT | No | Fracción de llegadas evaluables atrasadas | gold.vw_rutas.tasa_atraso | Proporción, sin multiplicar por 100. |
| tasa_cancelacion | FLOAT | No | Fracción de vuelos cancelados | gold.vw_rutas.tasa_cancelacion | Proporción respecto de vuelos programados. |
| retraso_promedio | FLOAT | No | Retraso firmado promedio (minutos) | gold.vw_rutas.retraso_promedio | Promedio de llegadas evaluables. |
| distancia | FLOAT | No | Distancia media (millas) | gold.vw_rutas.distancia | Promedio por ruta. |

### etl.carga

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | BIGINT | No | Identificador de control y PK | IDENTITY | Se genera por ejecución. Se conserva como historial. |
| inicio | DATETIME2(7) | No | Marca UTC inicial del control | SYSUTCDATETIME() | Se genera tras completar las inserciones Bronce. |
| fin | DATETIME2(7) | Sí | Marca UTC final del control | SYSUTCDATETIME() | Se registra después de cargar Plata y Oro, dentro de la transacción. |
| vuelos_bronze | INT | Sí | Vuelos del lote en Bronce | bronze.vuelo | COUNT(*). |
| vuelos_silver | INT | Sí | Vuelos aceptados en Plata | silver.vuelo | COUNT(*). |
| rechazados | INT | Sí | Exclusiones de vuelos por regla | etl.rechazo | COUNT(*) del run_id, incluye duplicados. |
| rechazos_fuente | INT | Sí | Rechazos de calidad de fuentes | etl.rechazo_fuente | COUNT(*) del run_id con clasificación `calidad`. |
| exclusiones_alcance | INT | Sí | Filas fuera del alcance definido | etl.rechazo_fuente | COUNT(*) del run_id con clasificación `alcance`. |
| diagnosticos_fuente | INT | Sí | Faltantes o posiciones de formato diagnosticadas | etl.rechazo_fuente | COUNT(*) del run_id con clasificación `diagnostico`; no implica descarte. |
| vuelos_gold | INT | Sí | Vuelos de Oro | gold.fact_vuelo | COUNT(*). |
| aeropuertos_bronze | INT | Sí | Filas del catálogo extractado | bronze.aeropuerto | COUNT(*). |
| clima_bronze | INT | Sí | Líneas mensuales por estación y elemento | bronze.clima | COUNT(*). |
| clima_silver | INT | Sí | Observaciones diarias tipadas | silver.clima | COUNT(*). |
| clima_gold | INT | Sí | Filas de estación por día del alcance de vuelos | gold.fact_clima_diario | COUNT(*). |
| fecha_inventario | DATE | Sí | Fecha de captura del catálogo de pistas | Manifiesto de extracción | Parámetro de sesión de la carga. |
| pistas_bronze | INT | Sí | Filas de inventario en Bronce | bronze.pista | COUNT(*). |
| pistas_silver | INT | Sí | Filas de inventario aceptadas | silver.pista | COUNT(*). |
| pistas_rechazadas | INT | Sí | Filas de inventario excluidas | etl.rechazo_pista | COUNT(*) del run_id, incluye duplicados. |
| pistas_gold | INT | Sí | Filas de inventario para la fecha capturada | gold.vw_inventario_pista | COUNT(*) con filtro por fecha de inventario. |

### etl.rechazo

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | BIGINT | No | Componente PK y FK a etl.carga | etl.carga.run_id | Identifica la ejecución de la regla. |
| fila | BIGINT | No | Ordinal Bronce y componente PK | bronze.vuelo.fila | Trazabilidad en el lote; no hay FK a una tabla de recambio. |
| regla | VARCHAR(64) | No | Motivo de exclusión | silver.usp_cargar | clave_o_estado_invalido o vuelo_duplicado. |

### etl.rechazo_pista

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| run_id | BIGINT | No | Componente PK y FK a etl.carga | etl.carga.run_id | Identifica la ejecución de la regla. |
| fila | BIGINT | No | Ordinal Bronce y componente PK | bronze.pista.fila | Trazabilidad en el lote; no hay FK a una tabla de recambio. |
| regla | VARCHAR(64) | No | Motivo de exclusión | silver.usp_pistas | clave_o_geometria_invalida o pista_duplicada. |

### etl.rechazo_fuente

| Columna | Tipo SQL | Nulo | Descripción | Origen inmediato | Regla o uso |
|---|---|---|---|---|---|
| rechazo_fuente_id | BIGINT | No | Identificador técnico | IDENTITY | PK de la evidencia de perfilado. |
| run_id | BIGINT | No | Ejecución de carga | etl.carga.run_id | FK de control. |
| fuente | VARCHAR(32) | No | OurAirports o NOAA | `etl.cargar.py` | Procedencia del registro. |
| archivo | NVARCHAR(260) | No | Archivo de origen | Manifiesto | Trazabilidad del extracto. |
| fila | BIGINT | No | Línea del archivo | Perfilador Python | Posición de la observación. |
| clave_negocio | NVARCHAR(200) | Sí | Clave contextual de la regla | Perfilador Python | Estación/fecha, ID o código. |
| valor_original | NVARCHAR(4000) | Sí | Valor que motivó la regla | Perfilador Python | No se corrige ni se publica como dato Oro. |
| regla | VARCHAR(64) | No | Regla aplicada | Perfilador Python | Alcance, calidad o diagnóstico. |
| motivo | NVARCHAR(500) | No | Explicación legible | Perfilador Python | Auditoría y conciliación. |
| clasificacion | VARCHAR(16) | No | `calidad`, `alcance` o `diagnostico` | Perfilador Python | Separa descarte de alcance y faltante diagnóstico. |
| procesado | DATETIME2(7) | No | Fecha de persistencia | SYSUTCDATETIME() | Evidencia de inserción. |

## Vistas de consumo de Oro

Las columnas heredadas conservan la definición de la tabla o vista indicada. Las calculadas siguen las reglas registradas a continuación.

| Vista | Columnas heredadas o proyectadas | Columnas derivadas y condiciones |
|---|---|---|
| gold.vw_fact_vuelo | Todas las de fact_vuelo; fecha, semana y mes de dim_fecha; cancelado y desviado de dim_estado_vuelo. | evaluable INT indica retraso no nulo. atrasado INT vale 1 cuando retraso ≥15. Para tasas de puntualidad se utiliza sólo la población evaluable. |
| gold.vw_serie_semanal | ds DATE procede de vw_fact_vuelo.semana, el lunes de la semana. | y BIGINT cuenta vuelos programados de semanas con siete fechas de operación distintas. |
| gold.vw_arbol | fecha, numero, salida, llegada_programada, distancia, cancelado, desviado, evaluable y atrasado de vw_fact_vuelo. aerolinea de dim_aerolinea.codigo; origen y destino de dim_ruta. | El notebook selecciona predictores permitidos al planificar; la vista también contiene variables de etiqueta y exclusión. |
| gold.vw_rutas | ruta_key, origen y destino definen el grupo de fact_vuelo y dim_ruta. | vuelos BIGINT cuenta programados. evaluables INT suma evaluable. tasa_atraso FLOAT es atrasados/evaluables; queda nula sin evaluables. tasa_cancelacion FLOAT promedia el indicador de cancelación sobre vuelos. retraso_promedio FLOAT promedia minutos evaluables. distancia FLOAT promedia millas. |
| gold.vw_clima_operacion | fecha de dim_fecha y todas las columnas de fact_clima_diario. | vuelos BIGINT y cancelados INT provienen de agregados operativos por fecha. minutos_atribuidos BIGINT suma minutos de causa meteorológica por fecha y vale 0 si no hay detalle. La vista une los agregados diarios con clima antes de consumir. |
| gold.vw_inventario_pista | Todas las columnas de fact_inventario_pista; fecha de dim_fecha; iata de dim_aeropuerto; extremo_bajo y extremo_alto de dim_pista; superficie de dim_superficie_pista.descripcion; iluminada y cerrada de dim_estado_pista. | area_rectangular_pies2 BIGINT multiplica largo por ancho de la misma fila. La interpretación de área se limita a la instantánea seleccionada. |
| gold.vw_ultimo_modelo | run_id, modelo, creado y configuracion de modelo_run. | Selecciona una fila por modelo ordenando por creado y run_id descendentes. |
| gold.vw_pronostico | Todas las columnas de pronostico y modelo, creado de vw_ultimo_modelo. | Filtra al último run de cada método. |
| gold.vw_metricas_modelo | Todas las columnas de modelo_metrica y modelo, creado de vw_ultimo_modelo. | Filtra al último run de cada método. |
| gold.vw_riesgo_vuelo | Todas las columnas de riesgo_vuelo. | Filtra al último run de árbol. |
| gold.vw_segmento_ruta | Todas las columnas de segmento_ruta. | Filtra al último run de k-means. |
