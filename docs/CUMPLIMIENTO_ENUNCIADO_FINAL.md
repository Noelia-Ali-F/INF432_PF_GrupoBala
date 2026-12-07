# Cumplimiento final del enunciado oficial · INF432 GrupoBala

Fecha de revisión: 07/12/2026. La fuente de autoridad es `Referencias/INF432_PF_Enunciado.docx`. Las plantillas consultadas son `Referencias/INF432_PF_Plantilla_Informe.docx` y `Referencias/INF432_PF_Plantilla_Diapositivas.pptx`. Este documento distingue la aceptación R9 (`DW_INF432_Bala_Aceptacion_E1_R9_20261207`, tres cargas efectivas) de la reconstrucción aislada R2/R3 y de la base operativa; no se recargaron datos durante este cierre documental.

## Criterio de lectura

`CUMPLE` significa que el requisito está respaldado por un archivo, una evidencia o una verificación del historial. `CUMPLE CON SALVEDAD` indica que el núcleo técnico está documentado, pero existe una limitación real. `PENDIENTE DE CONFIRMACIÓN DOCENTE` se usa cuando el enunciado deja la decisión al docente o cuando falta un dato externo. `NO CUMPLE` se reserva para una condición observable que no está satisfecha.

## Requisitos técnicos R1–R9

| ID y fuente oficial | Requisito obligatorio | Evidencia comprobada | Estado inicial | Corrección o verificación | Estado final | Impacto o salvedad |
|---|---|---|---|---|---|---|
| R1, `5 p. 4` y Anexo B | Al menos tres decisiones, con decisor, frecuencia, KPI con fórmula, pregunta analítica, datos Oro y técnica. Cada algoritmo y página debe apuntar a una fila. | Informe técnico §2.1 y Tabla 2, `docs/INF432_PF_GrupoBala_Anexo_A.docx/.pdf`, `docs/arquitectura_fase2.md`. | Implementado | Se cotejaron D1–D4 con las consultas, notebooks y páginas; la ficha oficial quedó estructurada y sin aprobación inventada. | CUMPLE | La aprobación del tema del Anexo A todavía no aparece como aceptación docente publicada. |
| R2, `5 p. 4` y §3 | Base propia en SQL Server, esquemas Bronce/Plata/Oro/control. Cada fuente llega a Bronce por procedimiento y sin limpieza. | `sql/00_base_y_esquemas/`, `sql/01_bronze/`, `sql/instalar.sql`, `docs/evidencias/reconstruccion/r9_20261207/`, `docs/auditoria_final/VERIFICACION_CRITERIO_C07.md`. | Implementado con salvedad | En la aceptación R9 se verificaron tres cargas efectivas (`run_id` 1, 2 y 4), 18/18 tablas equivalentes y la conservación de los extractos FixedString sin limpieza en Bronce. | CUMPLE | El escenario SLC, período y proyección son la delimitación del dataset elegida por el grupo; no son una transformación de calidad. No existe una aceptación docente específica publicada. |
| R3, `5 p. 4` | Procedimiento de Plata, tipado, estandarización, duplicados con regla documentada, inválidos registrados y cifras de control. | `sql/02_silver/`, `docs/perfil_calidad.md`, `docs/evidencias/reconstruccion/r9_20261207/`, `docs/auditoria_final/VERIFICACION_R2_R3_20261207.md`. | Implementado | La aceptación R9 conserva por carga 242 rechazos de calidad, 102.619 exclusiones de alcance y 380 diagnósticos; la clasificación se separa de la normalización de Plata. | CUMPLE | No existe una aceptación docente específica publicada; no queda pendiente técnico en Plata. |
| R4, `5 p. 4 y Anexo B` | Oro con grano, estrella, al menos un hecho y cuatro dimensiones, fecha generada, sustitutas, desconocido, FK, índices, carga reejecutable, SCD y diccionario. | `sql/03_gold/`, `docs/diccionario_datos.md`, `docs/evidencias/catalogo-columnas-oro.csv`, `docs/evidencias/indices-oro.csv`, `docs/evidencias/reconstruccion/r2r3-catalogo-20261207.json`. | Implementado | Se cotejaron cinco hechos, trece dimensiones, 35 tablas físicas, 257 columnas, 27 FK y 48 índices en la implementación corregida. | CUMPLE | El quinto hecho es inventario de pistas y respalda la decisión D4. |
| R5, `5 p. 4` | Mínimo cinco consultas sobre Oro, con OLAP/subtotales y funciones de ventana, relacionadas con la matriz. | `sql/04_consultas/01_analiticas.sql`, `docs/evidencias/consultas-sql.log`, `docs/cifras_verificadas.md`. | Implementado | Se verificaron ocho consultas y sus resultados conservados. | CUMPLE | Los resultados son la instantánea histórica documentada. |
| R6, `5 p. 4 y 5.1–5.2` | Prophet y ARIMA sobre la misma serie y prueba, más dos algoritmos distintos, con evaluación, interpretación, persistencia en Oro y descomposición. | `mineria/01_prophet.ipynb` a `04_kmeans.ipynb`, `mineria/requirements.txt`, `docs/evidencias/metricas-oro.csv`, `pronosticos-oro.csv`, `ejecuciones-modelos-oro.csv`, `docs/evidencias/reconstruccion/`. | Implementado | Se cotejaron 156 semanas, 13 semanas de prueba, 78 pronósticos totales, 52.919 predicciones y 190 segmentos. | CUMPLE CON SALVEDAD | La reconstrucción aislada registró seis diferencias de sensibilidad de K-means. El corte histórico termina en marzo de 2022. |
| R7, `5 p. 4 y Anexo B` | Power BI conectado solo a Oro, modelo estrella, DAX propio, cinco páginas, decisiones visibles, pronósticos y otros algoritmos. | `powerbi/INF432_PF_GrupoBala_Informes.pbix`, PDF, PBIP/PBIR/TMDL, `powerbi/MEDIDAS_DAX.md`, siete PNG, `docs/evidencias/powerbi/`, `docs/evidencias/github/HASHES_ARTIFACTS_ETAPA4.txt`. | Implementado | Se verificaron 17 tablas, 19 relaciones, 53 medidas, ocho controles DAX–SQL, PBIX Import y PDF de cinco páginas; ambos hashes coinciden con `main` remoto. | CUMPLE CON SALVEDAD | La licencia específica de cada descarga BTS no se confirmó de forma individual; la presencia del PBIX publicado no constituye autorización de redistribución. Se conserva únicamente el desplazamiento interno de tablas detalladas. |
| R8, `5 p. 4` | Cada decisión termina en respuesta, recomendación, impacto, puesta en marcha y monitoreo de cargas y modelos. | Informe técnico §9 y Tabla 24, Anexo A, diapositivas 16–17. | Implementado | Se cotejaron recomendaciones D1–D4 y frecuencias documentadas. | CUMPLE | La efectividad real de las recomendaciones requiere seguimiento posterior al corte histórico. |
| R9, `5 p. 4 y Anexo B` | Tres capas reconstruibles desde base vacía y notebooks ejecutables de principio a fin, con semillas y rutas relativas. | `docs/evidencias/reconstruccion/r9_20261207/`, `docs/auditoria_final/VERIFICACION_R2_R3_20261207.md`, `r2r3-mineria-20261207.log`, `mineria/`. | Implementado | La aceptación R9 registra tres cargas efectivas y 18/18 tablas equivalentes; la reconstrucción R2/R3 separada registra dos cargas y cuatro notebooks contra Oro en copias temporales. | CUMPLE CON SALVEDAD | La ejecución reproducible depende de insumos autorizados, dependencias fijadas y una instancia aislada; K-means conserva la sensibilidad documentada. |

## Lista oficial del Anexo B

| Nº | Comprobación del enunciado | Estado | Evidencia o motivo |
|---:|---|---|---|
| 1 | Matriz con al menos tres decisiones, decisor, frecuencia y KPI | CUMPLE | Informe técnico §2.1/Tabla 2 y `docs/INF432_PF_GrupoBala_Anexo_A.docx/.pdf`. |
| 2 | Dos o más fuentes heterogéneas, APA y sin PII | CUMPLE CON SALVEDAD | BTS/ClickHouse, OurAirports y NOAA están citadas. La licencia individual de TranStats no está confirmada. |
| 3 | Tres esquemas separados y procedimiento por capa | CUMPLE | Scripts de `sql/00` a `sql/03` y `sql/instalar.sql`. |
| 4 | Bronce sin cambios, limpieza en Plata y rechazos registrados | CUMPLE | La extracción se delimita al dataset autorizado; los NUL se normalizan en Plata y `etl.rechazo_fuente` conserva las reglas. No se confunde el alcance analítico con limpieza. |
| 5 | Cinco a diez hechos y doce a quince dimensiones, fecha incluida | CUMPLE | Cinco hechos y trece dimensiones verificadas. |
| 6 | Dos cargas consecutivas sin duplicar | CUMPLE | R2/R3: `docs/evidencias/reconstruccion/carga-1.log`, `carga-2.log` y `preservacion-operativa.json`; R9: tres cargas efectivas con 18/18 hashes equivalentes. |
| 7 | Cifras de control Bronce–Plata–Oro conciliadas | CUMPLE | `docs/evidencias/reconstruccion/tablas-carga-1.csv`, `tablas-carga-2.csv`, `medidas-cargas.csv`. |
| 8 | Cinco consultas analíticas con subtotales y ventanas | CUMPLE | Ocho consultas en `sql/04_consultas/01_analiticas.sql`. |
| 9 | Prophet y ARIMA sobre la misma serie y comparación, con explicación de Prophet | CUMPLE | Notebooks `mineria/`, sección 7 del informe y métricas persistidas en Oro. |
| 10 | Dos algoritmos adicionales con métricas | CUMPLE | Árbol de decisión y K-means, con sus gráficos y resultados. |
| 11 | Minería persistida en Oro y visible en Power BI | CUMPLE | Persistencia, PBIR y PBIX Import local validado; los resultados se visualizan en las páginas verificadas. |
| 12 | Cinco páginas, solo Oro y decisión por página | CUMPLE CON SALVEDAD | PDF, PBIX, PBIR y ocho conciliaciones verificadas. Se conserva la salvedad documental sobre licencia específica; queda únicamente el desplazamiento interno de tablas detalladas en el PDF exportado. |
| 13 | Recomendación, impacto y monitoreo por decisión | CUMPLE | Informe, matriz y diapositivas. |
| 14 | Reconstrucción aislada y notebooks de principio a fin | CUMPLE CON SALVEDAD | Base `DW_INF432_Bala_R2R3_Prueba_20261207_v2`, dos cargas y cuatro notebooks ejecutados en copias temporales; se conserva la salvedad de sensibilidad de K-means. |
| 15 | Estructura, README, commits de todos y etiqueta `entrega-final` | CUMPLE CON SALVEDAD | La estructura, el README, el historial de los tres integrantes y la etiqueta `entrega-final` están comprobados. Los PR #5, #6 y #7 están integrados en `main` (`ea3dade15c9abeddf6bd89d081c31e088efae9c0`), con cuatro ramas y tres colaboradores. El repositorio es público y accesible; si se cambiara a privado, habría que agregar al docente como colaborador. La etiqueta `entrega-final` se actualizará exclusivamente al commit final de esta publicación; las correcciones documentales se incorporan en ese commit. |

## Rúbrica y posibles descuentos

| Criterio oficial | Puntos | Estado sustentado |
|---|---:|---|
| 1. Problema y requerimientos | 10 | CUMPLE, sujeto a aprobación externa del tema. |
| 2. Bronce y Plata | 12 | CUMPLE; el dataset SLC está delimitado por elección autorizada y no existe una aceptación docente específica publicada. |
| 3. Oro | 14 | CUMPLE. |
| 4. Consultas SQL | 5 | CUMPLE. |
| 5a. Prophet | 12 | CUMPLE. |
| 5b. ARIMA y comparación | 8 | CUMPLE. |
| 5c. Otros dos algoritmos | 10 | CUMPLE CON SALVEDAD por sensibilidad de K-means. |
| 6. Power BI | 12 | CUMPLE CON SALVEDAD por la disponibilidad del PBIX y tres detalles visuales. |
| 7. Decisiones y despliegue | 5 | CUMPLE. |
| 8. Repositorio, documento y reproducibilidad | 7 | CUMPLE CON SALVEDAD: el repositorio es público y accesible, la etiqueta existe y se actualizará al commit final; no se requiere el usuario GitHub del docente mientras permanezca público. Las correcciones documentales se incorporan en el commit final de esta etapa. |
| 9. Defensa oral individual | 5 | PENDIENTE DE EVALUACIÓN DOCENTE. |

Los descuentos oficiales incluyen ausencia de repositorio o acceso, etiqueta fuera de plazo, falta de integrantes con commits, falta de Prophet o ARIMA, menos de dos algoritmos, capas no separadas, menos de cinco páginas, requisito técnico mínimo incumplido, o falta de reproducibilidad. Este documento no calcula una nota ni declara aprobación docente. La fecha límite indicada por el enunciado es la del cronograma, y el proyecto registra 07/12/2026 como fecha actual de cierre documental frente al 06/12/2026 mencionado en las instrucciones recibidas. La hora exacta no aparece en el enunciado proporcionado.

## Estructura final comprobada

| Requisito | Ruta local preparada |
|---|---|
| Raíz | `README.md`, `.gitignore`, `.env.example` |
| SQL | `sql/00_base_y_esquemas/`, `01_bronze/`, `02_silver/`, `03_gold/`, `04_consultas/`, `sql/ejecutar_todo.sql` |
| ETL | `etl/fuentes.py`, `etl/cargar.py` |
| Minería | `mineria/requirements.txt`, cuatro notebooks y `comun.py` |
| Power BI | `powerbi/INF432_PF_GrupoBala_Informes.pbix`, PDF, PBIP, PBIR, TMDL, DAX y evidencias. El PBIX Import está validado localmente con SHA-256 verificado; su publicación remota no se realizó en este cierre. |
| Documentos | `docs/INF432_PF_GrupoBala_Informe.docx/.pdf`, `docs/INF432_PF_GrupoBala_Bitacora_ETL.pdf`, `docs/INF432_PF_GrupoBala_Diapositivas.pptx/.pdf` |
| Soporte | `docs/informe/AUDITORIA_INFORME_FINAL.md`, `docs/diapositivas/AUDITORIA_DIAPOSITIVAS_FINAL.md`, evidencias y documentación técnica |

`data/raw/` y `data/processed/` permanecen fuera del control de versiones por tamaño y redistribución. El README documenta las descargas, el manifiesto y la regeneración. No se crean carpetas vacías para simular cumplimiento.

## Nomenclatura

El identificador oficial utilizado por el grupo es `GrupoBala`; no existe un número G## adicional que deba inventarse o quedar pendiente. Las rutas preparadas son `INF432_PF_GrupoBala_Informes.pbix`, `INF432_PF_GrupoBala_Informes.pdf`, `INF432_PF_GrupoBala_Informe.docx/.pdf`, `INF432_PF_GrupoBala_Bitacora_ETL.pdf` y `INF432_PF_GrupoBala_Diapositivas.pptx/.pdf`. El Anexo A conserva este identificador en el campo oficial de número de grupo.

## Correcciones ejecutadas en este cierre

- Se corrigió la explicación de F2 y F3 para indicar que F2 puede tener varias filas por vuelo debido a las causas, y que las consultas agregan o cuentan claves distintas.
- Se conserva el historial previo; no se realizaron operaciones Git durante este cierre de Power BI. El PBIX validado queda como entregable local de esta carpeta.
- Se movieron los cinco entregables académicos obligatorios a `docs/` con sus nombres definitivos.
- Se actualizó README con las rutas nuevas y el estado del PBIX.
- Se verificó localmente `powerbi/INF432_PF_GrupoBala_Informes.pbix`, 10.754.154 bytes, SHA-256 `5F3042929EC4141C5D13DAF854A8AC0DA0F074384258B8DC8FE289DA8951A1C4`, junto con el PDF corregido de cinco páginas (544.005 bytes, SHA-256 `3B9599EEE6E22BDB5E07DB0C80F9CE17A4E0910B5D7D83992B9AEBC473C7206E`). El respaldo del PBIX anterior conserva el SHA `ED0540E20D88AB28A913948E768835FB65C7732120A63855038A8E7590F3AFC4` fuera del repositorio.
- Se generó el Anexo A conforme a la estructura exacta del enunciado, en `docs/INF432_PF_GrupoBala_Anexo_A.docx` y `.pdf`; la casilla de aprobación permanece sin marcar por falta de evidencia docente.
- Se documentó C-07 en `docs/auditoria_final/VERIFICACION_CRITERIO_C07.md`, distinguiendo alcance de extracción, Bronce sin limpieza y transformaciones de Plata.
- Se corrigió el lector NOAA para usar las posiciones oficiales del bloque diario, se persistieron rechazos y diagnósticos en `etl.rechazo_fuente`, se ejecutaron dos cargas en `DW_INF432_Bala_R2R3_Prueba_20261207_v2` y, tras respaldo, se instaló la estructura de control equivalente en `DW_INF432_Bala` sin backfill histórico.
- Se ejecutaron copias temporales de los cuatro notebooks contra Oro; los resultados persistidos fueron 5 ejecuciones, 40 métricas, 78 pronósticos, 52.919 predicciones y 190 segmentos.
- Se conservaron la falta de confirmación de licencia BTS, la falta de aceptación docente específica de C-07, la sensibilidad de K-means, el corte histórico y las limitaciones visuales.

## Pendientes obligatorios o externos

1. Subir el Anexo A al aula virtual y conservar la respuesta del docente; no se afirma aprobación mientras no exista evidencia.
2. Mantener documentada la salvedad: la licencia individual de cada descarga TranStats no fue confirmada; no se encontró una prohibición demostrada y no se afirma aprobación docente.
3. El repositorio se mantiene público y accesible para revisión. Solo si se cambia a privado será necesario obtener el usuario del docente y agregarlo como colaborador; el enunciado no exige identificarlo mientras el repositorio sea público.
4. La etiqueta `entrega-final` ya existe y apunta al commit publicado `c9dd075a3e92946f9b4985d0db114df226b57c4a`; no se recrea ni se mueve durante esta revisión. Si se publica un futuro commit documental, debe decidirse expresamente si corresponde actualizar la referencia evaluable.
5. Realizar la defensa oral individual y la evaluación docente.
6. Si se desea que la base operativa histórica también persista `etl.rechazo_fuente`, ejecutar una recarga futura expresamente autorizada; esta revisión dejó `DW_INF432_Bala` intacta.
