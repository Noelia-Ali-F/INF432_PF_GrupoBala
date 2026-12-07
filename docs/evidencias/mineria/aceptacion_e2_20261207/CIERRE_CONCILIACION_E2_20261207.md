# Cierre complementario de conciliación — Etapa 2

Fecha: 07/12/2026. Carpeta única: `C:\Users\ASUS ROG M16\Downloads\INF432_Bala_integracion`.

## Aerolíneas

SQL en `DW_INF432_Bala_Aceptacion_E1_R9_20261207` devolvió 14 filas en `gold.dim_aerolinea`: la clave `-1`, código `?`, es el miembro desconocido, y 13 códigos conocidos (`AA, AS, B6, DL, F9, OO, UA, WN, YV, YX, EV, MQ, QX`). `gold.fact_vuelo` tiene 651.051 vuelos, 13 claves con vuelos y cero vuelos asociados a `aerolinea_key=-1`.

La consulta DAX ejecutada en el PBIX Import devolvió: registros dimensionales 14, conocidas 13, con vuelos 13 y miembro desconocido sin filas. Por tanto, el valor 14 es dimensional; no debe describirse como 14 aerolíneas operativas. No existe defecto en los datos ni se modificó una visualización.

## Árbol y fuga de información

La definición real de `gold.vw_arbol` y `gold.vw_fact_vuelo` está en `vw_arbol_definicion_20261207.sql`. `salida` procede de `gold.fact_vuelo.salida` y se conserva como hora programada; la vista no usa una hora efectiva de salida. El objetivo `atrasado` se deriva de `retraso >= 15` y `evaluable` de `retraso IS NOT NULL`.

El notebook `mineria/03_arbol_decision.ipynb` utiliza como predictores: aerolínea, origen, destino, día de semana, mes, hora programada y distancia. La separación usa fechas hasta el 30/12/2021 para entrenamiento y fechas posteriores para prueba; `TimeSeriesSplit(n_splits=3)` y `GridSearchCV` se ajustan únicamente sobre entrenamiento. El `ColumnTransformer` aprende la codificación categórica dentro del pipeline. `DecisionTreeClassifier` usa `random_state=432` indirectamente mediante `SEED` y `class_weight='balanced'`.

La evaluación es retrospectiva: las predicciones persistidas describen vuelos ya observados y no constituyen alertas desplegadas. La misma preparación es compatible con una futura predicción del día anterior porque las variables seleccionadas están disponibles en la planificación, pero esa capacidad operativa no se ha desplegado.

## K-means y Power BI

La comparación por clave de negocio `(origen_dot,destino_dot)` produjo 190/190 coincidencias y diferencias cero en vuelos, atraso, cancelación, retraso promedio y distancia. La tabla cruzada de etiquetas fue:

| Operativa | Aceptación | Rutas |
|---:|---:|---:|
| 0 | 1 | 133 |
| 1 | 0 | 57 |

La partición es equivalente con permutación completa de etiquetas. La aceptación tiene grupo 0 con 57 rutas y mayor riesgo (17,4004 % atraso; 2,0423 % cancelación) y grupo 1 con 133 rutas y menor riesgo (9,7393 %; 1,0887 %). La instantánea Import de Power BI conserva la convención histórica (Grupo 0 menor riesgo, Grupo 1 mayor riesgo).

La inspección PBIR/TMDL encontró la fuente `CONCAT('Grupo ',s.cluster)` y visuales que usan `Segmentos.grupo`. También encontró texto fijo en `powerbi/INF432_PF_GrupoBala.Report/definition/pages/41875f158c7c5ce18a15/visuals/b15f663c80fc5d52b644/visual.json`:

`Grupo 0: menor riesgo relativo. Grupo 1: mayor riesgo relativo...`

Conclusión: el PBIX actual interpreta correctamente su instantánea histórica, pero una actualización directa con la nueva ejecución invertiría los perfiles semánticos. Es un defecto de integración potencial confirmado, no una diferencia de clustering. La solución compatible es derivar una etiqueta semántica estable desde los perfiles (por ejemplo, ordenar por tasa de atraso/cancelación y mostrar “Menor riesgo”/“Mayor riesgo”) antes de refrescar Power BI. No se aplicó al PBIX oficial porque la instrucción prohíbe modificarlo sin autorización específica.

## Conciliación SQL–DAX–Power BI

| Indicador | SQL operativo | SQL aceptación | DAX/Power BI | Estado |
|---|---:|---:|---:|---|
| Vuelos | 651.051 | 651.051 | 651.051 | COINCIDE |
| Evaluables | 640.193 | 640.193 | 640.193 | COINCIDE |
| Puntuales | 559.195 | 559.195 | 559.195 | COINCIDE |
| A15 | 87,347878 % | 87,347878 % | 87,347878 % | COINCIDE |
| Atraso global | 12,652122 % | 12,652122 % | 12,652122 % | COINCIDE |
| Cancelaciones | 9.683 | 9.683 | 9.683 | COINCIDE |
| Tasa cancelación | 1,487287 % | 1,487287 % | 1,487287 % | COINCIDE |
| Desvíos | 1.175 | 1.175 | 1.175 | COINCIDE |
| Minutos positivos | 5.998.525 | 5.998.525 | 5.998.525 | COINCIDE |
| Minutos atribuidos | 5.379.028 | 5.379.028 | 5.379.028 | COINCIDE |
| Semanas | 156 | 156 | 156 | COINCIDE |
| Pronósticos | 78 | 78 | 78 | COINCIDE |
| Árbol | 52.919 | 52.919 | 52.919 | COINCIDE |
| Rutas K-means | 190 | 190 | 190 | COINCIDE |
| Instalaciones | 6 | 6 | 6 | COINCIDE |

Los resultados de pronóstico y árbol coincidieron por claves y valores. K-means coincidió por negocio y características, con permutación de etiquetas. La métrica ARI mínima varió entre la ejecución histórica (0,95696) y la aceptación (0,97840); la diferencia está documentada como sensibilidad legítima.

## `comun.py` y persistencia

`mineria/comun.py` usa `etl.cargar.connect`, lee `gold.vw_serie_semanal`, `gold.vw_arbol` y `gold.vw_rutas`, fija `SEED=432`, separa `HORIZON=13`, calcula RMSE/MAPE y persiste en `gold.modelo_run`, `gold.modelo_metrica`, `gold.pronostico`, `gold.riesgo_vuelo` y `gold.segmento_ruta`. La ejecución verificó explícitamente `INF432_SQL_DATABASE=DW_INF432_Bala_Aceptacion_E1_R9_20261207`; el fragmento relevante está en `comun_py_verificacion_20261207.txt`.

Conteos actuales en ambas bases: 5 runs, 40 métricas, 78 pronósticos, 52.919 riesgos y 190 segmentos. La base operativa se utilizó solo con SELECT durante esta comprobación.

## Estado de cierre

- Implementación y ejecución de los cuatro algoritmos: `CUMPLE`.
- Persistencia y reproducibilidad aislada: `CUMPLE`.
- Conciliación SQL–DAX de valores operativos: `COINCIDE`.
- K-means por composición y perfil: `PERMUTACIÓN DE ETIQUETAS VERIFICADA`.
- Actualización Power BI con la nueva convención de etiquetas: `DEFECTO MATERIAL PENDIENTE EN COPIA/DISEÑO`; el PBIX oficial no fue modificado.
- Aprobación docente y licencia BTS/TranStats: condiciones externas pendientes.
