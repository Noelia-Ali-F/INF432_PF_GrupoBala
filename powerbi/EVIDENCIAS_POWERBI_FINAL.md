# Evidencias Power BI — cierre de Etapa 3

## Artefactos definitivos

- **PBIX principal corregido:** `powerbi/INF432_PF_GrupoBala_Informes.pbix`. Tamaño: **10.754.154 bytes**. SHA-256: `5F3042929EC4141C5D13DAF854A8AC0DA0F074384258B8DC8FE289DA8951A1C4`. Se obtuvo desde el PBIP corregido, se reabrió y se comprobó en Power BI Desktop; el PBIX original previo se conserva fuera del repositorio con el SHA `ED0540E20D88AB28A913948E768835FB65C7732120A63855038A8E7590F3AFC4`.
- **PDF exportado desde el PBIX corregido:** `powerbi/INF432_PF_GrupoBala_Informes.pdf`, 5 páginas, 544.005 bytes, SHA-256 `3B9599EEE6E22BDB5E07DB0C80F9CE17A4E0910B5D7D83992B9AEBC473C7206E`.
- **Editable:** `INF432_PF_GrupoBala.pbip`, `INF432_PF_GrupoBala.Report` y `INF432_PF_GrupoBala.SemanticModel`. La validación PBIR terminó con 0 errores; en la comprobación local final se registraron 9 advertencias, todas por esquemas JSON remotos no descargables.

## Validación del modelo y conexión

- 17 tablas, 19 relaciones activas y 53 medidas DAX.
- Modo Import; las particiones consultan exclusivamente `gold` de `DW_INF432_Bala` mediante conexión local de solo lectura.
- El modelo real fue inspeccionado en Power BI Desktop y sus cifras se conciliaron con SQL Server.

| Indicador | SQL | DAX | Estado |
|---|---:|---:|---|
| Vuelos programados | 651.051 | 651.051 | Coincide |
| Llegadas evaluables | 640.193 | 640.193 | Coincide |
| Llegadas puntuales | 559.195 | 559.195 | Coincide |
| A15 | 87,3478779 % | 87,3478779 % | Coincide |
| Cancelaciones | 9.683 | 9.683 | Coincide |
| Tasa de cancelación | 1,4872875 % | 1,4872875 % | Coincide |
| Desvíos | 1.175 | 1.175 | Coincide |

La consulta de meses devuelve 36 períodos, de `2019-04` a `2022-03`. La página 1 muestra la serie completa en el lienzo refluido; la cobertura del rango se verifica además con DAX.

## Capturas auténticas

- `01_resumen_operacion.png` a `05_revision_rutas.png` son renders PNG de las cinco páginas del PDF recién exportado desde el PBIX definitivo.
- `06_modelo_semantico.png` es la captura auténtica del modelo semántico.
- `07_validacion_dax_sql.png` es la captura auténtica de la consulta DAX realizada manualmente por Wilma Noelia Ali Fernandez; su SHA documentado es `2A40C5C9BAB1134D8A0EE440ABCC013F2760078D0E975B0725575DC20F1BFF17`.

SHA-256 de los cinco renders regenerados desde el PDF final: `01_resumen_operacion.png` `EAFB497217BA98495B2A22CCDBD90009414732DB923E5E204C925F47B029F0B2`; `02_puntualidad_contingencia.png` `4AB0A10A67E43288B1FA65C2F97416FE4B4F7C73A4C73896AF87EEDA06672350`; `03_pronostico_semanal.png` `A5131DFD34E788A9EAA2FB238BCC735EACB450F42B8CF61C2A2E9559E5FA9DD2`; `04_operacion_invernal.png` `B888E1A28BE3BAA60CBAD92A0D6607290CA06B6A88B64358F873C91F356004D5`; `05_revision_rutas.png` `7E9FC41276E2FCC73567CF660D3CA0DFAE80AAB27C87B05EF98C7372049D3D12`.

Las capturas pobladas y el PDF proceden del PBIX Import final reabierto tras la última corrección; PBIP/PBIR queda como definición editable validada estructuralmente, no como sustituto de la evidencia poblada del PBIX.

La revisión visual confirmó KPI, 36 meses (`2019-04`–`2022-03`) con etiquetas mensuales visibles, las aerolíneas con datos en el alcance operativo, ambos grupos de K-means en la leyenda y dispersión, las seis instalaciones de pistas, las cuatro filas climáticas y las tarjetas de área total del inventario (5.779.099 ft²) y C8 total (5.773.650 ft²). El valor C8 abierto (5.039.700 ft²) figura en el control guardado y en el modelo. El panel ARIMA muestra el título `Intervalo ARIMA (95 %)` y las tres series completas; la referencia estacional se identifica como N/A en la nota de la página. La página Rutas explica Grupo 0/Grupo 1 y diferencia el promedio simple 12,04 % de la tasa global 12,65 %. Permanecen limitaciones de presentación no numéricas: las tablas detalladas conservan desplazamiento interno.

La corrección semántica de K-means no depende del número del grupo: el menor atraso relativo se presenta como **Menor riesgo relativo (133 rutas)** y el mayor atraso relativo como **Mayor riesgo relativo (57 rutas)**. La prueba se realizó en las dos copias aisladas antes de reemplazar el PBIX oficial y se confirmó nuevamente en el modelo oficial abierto.

## Trazabilidad y límites

Las consultas M efectivas de `Ruta` y `Segmentos` usan `->` ASCII; K-means conserva sus 190 rutas y su `run_id`; la diferencia frente al total de vuelos se debe al umbral de evaluables documentado. Se distinguen los siete KPI conciliados en el cierre reciente de los ocho controles históricos, sin atribuir una prueba no ejecutada. No se modificaron SQL Server, ETL, notebooks, resultados históricos, informe técnico, diapositivas ni GitHub durante este cierre. La limitación de licencia/redistribución BTS permanece documentada en la auditoría integral.

Asistencia de IA: Codex apoyó la edición PBIR/PBIP, controles y documentación; las cifras proceden de Gold, SQL Server y el modelo Power BI real. No se simularon resultados ni capturas.

## Revisión para el PR de Walter

El cotejo con asistencia de Codex confirmó los hashes del paquete, el PDF de cinco páginas, las 53 fórmulas documentadas frente a TMDL y la navegación por las cinco páginas con los datos importados. Los resultados DAX y SQL corresponden a las ejecuciones guardadas del equipo. Walter confirmó la autorización para publicar el PBIX corregido en el PR #7. El archivo coincide con el tamaño y el SHA-256 del paquete revisado. La edición anterior en la rama base pesa 10.760.442 bytes y tiene SHA-256 `AC78ED75130644E29044D1EE8486813FA3657AF41ACA7470752A51C871774EBB`. La salvedad sobre la licencia específica de TranStats sigue documentada.