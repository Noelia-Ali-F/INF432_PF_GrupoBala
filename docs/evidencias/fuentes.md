# Evidencia de fuentes y perfilado

Fecha de validación local: 6 de diciembre de 2026. Las cifras de referencia se encuentran en ../cifras_verificadas.md.

| Evidencia | Qué permite comprobar |
|---|---|
| fuentes-historia.json | URL, SQL remoto, volumen, proyección y SHA-256 de cada extracto mensual BTS; columnas de OurAirports; formato NOAA y fecha de inventario |
| bts-original-2022-01.json | Comparación con el ZIP nacional original de TranStats, columnas del CSV, conteos y hash |
| perfil-muestra.json | Muestra real de mayo de 2019, clave de vuelo, estados e integración preliminar por IATA |
| perfil-pistas.json | Columnas reales del catálogo, hash y filas de infraestructura con aeropuerto KSLC |
| pruebas-sql.log | Cobertura final por IATA, serie temporal, conciliación y pruebas de calidad en SQL Server |

El ZIP oficial y los extractos de réplica se conservan separados. Se cotejó el volumen de SLC de enero de 2022. La API remota filtra vuelos por origen/destino y no devuelve datos de titulares ni de matrícula. La extracción conserva el relleno NUL de columnas `FixedString` al serializar; Bronce conserva el extracto CSV resultante y Plata retira los terminadores durante el tipado. La réplica usa valores numéricos por defecto para columnas ausentes; Plata requiere un estado de vuelo y una llegada evaluables para calcular puntualidad.

- BTS, ficha de la tabla operativa y disponibilidad pública. https://www.transtats.bts.gov/Fields.asp?gnoyr_VQ=FGJ
- ClickHouse, réplica de BTS y su tipado. https://clickhouse.com/docs/getting-started/sample-datasets/ontime
- OurAirports, términos de dominio público de las exportaciones CSV. https://ourairports.com/data/
- NOAA, formato, unidades, banderas y referencia de GHCN-Daily. https://www.ncei.noaa.gov/pub/data/ghcn/daily/readme.txt
- Registro CC0 de GHCN-Daily v3. https://catalog.data.gov/dataset/global-historical-climatology-network-daily-ghcn-daily-version-3
