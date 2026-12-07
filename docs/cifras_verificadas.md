# Cifras verificadas

| Indicador | Medición | Evidencia |
|---|---:|---|
| Meses consecutivos de la réplica | 36 | evidencias/fuentes-historia.json |
| Filas de vuelo en los extractos SLC, antes de Plata | 651.051 | evidencias/fuentes-historia.json |
| Vuelos SLC en enero de 2022, ZIP oficial | 18.221 | evidencias/bts-original-2022-01.json |
| Vuelos SLC en enero de 2022, réplica | 18.221 | evidencias/fuentes-historia.json |
| Códigos de extremo de vuelo con referencia única, muestra de mayo de 2019 | 38.236 / 38.236 | evidencias/perfil-muestra.json |

Las cifras de extracción corresponden a extractos `CSVWithNames` que conservan los terminadores `FixedString`; Plata los normaliza. El manifiesto actualizado registra la consulta y los SHA-256 reales de la extracción aislada.
## Data warehouse verificado

| Indicador | Medición | Evidencia |
|---|---:|---|
| Cargas consecutivas de la reconstrucción R2/R3 | 2 | evidencias/cargas.jsonl |
| Cargas efectivas de aceptación R9 | 3 (`run_id` 1, 2 y 4; `run_id` 3 revertido) | evidencias/reconstruccion/r9_20261207/catalogo_r9.json |
| Tablas de negocio equivalentes en R9 | 18/18 por carga | evidencias/reconstruccion/r9_20261207/catalogo_r9.json |
| Bronce → Plata → Oro, cada carga | 651.051 → 651.051 → 651.051 | evidencias/pruebas-sql.log |
| Rechazos reales de vuelo, cada carga | 0 | evidencias/cargas.jsonl |
| Millas de vuelo en Plata y en Oro | 503.504.884 | evidencias/pruebas-sql.log, sql/04_consultas/02_pruebas.sql |
| Llegadas evaluables | 640.193 | evidencias/pruebas-sql.log |
| Llegadas puntuales | 559.195 | evidencias/pruebas-sql.log |
| Cancelados y desviados | 9.683 y 1.175 | evidencias/pruebas-sql.log |
| Hechos y dimensiones operativos | 5 y 13 | evidencias/pruebas-sql.log |
| Detalles positivos de causas e interrupciones | 115.680 y 10.858 | evidencias/pruebas-sql.log |
| Registros de clima Bronce, observaciones Plata, días Oro | 576, 17.290 y 1.096 | evidencias/cargas.jsonl |
| Rechazos de calidad de fuente por carga | 3 QFLAG + 239 centinelas NOAA = 242 | evidencias/reconstruccion/r2r3-control-20261207.log |
| Exclusiones de alcance por carga | 53.635 país + 30.789 IATA + 18.186 líneas NOAA = 102.610 | evidencias/reconstruccion/r2r3-control-20261207.log |
| Diagnósticos de fuente por carga | 56 elevaciones + 324 rellenos calendario = 380 | evidencias/reconstruccion/r2r3-control-20261207.log |
| Aeropuertos de referencia Bronce | 2.059 | evidencias/cargas.jsonl |
| Aeropuertos Oro con referencia IATA y coordenadas | 102 / 102 | evidencias/pruebas-sql.log |
| Extremos de vuelo con referencia IATA y coordenadas | 1.302.102 / 1.302.102 | evidencias/pruebas-sql.log |
| Semanas completas de la serie | 156 | evidencias/pruebas-sql.log |
| Cancelación en días con nieve medida | 1.486 / 44.985 (3,30 %) en 75 días | evidencias/consultas-sql.log, C6 |
| Cancelación en días medidos sin nieve | 8.190 / 605.426 (1,35 %) en 1.020 días | evidencias/consultas-sql.log, C6 |
## Resultados de minería en Oro

Pronóstico sobre 156 semanas completas, con 143 semanas de entrenamiento hasta el 20/12/2021 y 13 semanas de prueba del 27/12/2021 al 21/03/2022. El tramo futuro respecto del último dato semanal completo contiene 13 semanas a partir del 28/03/2022. La comparación independiente está en evidencias/reconstruccion/comparacion-reproduccion.json. Los notebooks ejecutados y el registro histórico modelos-antes.log están en el ZIP de evidencias del grupo y se incorporarán a GitHub en el aporte de minería de Alexander.

| Modelo | RMSE de prueba (vuelos) | MAPE de prueba | Cobertura del intervalo 95 % |
|---|---:|---:|---:|
| ARIMA(1,0,2) | 100,09 | 1,92 % | 13/13 |
| Referencia estacional (52 semanas) | 231,47 | 4,74 % | — |
| Prophet | 1.360,92 | 32,51 % | 2/13 |

Prophet tuvo ocho cortes internos de entrenamiento y MAPE de validación cruzada de 21,87 %. El componente anual estimado osciló entre -824,82 y +558,92 vuelos por semana y el ajuste refleja un cambio de régimen. El diagnóstico ARIMA dio Ljung-Box p=0,0592 al rezago 13 y p=0,0908 al 26. Son valores de la prueba sobre residuos, con 0,05 como umbral de referencia. Los 13 pronósticos futuros de ARIMA promedian 4.213,23 vuelos semanales en el corte histórico. El MAPE no excluyó semanas observadas por volumen cero.

| Modelo | Resultado en SQL | Métricas |
|---|---:|---|
| Árbol | 52.919 predicciones retrospectivas | ROC AUC 0,6201, precisión 25,30 %, sensibilidad 36,96 %, exactitud balanceada 58,87 % vs. 50,00 % de referencia. Cobertura de etiqueta en prueba 98,67 %. |
| k-means | 190 rutas | k=2, silueta 0,4270, ARI medio 0,9865 en ocho submuestras. |
| Pronóstico | 26 filas por modelo y por referencia | 13 de prueba y 13 futuras por ejecución. |

k-means identificó un grupo de 57 rutas con atraso medio por ruta de 17,40 % y otro de 133 rutas con 9,74 %. Se trata de medias no ponderadas entre rutas. Los cuatro modelos y la referencia tienen identificador de ejecución en Oro.

## Indicadores consolidados y quinto hecho

| Indicador | Medición verificada | Evidencia |
|---|---:|---|
| Puntualidad A15 | 87,35 % (559.195 / 640.193) | evidencias/pruebas-sql.log |
| Cancelación | 1,49 % (9.683 / 651.051) | evidencias/pruebas-sql.log |
| Inventario Bronce → Plata → Oro, en cada recarga final | 6 → 6 → 6, sin rechazos | evidencias/cargas.jsonl |
| Instalaciones al 06/12/2026 | 4 pistas de dos extremos y 2 helisuperficies | evidencias/pruebas-sql.log |
| Pistas de dos extremos sin cierre publicado y área rectangular aproximada | 3 y 5.039.700 pies² | evidencias/pruebas-sql.log, C8 |
| Persistencia de modelos durante ambas recargas | Hash SHA-256 idéntico en la salida SQL antes y después | evidencias/modelos-preservados.log |

## Controles adicionales y reproducción independiente

Dos cargas nuevas en `DW_INF432_Bala_R2R3_Prueba_20261207_v2`, desde una base inicialmente inexistente y con extractos regenerados. Los conteos completos y el perfil por regla están en `evidencias/reconstruccion/r2r3-cargas-20261207.log` y `r2r3-control-20261207.log`. Las evidencias históricas de `DW_INF432_Bala_PruebaETL` se conservan como antecedente y no se presentan como la nueva ejecución.

| Control | Medición | Evidencia |
|---|---:|---|
| Aeropuertos de alcance Bronce y Plata | 2.059 y 2.059 | evidencias/perfil_reglas.log |
| Observaciones climáticas potenciales | 17.856 posiciones; 324 fechas de relleno, 3 banderas Q, 239 centinelas y 17.290 válidas | evidencias/reconstruccion/r2r3-control-20261207.log |
| Observaciones climáticas en la ventana operativa | 6.575; 10.715 registros Plata fuera de ventana | evidencias/perfil_reglas.log |
| Elevaciones vacías de OurAirports | 56 nulos conservados en Plata en la prueba corregida; los datos históricos de la base operativa no se modifican | evidencias/reconstruccion/r2r3-control-20261207.log, auditoria_final/VERIFICACION_R2_R3_20261207.md |
| Minería preservada en recarga aislada | 5 de 5 tablas con SHA-256 completo idéntico | evidencias/reconstruccion/huellas-mineria-antes.json y huellas-mineria-despues.json |

## Conciliación operativa frente a reconstrucción R2/R3

| Control | Resultado real | Evidencia |
|---|---:|---|
| Dimensiones y hechos comparados | 13 dimensiones y 5 hechos; mismas cantidades de filas | evidencias/reconstruccion/r2r3-gold-compare-20261207.json |
| Consultas C1–C8 | 8/8 con filas y SHA-256 normalizado iguales | evidencias/reconstruccion/r2r3-queries-compare-20261207.json |
| Pronósticos | 78, hash igual | evidencias/reconstruccion/r2r3-model-compare-20261207.json |
| Árbol de decisión | 52.919 predicciones, hash igual | evidencias/reconstruccion/r2r3-model-compare-20261207.json |
| K-means | 190 rutas y k=2 en ambas; etiquetas 0/1 sensibles al ajuste | evidencias/reconstruccion/r2r3-model-compare-20261207.json |
| Estructura operativa R2/R3 | `etl.rechazo_fuente`, índice y procedimiento instalados; 0 filas históricas retroinsertadas | evidencias/reconstruccion/r2r3-backup-operativa-20261207.md |
| Catálogo físico corregido | 35 tablas, 257 columnas, 10 procedimientos, 27 FK y 48 índices | evidencias/reconstruccion/r2r3-catalogo-20261207.json |
| Reglas de aeropuertos | Caso controlado: 2 claves inválidas y 1 duplicado adicional; cargas reales: 0 y 0 | evidencias/reconstruccion/r2r3-airport-rules-20261207.json |

Las copias temporales de los cuatro notebooks se ejecutaron en la base R2/R3 y reprodujeron 78 pronósticos, 52.919 predicciones del árbol y 190 segmentos de k-means, con 5 ejecuciones y 40 métricas persistidas en Oro. Seis métricas de sensibilidad de k-means pueden variar con el orden de claves sustitutas; la diferencia queda documentada y no altera las 190 rutas ni k=2. Comparación y salida completa: `evidencias/reconstruccion/r2r3-mineria-20261207.log`.
