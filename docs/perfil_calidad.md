# Inventario y perfil de calidad de las fuentes

Auditoría retrospectiva de solo lectura, levantada el 6 de diciembre de 2026. Se perfilaron los extractos empleados por el ETL y las copias originales disponibles. Se verificó SHA-256 de los 36 CSV de vuelos y de los tres archivos originales de referencia contra `docs/evidencias/fuentes-historia.json`. Los encabezados completos, faltantes por columna, claves con las que se midieron duplicados y hashes adicionales figuran en [perfil_archivos.json](evidencias/perfil_archivos.json). El script de archivos y las consultas SQL de comprobación están junto a la evidencia. Las exclusiones se cuentan en la unidad que opera cada regla.

## Inventario de entradas

| Fuente utilizada | Formato y campos | Filas y período | Selección antes de Bronce |
|---|---|---|---|
| BTS On-Time, réplica ClickHouse | `CSVWithNames` UTF-8, coma y 26 columnas proyectadas. Identificación y horario de vuelos, origen/destino, distancias, estados y minutos por causa. | 651.051 filas en 36 extractos, 01-04-2019 a 31-03-2022. Nacional en réplica, no medido. | SLC en origen o destino, fecha en un mes y proyección de campos prevista. Conserva los terminadores de `FixedString`; Plata los elimina al tipar. No incorpora matrícula. |
| BTS ZIP de contraste, catálogo oficial | ZIP de un CSV con encabezados oficiales. Se conserva solo evidencia agregada del contraste. | 537.902 vuelos en el ZIP de enero de 2022. 18.221 con origen o destino SLC. | Control de cobertura de un mes. El ETL definitivo leyó los extractos de la réplica. |
| OurAirports, aeropuertos | CSV UTF-8, coma, 19 columnas de fuente y 11 proyectadas. | 86.483 filas de catálogo. Instantánea sin fechas de vigencia por registro. | 32.848 registros de los países/territorios admitidos. Se excluyeron 53.635 por ámbito país y otros 30.789 del ámbito admitido por faltar código IATA. Quedaron 2.059. |
| NOAA GHCN-Daily, estación USW00024127 | ASCII con líneas de 269 caracteres. Estación (1–11), año (12–15), mes (16–17), elemento (18–21) y 31 bloques diarios de 8 caracteres (valor de 5, MFLAG, QFLAG y SFLAG). | 18.762 líneas mensuales de 1941 a 2026 en el original. 576 líneas de 2019 a 2026 en el extracto. | Solo la estación seleccionada y años 2019 en adelante, con elementos AWND, PRCP, SNOW, SNWD, TMAX y TMIN. Se dejaron fuera 18.186 líneas por el alcance de año/elemento, no por calidad. |
| OurAirports, pistas | CSV UTF-8, coma, 20 columnas de fuente y 10 proyectadas. | 49.942 filas de catálogo, 6 de KSLC. Fecha del inventario de Fase 2 06-12-2026. | `airport_ident=KSLC`. Las 49.936 demás instalaciones quedan fuera del alcance geográfico. |

OurAirports declara los datos en dominio público. El registro federal indica CC0 1.0 para NOAA GHCN-Daily. La ficha BTS registra una descarga pública sin licencia individual explícita para esta tabla. Se documentó el acceso y la procedencia de la copia de ClickHouse; tener acceso público no establece por sí solo condiciones de redistribución. Los enlaces y hashes están en [fuentes.md](evidencias/fuentes.md) y [fuentes-historia.json](evidencias/fuentes-historia.json).

## Vuelos y pistas

- En los 651.051 registros del extracto BTS no se encontraron claves repetidas al normalizar fecha, aerolínea reportante, número de vuelo, identificadores DOT de origen/destino y hora programada de salida. El único campo vacío detectado en el CSV fue `CancellationCode` (641.368). La ausencia es esperada cuando no hubo cancelación. `ArrTime` contiene 9.843 ceros y `ArrDelay` 24.546. Los campos de minutos por causa contienen muchos ceros, desglosados en JSON. Son valores de la réplica y no permiten distinguir por sí solos dato ausente y cero observado. Plata usa los estados y la condición de hora de llegada y demora simultáneamente cero para determinar evaluabilidad. En el extracto, ningún vuelo sin cancelación ni desvío presentó esa combinación. La medición no extrapola a bases futuras.
- Para `clave_o_estado_invalido`, Plata toma fecha, aerolínea, DOT, número, alcance SLC, hora HHMM, banderas y distancia positiva. `vuelo_duplicado` conserva el menor ordinal de Bronce por clave de negocio. Ambas reglas registraron cero en cada una de las dos cargas finales.
- Los 49.942 registros del catálogo de pistas tienen ID de fuente completo y distinto. En el extracto KSLC solo faltó `he_ident` en dos registros. El modelo admite esa ausencia y la distingue de una geometría inválida, por lo que esas instalaciones no se cuentan como pistas de dos extremos en C8. Los seis IDs distintos pasaron a Plata y Oro. `clave_o_geometria_invalida` agrupa alcance KSLC, ID positivo, referencia SLC válida, largo y ancho positivos, estados binarios y extremo bajo; `pista_duplicada` conserva el primer ordinal por ID válido. Ambas reglas registraron cero por carga final.
- Estos cuatro ceros por ejecución se consultaron directamente en las dos tablas de rechazos de ETL mediante `COUNT_BIG` y `LEFT JOIN` a un catálogo explícito de reglas. Consulte [perfil_reglas.log](evidencias/perfil_reglas.log), sección `run_id|regla|filas`.

## Aeropuertos

| Regla o diagnóstico | Filas | Tratamiento |
|---|---:|---|
| IATA nulo, vacío o longitud fuera de 1–5 tras trim | 0 | No pasa a Plata. |
| ID no convertible a entero o no positivo después de la primera regla | 0 | No pasa a Plata. |
| IATA repetido normalizado entre candidatas válidas | 0 | SQL ordena por menor ID entero, luego ordinal, y conserva el primero. |
| Latitud o longitud faltante o no convertible | 0 | Atributo sin valor si la conversión arroja nulo. |
| Coordenadas válidas numéricamente fuera del rango de latitud ±90° o longitud ±180° | 0 | Control retrospectivo de perfilado. El ETL vigente no usa estos rangos como filtro. |
| Elevación de fuente vacía | 56 | Diagnóstico de atributo, no rechazo. En la reconstrucción aislada se aplica `NULLIF(TRIM(elevation_ft),'')` antes de convertir y se conserva el faltante como `NULL`; no se imputa cero. |
| Elevación no vacía no convertible | 0 | Nulo por `TRY_CONVERT`; no descarta el registro. |
| Restantes atributos proyectados vacíos o nulos | 0 | Nombre, tipo y municipio se recortan. Identificador, país y región se tratan según mapeo. |
| IATA, nombre, tipo o municipio con cambios de trim/mayúsculas según sus reglas | 0 | La regla se mantiene para futuros lotes. |

Las filas se conciliaron como **2.059 Bronce = 2.059 Plata + 0 descartes de clave o duplicados**. Las cargas históricas no tenían una tabla separada para aeropuertos; la versión corregida añade `etl.rechazo_fuente` y conserva los perfiles por regla en la reconstrucción aislada. Oro se construye desde los aeropuertos DOT observados en vuelos y el catálogo de Plata enriquece por IATA. Hubo 102 IATA enlazados con coordenadas de 102 filas operativas, y una fila de miembro desconocido. Los 1.957 registros restantes del catálogo de Plata están fuera del conjunto de claves operativas de Oro. El inventario original tiene 15.021 elevaciones y 4.777 municipios vacíos, junto con faltantes en identificadores o enlaces opcionales. El detalle por columna está en [perfil_archivos.json](evidencias/perfil_archivos.json). El efecto de elevación en la base operativa consta en [perfil_elevacion.log](evidencias/perfil_elevacion.log).

La comprobación controlada de las reglas de clave inválida y duplicado se ejecutó con cuatro filas sintéticas en una consulta de solo lectura: detectó dos claves inválidas y un duplicado adicional, sin cambiar la base. Las cargas reales produjeron cero rechazos de ambas reglas; véase [r2r3-airport-rules-20261207.json](evidencias/reconstruccion/r2r3-airport-rules-20261207.json).

## Clima

El archivo NOAA original contiene 581.622 posiciones (18.762 × 31). En la ejecución aislada del 07/12/2026, el extracto de 576 líneas generó 17.856 posiciones: 324 posiciones de relleno de calendario, 3 con QFLAG no vacío y 239 valores `-9999` en fecha válida. Se usó una clasificación excluyente con prioridad por calendario, QFLAG y centinela. Para valores que pasan los filtros, el procedimiento agrupa por estación, fecha y elemento y tomaría el máximo de un duplicado. No se encontraron duplicados. El detalle por carga está en `evidencias/reconstruccion/r2r3-control-20261207.log`.

| Elemento | Relleno de calendario | QFLAG I | Centinela -9999 en fecha válida | Observaciones de Plata | Dentro de la ventana de Oro | Fuera de la ventana de Oro |
|---|---:|---:|---:|---:|---:|---:|
| AWND | 54 | 0 | 37 | 2.885 | 1.096 | 1.789 |
| PRCP | 54 | 0 | 32 | 2.890 | 1.096 | 1.794 |
| SNOW | 54 | 1 | 34 | 2.887 | 1.095 | 1.792 |
| SNWD | 54 | 2 | 68 | 2.852 | 1.096 | 1.756 |
| TMAX | 54 | 0 | 34 | 2.888 | 1.096 | 1.792 |
| TMIN | 54 | 0 | 34 | 2.888 | 1.096 | 1.792 |
| **Total** | **324** | **3** | **239** | **17.290** | **6.575** | **10.715** |

- **Conciliación Bronce–Plata.** 17.856 posiciones = 324 de relleno + 3 con bandera + 239 valores ausentes + 17.290 observaciones válidas. Por cada elemento hubo cero longitudes de línea inválidas, valores no convertibles y duplicados. DATALENGTH de 538 bytes en Bronce equivale a 269 caracteres almacenados como Unicode. MFLAG y SFLAG permanecen en la línea Bronce pero no intervienen en el filtro de Plata.
- **Conciliación Plata–Oro.** En Plata las observaciones aceptadas abarcan 01-01-2019 a 02-12-2026. Oro toma solo la ventana de los vuelos y agrupa 6.575 mediciones en 1.096 días para la estación. Una de las 6.576 posiciones posibles de elemento por día quedó sin valor de SNOW. Sus agregaciones conservan el nulo. Hubo cero valores negativos de PRCP, nieve acumulada, profundidad de nieve y viento en Plata, y cero días con TMAX menor que TMIN en Oro. Esto último es un diagnóstico, no una regla de descarte del ETL.
- La tabla `etl.rechazo_fuente` registra por carga 18.186 líneas NOAA fuera de alcance, 3 QFLAG no vacíos y 239 valores centinela; además, 324 posiciones son relleno de calendario. Las exclusiones de OurAirports fueron 53.635 por país, 30.789 por IATA ausente y 56 diagnósticos de elevación. Las cifras completas están en [r2r3-control-20261207.log](evidencias/reconstruccion/r2r3-control-20261207.log).

## Reproducir el perfil sin escribir en SQL Server

```powershell
python -X utf8 docs/evidencias/perfil_archivos.py
sqlcmd -S lpc:. -E -C -d DW_INF432_Bala -b -W -s "|" -i docs/evidencias/perfil_reglas.sql -o docs/evidencias/perfil_reglas.log
sqlcmd -S lpc:. -E -C -d DW_INF432_Bala -b -W -i docs/evidencias/perfil_elevacion.sql -o docs/evidencias/perfil_elevacion.log
```

Se requieren las copias locales verificadas y la base operativa original para regenerar estos resultados históricos. Los dos scripts SQL emplean solo SELECT y no modifican esquemas ni datos. En desarrollo y redacción técnica se empleó Codex para preparar y ejecutar las comprobaciones, cotejar los resultados y documentar las diferencias de alcance y calidad.
