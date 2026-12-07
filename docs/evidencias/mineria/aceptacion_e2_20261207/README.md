# Evidencias de aceptación — Etapa 2

Fecha de ejecución: 07/12/2026 (America/La_Paz).

## Alcance y seguridad

La ejecución se realizó desde `C:\Users\ASUS ROG M16\Downloads\INF432_Bala_integracion\mineria`, con Python 3.14.8, Jupyter/nbconvert 7.17.1, `pyodbc` 5.5.0 y los paquetes fijados en `mineria/requirements.txt`.

La variable efectiva fue `INF432_SQL_SERVER=lpc:.` y `INF432_SQL_DATABASE=DW_INF432_Bala_Aceptacion_E1_R9_20261207`. La comprobación `SELECT DB_NAME()` devolvió exactamente esa base antes de ejecutar Prophet. Todas las escrituras de los notebooks se dirigieron a esa base aislada. `DW_INF432_Bala` solo se consultó mediante SELECT para conciliación; no se ejecutaron INSERT, UPDATE, DELETE, MERGE, DDL ni ETL allí.

Comando empleado para cada notebook:

```powershell
$env:INF432_PROJECT_ROOT = 'C:\Users\ASUS ROG M16\Downloads\INF432_Bala_integracion'
$env:INF432_SQL_SERVER = 'lpc:.'
$env:INF432_SQL_DATABASE = 'DW_INF432_Bala_Aceptacion_E1_R9_20261207'
jupyter nbconvert --to notebook --execute --ExecutePreprocessor.kernel_name=python3 --ExecutePreprocessor.timeout=900 --output-dir "$env:TEMP\INF432_E2_20261207_ejecutados" --output <notebook>_ejecutado.ipynb <notebook>.ipynb
```

## Ejecuciones reales

| Notebook | Inicio | Fin | Duración (s) | Código | Entrada Oro | Filas persistidas |
|---|---|---|---:|---:|---|---:|
| `01_prophet.ipynb` | 13:36:38.592 | 13:36:52.302 | 13,71 | 0 | `gold.vw_serie_semanal` (156) | 26 pronósticos |
| `02_arima_y_comparacion.ipynb` | 13:37:06.743 | 13:37:19.093 | 12,35 | 0 | `gold.vw_serie_semanal` (156) | 26 ARIMA + 26 Referencia |
| `03_arbol_decision.ipynb` | 13:37:33.294 | 13:38:18.654 | 45,36 | 0 | `gold.vw_arbol` (651.051; 640.193 evaluables) | 52.919 |
| `04_kmeans.ipynb` | 13:38:48.452 | 13:38:57.037 | 8,58 | 0 | `gold.vw_rutas` (201; 190 con mínimo 100) | 190 |

Las copias ejecutadas están en esta misma carpeta. Los notebooks fuente no fueron sobrescritos.

## Resultados persistidos en Oro

Después de la ejecución aislada: `gold.modelo_run=5`, `gold.modelo_metrica=40`, `gold.pronostico=78`, `gold.riesgo_vuelo=52.919` y `gold.segmento_ruta=190`.

| Modelo | `run_id` | Filas | Métricas principales |
|---|---|---:|---|
| Prophet | `b0182621-1244-4166-a220-83c3f7d3245c` | 26 | RMSE 1.360,9231; MAPE 32,5105 %; cobertura 15,3846 %; 8 cortes CV; CV MAPE 21,8693 % |
| ARIMA(1,0,2) | `8e9172e8-a17c-4797-b4cd-5b217c2079e3` | 26 | RMSE 100,0895; MAPE 1,9159 %; cobertura 100 %; Ljung–Box p13=0,0592, p26=0,0908 |
| Referencia (rezago 52) | `ca142fca-01c3-404b-94cc-f348f47dc280` | 26 | RMSE 231,4719; MAPE 4,7445 %; sin intervalo |
| Árbol | `3c1f79af-c3dd-408a-a7a3-06d291f49232` | 52.919 | ROC-AUC 0,6201; precisión 25,3023 %; recall 36,9590 %; balanced accuracy 58,8704 %; TN 36.347, FP 8.647, FN 4.996, TP 2.929 |
| K-means | `34c22378-d887-48c3-ba0d-f22891fa5cf7` | 190 | K=2; silhouette 0,4270; ARI medio 0,9865; ARI mínimo 0,9784 |

La serie tiene 156 semanas consecutivas: entrenamiento 01/04/2019–20/12/2021 (143), prueba 27/12/2021–21/03/2022 (13) y horizonte futuro 28/03/2022–20/06/2022 (13). Prophet y ARIMA usan exactamente la misma variable, fechas y observaciones; la selección por RMSE favoreció ARIMA.

K-means utilizó 201 rutas de la vista; 190 cumplieron `evaluables >= 100`, con 650.695 vuelos asociados y 356 excluidos. Las características de las 190 rutas coinciden byte a byte por clave de negocio DOT entre la base operativa y la aislada. Las etiquetas están permutadas: grupo operativo 0 corresponde al aislado 1 (133 rutas) y operativo 1 al aislado 0 (57 rutas). Los perfiles son equivalentes: 133 rutas con atraso medio 9,7393 % y cancelación 1,0887 %, y 57 rutas con atraso medio 17,4004 % y cancelación 2,0423 %. No se trata de una discrepancia de negocio; las etiquetas de K-means no tienen significado ordinal.

## Conciliación independiente

- Hash canónico de `gold.vw_serie_semanal` (156 filas): `7A8E247A6F2A0E0F0A9FD75B50A442E82492CBAC611A3FB435C3236CC806FE5E` en ambas bases.
- Pronósticos operativos/aislados: 78/78 claves y valores coincidentes.
- Predicciones del árbol: 52.919/52.919 claves, clases y probabilidades coincidentes; cero duplicados y cero nulos inválidos.
- K-means: 190/190 claves DOT y características coincidentes; diferencia únicamente de etiquetas y de sensibilidad histórica (ARI mínimo operativo 0,95696 frente a 0,97840 aislado; silhouette de K=2 idéntico).
- Las diferencias de sensibilidad se conservan como diferencia legítima de ejecución y no alteran la selección K=2 ni la composición semántica de los grupos.

## Power BI y DAX

El MCP conectó el proceso local `PBIDesktop` con ventana `INF432_PF_GrupoBala_Informes` en `localhost:54074`. La inspección en vivo confirmó 17 tablas, 19 relaciones, 53 medidas y modo Import. Las cinco páginas del PBIR son `Resumen`, `Puntualidad`, `Pronóstico`, `Invierno` y `Rutas`. Las particiones TMDL inspeccionadas consultan exclusivamente objetos `gold.*` de `DW_INF432_Bala`.

Consulta DAX ejecutada sobre el modelo activo:

```dax
EVALUATE ROW("Vuelos programados", [Vuelos programados], "Evaluables", [Evaluables], "Puntuales", [Puntuales], "A15", [A15], "Cancelaciones", [Cancelaciones], "Tasa de cancelación", [Tasa de cancelación], "Desvíos", [Desvíos], "Predicciones árbol", [Predicciones], "Rutas", [Rutas], "Silueta", [Silueta])
```

Resultado real: 651.051; 640.193; 559.195; 0,8734787791; 9.683; 0,0148728748; 1.175; 52.919; 190; 0,4270146925.

Consulta adicional: 36 meses, 14 aerolíneas, 78 filas de `Pronosticos`, grupos Power BI 133/57, ARI medio 0,9865184 y ARI mínimo histórico importado 0,9569597. El PBIX es Import y conserva la instantánea histórica de Oro; no se actualizó con la base aislada.

Referencia histórica de la instantánea de aceptación de Etapa 2: PBIX de 10.750.793 bytes, SHA-256 `ED0540E20D88AB28A913948E768835FB65C7732120A63855038A8E7590F3AFC4`.

Referencia histórica de esa instantánea: PDF de 542.231 bytes, SHA-256 `E02333B861282CC706EB0583E7A55ED8D8A73FDF8E59249D41130746BE14256E`. Los artefactos oficiales actuales, corregidos después de esta aceptación, están documentados en `powerbi/EVIDENCIAS_POWERBI_FINAL.md`.

## Advertencias y estado

No hubo errores de ejecución. Prophet informó que Plotly no estaba instalado para gráficos interactivos; las figuras estáticas requeridas se generaron correctamente. El árbol mostró una advertencia de deprecación de `Series.dt.dayofweek`; no alteró el resultado. Dos consultas auxiliares iniciales usaron nombres de columnas incorrectos y fueron corregidas antes de interpretar resultados; no corresponden a defectos del proyecto.

Estado técnico: `CORREGIDO Y VERIFICADO` para la ejecución aislada de los cuatro algoritmos, persistencia, comparación temporal y conciliación. La aprobación docente específica y la licencia BTS/TranStats siguen fuera del alcance de esta instantánea; la actualización posterior del PBIX Import se verificó en el cierre de Etapa 3 y no se atribuye a esta ejecución histórica.

## Complemento de cierre

La conciliación funcional adicional, la diferencia 13/14 aerolíneas, la revisión de fuga del árbol y la inspección de la permutación K-means están documentadas en [CIERRE_CONCILIACION_E2_20261207.md](CIERRE_CONCILIACION_E2_20261207.md). Las consultas reproducibles están en `consultas_sql_e2_20261207.sql` y `consultas_dax_e2_20261207.dax`; las definiciones SQL y los fragmentos de `comun.py` se conservan en los archivos homónimos. El inventario físico de cierre está en `INVENTARIO_FISICO_E2_CIERRE_20261207.md`. El manifiesto de este complemento se mantiene separado del manifiesto de la instantánea inicial para no alterar su hash histórico.
