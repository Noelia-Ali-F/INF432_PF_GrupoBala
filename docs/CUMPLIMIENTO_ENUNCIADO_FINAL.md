# Cumplimiento final del enunciado oficial · INF432 GrupoBala

Fecha de revisión: 07/12/2026. La fuente de autoridad es `Referencias/INF432_PF_Enunciado.docx`. Las plantillas consultadas son `Referencias/INF432_PF_Plantilla_Informe.docx` y `Referencias/INF432_PF_Plantilla_Diapositivas.pptx`. Este documento registra una revisión estática del clon local después de corregir las rutas documentales. No ejecuta ETL, notebooks ni SQL Server.

## Criterio de lectura

`CUMPLE` significa que el requisito está respaldado por un archivo, una evidencia o una verificación del historial. `CUMPLE CON SALVEDAD` indica que el núcleo técnico está documentado, pero existe una limitación real. `PENDIENTE DE CONFIRMACIÓN DOCENTE` se usa cuando el enunciado deja la decisión al docente o cuando falta un dato externo. `NO CUMPLE` se reserva para una condición observable que no está satisfecha.

## Requisitos técnicos R1–R9

| ID y fuente oficial | Requisito obligatorio | Evidencia comprobada | Estado inicial | Corrección o verificación | Estado final | Impacto o salvedad |
|---|---|---|---|---|---|---|
| R1, `5 p. 4` y Anexo B | Al menos tres decisiones, con decisor, frecuencia, KPI con fórmula, pregunta analítica, datos Oro y técnica. Cada algoritmo y página debe apuntar a una fila. | Informe técnico §2.1 y Tabla 2, `docs/INF432_PF_GrupoBala_Anexo_A.docx/.pdf`, `docs/arquitectura_fase2.md`. | Implementado | Se cotejaron D1–D4 con las consultas, notebooks y páginas; la ficha oficial quedó estructurada y sin aprobación inventada. | CUMPLE | La aprobación del tema del Anexo A todavía no aparece como aceptación docente publicada. |
| R2, `5 p. 4` y §3 | Base propia en SQL Server, esquemas Bronce/Plata/Oro/control. Cada fuente llega a Bronce por procedimiento y sin limpieza. | `sql/00_base_y_esquemas/`, `sql/01_bronze/`, `sql/instalar.sql`, `docs/evidencias/cargas.jsonl`, `docs/mapeo_columnas.md`, `docs/auditoria_final/VERIFICACION_CRITERIO_C07.md`. | Implementado | Se verificaron los procedimientos de Bronce y la separación de selección previa, extracción y transformación. | CUMPLE CON SALVEDAD | SLC, período y proyección se seleccionan antes de Bronce. C-07 queda documentado y pendiente de confirmación docente. |
| R3, `5 p. 4 | Procedimiento de Plata, tipado, estandarización, duplicados con regla documentada, inválidos registrados y cifras de control. | `sql/02_silver/`, `docs/perfil_calidad.md`, `docs/evidencias/perfil_reglas.log`, `docs/evidencias/rechazos-cargas.csv`. | Implementado | Se revisaron reglas y rechazos de las dos cargas. | CUMPLE | Los ceros documentados son resultados verificados, no supuestos. |
| R4, `5 p. 4 y Anexo B | Oro con grano, estrella, al menos un hecho y cuatro dimensiones, fecha generada, sustitutas, desconocido, FK, índices, carga reejecutable, SCD y diccionario. | `sql/03_gold/`, `docs/diccionario_datos.md`, `docs/evidencias/catalogo-columnas-oro.csv`, `docs/evidencias/indices-oro.csv`, `docs/evidencias/reconstruccion/`. | Implementado | Se cotejaron cinco hechos, trece dimensiones, 34 tablas físicas y 24 FK en Oro. | CUMPLE | El quinto hecho es inventario de pistas y respalda la decisión D4. |
| R5, `5 p. 4 | Mínimo cinco consultas sobre Oro, con OLAP/subtotales y funciones de ventana, relacionadas con la matriz. | `sql/04_consultas/01_analiticas.sql`, `docs/evidencias/consultas-sql.log`, `docs/cifras_verificadas.md`. | Implementado | Se verificaron ocho consultas y sus resultados conservados. | CUMPLE | Los resultados son la instantánea histórica documentada. |
| R6, `5 p. 4 y `5.1–5.2 | Prophet y ARIMA sobre la misma serie y prueba, más dos algoritmos distintos, con evaluación, interpretación, persistencia en Oro y descomposición. | `mineria/01_prophet.ipynb` a `04_kmeans.ipynb`, `mineria/requirements.txt`, `docs/evidencias/metricas-oro.csv`, `pronosticos-oro.csv`, `ejecuciones-modelos-oro.csv`, `docs/evidencias/reconstruccion/`. | Implementado | Se cotejaron 156 semanas, 13 semanas de prueba, 78 pronósticos totales, 52.919 predicciones y 190 segmentos. | CUMPLE CON SALVEDAD | La reconstrucción aislada registró seis diferencias de sensibilidad de K-means. El corte histórico termina en marzo de 2022. |
| R7, `5 p. 4 y Anexo B | Power BI conectado solo a Oro, modelo estrella, DAX propio, cinco páginas, decisiones visibles, pronósticos y otros algoritmos. | `powerbi/INF432_PF_GrupoBala_Informes.pbix`, PDF, PBIP/PBIR/TMDL, `powerbi/MEDIDAS_DAX.md`, siete PNG, `docs/evidencias/powerbi/`. | Implementado | Se verificaron 17 tablas, 19 relaciones, 53 medidas, ocho controles DAX–SQL y el hash del PBIX publicado. | CUMPLE CON SALVEDAD | El PBIX Import ya está publicado. La licencia específica de cada descarga BTS no se confirmó de forma individual; no se encontró una prohibición demostrada. El PDF conserva tres limitaciones visuales menores. |
| R8, `5 p. 4` | Cada decisión termina en respuesta, recomendación, impacto, puesta en marcha y monitoreo de cargas y modelos. | Informe técnico §9 y Tabla 24, Anexo A, diapositivas 16–17. | Implementado | Se cotejaron recomendaciones D1–D4 y frecuencias documentadas. | CUMPLE | La efectividad real de las recomendaciones requiere seguimiento posterior al corte histórico. |
| R9, `5 p. 4 y Anexo B | Tres capas reconstruibles desde base vacía y notebooks ejecutables de principio a fin, con semillas y rutas relativas. | `docs/evidencias/reconstruccion/aislamiento.json`, `carga-1.log`, `carga-2.log`, `comparacion-reproduccion.json`, `mineria/`. | Implementado | Se verificaron evidencias de la base aislada, dos cargas y preservación por hashes. | CUMPLE CON SALVEDAD | La ejecución reproducible depende de una instancia aislada, insumos autorizados y versiones documentadas. Esta revisión no repitió la ejecución. |

## Lista oficial del Anexo B

| Nº | Comprobación del enunciado | Estado | Evidencia o motivo |
|---:|---|---|---|
| 1 | Matriz con al menos tres decisiones, decisor, frecuencia y KPI | CUMPLE | Informe técnico §2.1/Tabla 2 y `docs/INF432_PF_GrupoBala_Anexo_A.docx/.pdf`. |
| 2 | Dos o más fuentes heterogéneas, APA y sin PII | CUMPLE CON SALVEDAD | BTS/ClickHouse, OurAirports y NOAA están citadas. La licencia individual de TranStats no está confirmada. |
| 3 | Tres esquemas separados y procedimiento por capa | CUMPLE | Scripts de `sql/00` a `sql/03` y `sql/instalar.sql`. |
| 4 | Bronce sin cambios, limpieza en Plata y rechazos registrados | CUMPLE CON SALVEDAD | La extracción se filtra antes de Bronce por alcance documentado. C-07 requiere confirmación docente. |
| 5 | Cinco a diez hechos y doce a quince dimensiones, fecha incluida | CUMPLE | Cinco hechos y trece dimensiones verificadas. |
| 6 | Dos cargas consecutivas sin duplicar | CUMPLE | `docs/evidencias/reconstruccion/carga-1.log`, `carga-2.log` y `preservacion-operativa.json`. |
| 7 | Cifras de control Bronce–Plata–Oro conciliadas | CUMPLE | `docs/evidencias/reconstruccion/tablas-carga-1.csv`, `tablas-carga-2.csv`, `medidas-cargas.csv`. |
| 8 | Cinco consultas analíticas con subtotales y ventanas | CUMPLE | Ocho consultas en `sql/04_consultas/01_analiticas.sql`. |
| 9 | Prophet y ARIMA sobre la misma serie y comparación, con explicación de Prophet | CUMPLE | Notebooks, informe `7 y métricas persistidas. |
| 10 | Dos algoritmos adicionales con métricas | CUMPLE | Árbol de decisión y K-means, con sus gráficos y resultados. |
| 11 | Minería persistida en Oro y visible en Power BI | CUMPLE | Persistencia, PBIR y PBIX Import publicado; los resultados se visualizan en las páginas verificadas. |
| 12 | Cinco páginas, solo Oro y decisión por página | CUMPLE CON SALVEDAD | PDF, PBIX, PBIR y ocho conciliaciones verificadas. Se conserva la salvedad documental sobre licencia específica; las tres limitaciones visuales menores permanecen. |
| 13 | Recomendación, impacto y monitoreo por decisión | CUMPLE | Informe, matriz y diapositivas. |
| 14 | Reconstrucción aislada y notebooks de principio a fin | CUMPLE CON SALVEDAD | Evidencias históricas de la ejecución aislada. No se repitió en este cierre. |
| 15 | Estructura, README, commits de todos y etiqueta `entrega-final` | EN CIERRE | Estructura, README e historial verificable de los tres integrantes están comprobados; la etiqueta se creará únicamente después de publicar el commit definitivo y verificar el clon limpio. |

## Rúbrica y posibles descuentos

| Criterio oficial | Puntos | Estado sustentado |
|---|---:|---|
| 1. Problema y requerimientos | 10 | CUMPLE, sujeto a aprobación externa del tema. |
| 2. Bronce y Plata | 12 | CUMPLE CON SALVEDAD por C-07. |
| 3. Oro | 14 | CUMPLE. |
| 4. Consultas SQL | 5 | CUMPLE. |
| 5a. Prophet | 12 | CUMPLE. |
| 5b. ARIMA y comparación | 8 | CUMPLE. |
| 5c. Otros dos algoritmos | 10 | CUMPLE CON SALVEDAD por sensibilidad de K-means. |
| 6. Power BI | 12 | CUMPLE CON SALVEDAD por la disponibilidad del PBIX y tres detalles visuales. |
| 7. Decisiones y despliegue | 5 | CUMPLE. |
| 8. Repositorio, documento y reproducibilidad | 7 | CUMPLE CON SALVEDAD: falta etiqueta y confirmación del acceso docente. |
| 9. Defensa oral individual | 5 | PENDIENTE DE EVALUACIÓN DOCENTE. |

Los descuentos oficiales incluyen ausencia de repositorio o acceso, etiqueta fuera de plazo, falta de integrantes con commits, falta de Prophet o ARIMA, menos de dos algoritmos, capas no separadas, menos de cinco páginas, requisito técnico mínimo incumplido, o falta de reproducibilidad. Este documento no calcula una nota ni declara aprobación docente. La fecha límite indicada por el enunciado es la del cronograma, y el proyecto registra 07/12/2026 como fecha actual de cierre documental frente al 06/12/2026 mencionado en las instrucciones recibidas. La hora exacta no aparece en el enunciado proporcionado.

## Estructura final comprobada

| Requisito | Ruta local preparada |
|---|---|
| Raíz | `README.md`, `.gitignore`, `.env.example` |
| SQL | `sql/00_base_y_esquemas/`, `01_bronze/`, `02_silver/`, `03_gold/`, `04_consultas/`, `sql/ejecutar_todo.sql` |
| ETL | `etl/fuentes.py`, `etl/cargar.py` |
| Minería | `mineria/requirements.txt`, cuatro notebooks y `comun.py` |
| Power BI | `powerbi/INF432_PF_GrupoBala_Informes.pbix`, PDF, PBIP, PBIR, TMDL, DAX y evidencias. El PBIX Import está publicado con SHA-256 verificado. |
| Documentos | `docs/INF432_PF_GrupoBala_Informe.docx/.pdf`, `docs/INF432_PF_GrupoBala_Bitacora_ETL.pdf`, `docs/INF432_PF_GrupoBala_Diapositivas.pptx/.pdf` |
| Soporte | `docs/informe/AUDITORIA_INFORME_FINAL.md`, `docs/diapositivas/AUDITORIA_DIAPOSITIVAS_FINAL.md`, evidencias y documentación técnica |

`data/raw/` y `data/processed/` permanecen fuera del control de versiones por tamaño y redistribución. El README documenta las descargas, el manifiesto y la regeneración. No se crean carpetas vacías para simular cumplimiento.

## Nomenclatura

El identificador oficial utilizado por el grupo es `GrupoBala`; no existe un número G## adicional que deba inventarse o quedar pendiente. Las rutas preparadas son `INF432_PF_GrupoBala_Informes.pbix`, `INF432_PF_GrupoBala_Informes.pdf`, `INF432_PF_GrupoBala_Informe.docx/.pdf`, `INF432_PF_GrupoBala_Bitacora_ETL.pdf` y `INF432_PF_GrupoBala_Diapositivas.pptx/.pdf`. El Anexo A conserva este identificador en el campo oficial de número de grupo.

## Correcciones ejecutadas en este cierre

- Se corrigió la explicación de F2 y F3 para indicar que F2 puede tener varias filas por vuelo debido a las causas, y que las consultas agregan o cuentan claves distintas.
- Se conserva el historial previo y se añadió el commit de publicación del PBIX sin reescribir aportes anteriores.
- Se movieron los cinco entregables académicos obligatorios a `docs/` con sus nombres definitivos.
- Se actualizó README con las rutas nuevas y el estado del PBIX.
- Se publicó `powerbi/INF432_PF_GrupoBala_Informes.pbix`, 10.760.442 bytes, SHA-256 `AC78ED75130644E29044D1EE8486813FA3657AF41ACA7470752A51C871774EBB`.
- Se generó el Anexo A conforme a la estructura exacta del enunciado, en `docs/INF432_PF_GrupoBala_Anexo_A.docx` y `.pdf`; la casilla de aprobación permanece sin marcar por falta de evidencia docente.
- Se documentó C-07 en `docs/auditoria_final/VERIFICACION_CRITERIO_C07.md`, distinguiendo alcance de extracción, Bronce sin limpieza y transformaciones de Plata.
- Se conservaron las salvedades de licencia BTS, C-07, sensibilidad de K-means, corte histórico y limitaciones visuales.

## Pendientes obligatorios o externos

1. Subir el Anexo A al aula virtual y conservar la respuesta del docente; no se afirma aprobación mientras no exista evidencia.
2. Mantener documentada la salvedad: la licencia individual de cada descarga TranStats no fue confirmada; no se encontró una prohibición demostrada y no se afirma aprobación docente.
3. Verificar la cuenta o modalidad de acceso del docente. El usuario no aparece en el enunciado.
4. Crear y verificar `entrega-final` únicamente tras publicar el commit definitivo y clonar la etiqueta.
5. Realizar la defensa oral individual y la evaluación docente.
