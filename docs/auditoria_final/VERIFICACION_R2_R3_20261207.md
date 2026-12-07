# Verificación técnica aislada de R2 y R3

Fecha de ejecución: 07/12/2026. La prueba se realizó en la base nueva
`DW_INF432_Bala_R2R3_Prueba_20261207_v2`, creada desde una conexión local `lpc:.`
con autenticación integrada. Después de verificar un respaldo `COPY_ONLY` y
`RESTORE VERIFYONLY`, se aplicó únicamente la estructura de control R2/R3 a
`DW_INF432_Bala`; no se ejecutó una nueva carga ni se cambiaron filas aceptadas.
Los archivos de control SQL completos están en
`docs/evidencias/reconstruccion/r2r3-control-20261207.log` y los resultados de
minería en `r2r3-mineria-20261207.log`.

## R2: extracción, Bronce y control de alcance

- Se regeneraron 36 extractos mensuales de la réplica ClickHouse, abril de 2019
  a marzo de 2022, con 651.051 filas.
- La consulta conserva los valores `FixedString` tal como llegan, incluidos los
  terminadores NUL; la selección de SLC, período y 26 columnas es alcance de la
  extracción, no una limpieza en Bronce.
- Bronce insertó el extracto recibido mediante sus procedimientos. En cada una
  de las dos cargas: 651.051 vuelos, 2.059 aeropuertos, 576 líneas climáticas y
  6 pistas.
- No se observó limpieza, deduplicación ni imputación dentro de Bronce. La
  eliminación de NUL se comprobó en Plata, no en la extracción. La comprobación
  anterior que registraba `vuelos_nul_bronce=0` y `vuelos_nul_plata=0` no se
  considera evidencia binaria: `CHARINDEX` sobre `CHAR(0)`/`NCHAR(0)` no es
  fiable para detectar `0x0000` en esta colación.

### Verificación binaria corregida de FixedString

El conteo reproducible con `Path.read_bytes().count(b"\\x00")` encontró
3.245.572 bytes NUL en los 36 CSV mensuales. En `vuelos-2019-04.csv`, línea 2,
los campos `Origin` y `Dest` contienen `BUR\\0\\0` y `SLC\\0\\0`. La consulta
binaria `CHARINDEX(0x0000, CONVERT(varbinary(max), [Origin]))` devolvió posición
6 en Bronce, con 10 bytes; Plata conservó la misma fila (`fila=1`) como `BUR`
y `SLC`, con 3 bytes y posición binaria 0. La evidencia completa está en
`docs/evidencias/reconstruccion/r9-nul-verification-20261207.json`.

Por tanto, Bronce sí conserva los terminadores recibidos y Plata los normaliza
con `TRIM(NCHAR(0) FROM ...)`. R2/R3 no tienen un defecto de pérdida de datos;
se corrigió únicamente la prueba que había dado cero.

## R3: Plata, reglas y rechazos

`etl.rechazo_fuente` persiste por `run_id` cada fila excluida o diagnosticada,
separando `calidad`, `alcance` y `diagnostico`. Por carga, el perfil real fue:

| Fuente | Regla | Clasificación | Filas por carga | Tratamiento |
|---|---|---:|---:|---|
| OurAirports | `pais_fuera_alcance` | alcance | 53.635 | fuera del alcance territorial |
| OurAirports | `iata_ausente_fuera_alcance` | alcance | 30.789 | no entra al catálogo operativo |
| OurAirports | `elevacion_vacia` | diagnostico | 56 | se conserva como NULL en Plata |
| OurAirports | `clave_aeropuerto_invalida` | calidad | 0 | no observado |
| OurAirports | `aeropuerto_duplicado` | calidad | 0 | no observado |
| NOAA | `linea_fuera_alcance` | alcance | 18.186 | año/elemento fuera de ventana |
| NOAA | `relleno_calendario` | diagnostico | 324 | posiciones de día inexistentes |
| NOAA | `qflag_no_vacia` | calidad | 3 | observación no aceptada |
| NOAA | `valor_centinela` | calidad | 239 | valor `-9999` no observado |

Las reglas de vuelos (`clave_o_estado_invalido`, `vuelo_duplicado`) y pistas
(`clave_o_geometria_invalida`, `pista_duplicada`) registraron cero rechazos en
ambas cargas. Plata eliminó los NUL finales con `TRIM(NCHAR(0) FROM ...)` y
normalizó los códigos; la prueba transaccional con un vuelo sintético mostró
`XXX\0\0 → XXX` y `SLC\0\0 → SLC`, y terminó con `ROLLBACK`.

Las reglas de aeropuertos también se probaron en una consulta controlada de solo
lectura, sin insertar filas: cuatro filas sintéticas produjeron dos claves
inválidas y un duplicado adicional. En los datos reales, el perfil de ambas
cargas registró cero `clave_aeropuerto_invalida` y cero `aeropuerto_duplicado`.
La salida está en `r2r3-airport-rules-20261207.json`.

## Conciliación de las dos cargas

| Indicador | Carga 1 | Carga 2 |
|---|---:|---:|
| Vuelos Bronce → Plata → Oro | 651.051 → 651.051 → 651.051 | 651.051 → 651.051 → 651.051 |
| Aeropuertos Bronce → Plata | 2.059 → 2.059 | 2.059 → 2.059 |
| Clima Bronce → Plata → Oro | 576 → 17.290 → 1.096 | 576 → 17.290 → 1.096 |
| Pistas Bronce → Plata → Oro | 6 → 6 → 6 | 6 → 6 → 6 |
| Rechazos de vuelos | 0 | 0 |
| Rechazos de pistas | 0 | 0 |
| Duplicados de vuelo en Plata/Oro | 0 | 0 |

Los valores de esta tabla pertenecen a la instantánea histórica de
`DW_INF432_Bala_R2R3_Prueba_20261207_v2` (`102.610` exclusiones por carga y
`53.635` por país). La extracción posterior de la base de aceptación
`DW_INF432_Bala_Aceptacion_E1_R9_20261207` registró `102.619` exclusiones y
`53.644` por país. No se mezclan ambas instantáneas ni se presenta la segunda
como una modificación retroactiva de la primera.

Las 56 elevaciones vacías de la fuente se conservaron como `NULL` en la prueba
aislada; no se imputó cero ni se cambió la base operativa histórica, que mantiene
sus resultados publicados. Esta diferencia queda documentada como decisión de
reconstrucción y no como una modificación retroactiva.

La consulta de solo lectura a `DW_INF432_Bala` confirmó 651.051 filas en
`gold.fact_vuelo` y cuatro cargas históricas. Tras el respaldo se instaló la
estructura `etl.rechazo_fuente` y `etl.usp_registrar_rechazos_fuente`; la tabla
operativa contiene 0 filas porque no se fabricaron rechazos históricos. El
respaldo y su verificación están en
`docs/evidencias/reconstruccion/r2r3-backup-operativa-20261207.md`.

## Conciliación directa operativa–corregida

La comparación de las 13 dimensiones y cinco hechos mostró las mismas cantidades
de filas. Las ocho consultas C1–C8 tienen el mismo número de filas y SHA-256
normalizado en ambas bases (`r2r3-queries-compare-20261207.json`); C5 excluye la
clave sustituta de ruta, que legítimamente cambia entre cargas independientes.

El catálogo de ambas bases corregidas confirma 35 tablas físicas, 257 columnas,
10 procedimientos almacenados, 27 claves foráneas y 48 índices. La lista de
procedimientos, los conteos por tabla y la fecha de consulta están en
`r2r3-catalogo-20261207.json`.

Los resultados de modelos conservaron 78 pronósticos y 52.919 predicciones del
árbol con hashes idénticos. K-means conservó 190 rutas, k=2 y todos sus atributos
de ruta; las 190 etiquetas 0/1 cambian por la sensibilidad estocástica y seis
métricas de estabilidad/silueta difieren levemente (`r2r3-model-compare-20261207.json`).
No se observó cambio material en las series de Prophet/ARIMA ni en el árbol.

## Reproducibilidad de notebooks

Se ejecutaron copias temporales de los cuatro notebooks contra la misma base
aislada, leyendo únicamente vistas de Oro y escribiendo sus resultados en Oro.
Los conteos persistidos fueron: 5 ejecuciones (Prophet, ARIMA, Referencia,
Árbol y K-means), 40 métricas, 78 pronósticos, 52.919 predicciones del árbol y
190 segmentos K-means. Las métricas de Árbol y ARIMA coincidieron exactamente
con las cifras verificadas; K-means mantuvo 190 rutas y k=2, con la variación
de sensibilidad ya documentada por el orden de claves sustitutas.

## Estado de cumplimiento

R2 y R3 quedan técnicamente implementados y reproducibles en una base vacía.
FixedString se conserva hasta Bronce y la normalización ocurre exclusivamente
en Plata; esa observación técnica queda resuelta. La única salvedad pendiente es
externa a la ejecución: el enunciado no confirma explícitamente que la selección
de SLC, período y proyección es la delimitación del dataset elegida y autorizada
por el ingeniero, no una transformación de calidad. No existe una aceptación
docente específica publicada, por lo que no se declara aprobación externa. La base operativa conserva sus datos y resultados;
solo recibió la estructura de control después del respaldo. PBIX, GitHub e
historial de commits permanecen sin cambios.
