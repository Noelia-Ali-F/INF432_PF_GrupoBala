# Verificación técnica de C-07 · Bronce y alcance de la extracción

Fecha de verificación: 07/12/2026. C-07 es una observación de auditoría interna; la autoridad normativa es el enunciado oficial `Referencias/INF432_PF_Enunciado.docx` y su Anexo B.

## Requisito contrastado

R2 exige una base SQL Server propia, separada en Bronce/Plata/Oro/control, y que cada fuente llegue a Bronce mediante un procedimiento sin limpieza. R3 reserva para Plata el tipado, la estandarización, la deduplicación y el registro de inválidos. El informe del proyecto denomina C-07 a la revisión de si la selección de alcance previa a Bronce se confunde con transformación.

## Evidencia real revisada

| Elemento | Evidencia | Resultado observado |
|---|---|---|
| Extractor BTS | `etl/fuentes.py`, `docs/evidencias/fuentes-historia.json` | Consulta la réplica ClickHouse, proyecta 26 columnas, selecciona origen o destino `SLC` y meses 2019-04 a 2022-03. Los 36 extractos suman 651.051 filas. |
| Catálogos | `docs/evidencias/perfil-pistas.json`, `docs/evidencias/fuentes-historia.json` | OurAirports entrega 2.059 aeropuertos de alcance y 6 pistas KSLC; NOAA entrega 576 líneas extraídas. |
| Bronce | `sql/01_bronze/01_carga.sql`, `sql/01_bronze/02_pistas.sql`, `docs/mapeo_columnas.md` | Los procedimientos reciben los archivos/extractos ya seleccionados y los insertan conservando sus columnas y valores de extracción. No ejecutan limpieza, deduplicación ni imputación en Bronce. |
| Plata | `sql/02_silver/01_carga.sql`, `sql/02_silver/02_pistas.sql`, `docs/perfil_calidad.md`, `docs/evidencias/perfil_reglas.log` | Aplica conversiones, normalización, claves, deduplicación y exclusiones; registra rechazos de reglas aplicables. |
| Control | `docs/evidencias/cargas.jsonl`, `docs/evidencias/reconstruccion/tablas-carga-1.csv`, `tablas-carga-2.csv` | Las dos cargas finales concilian 651.051 → 651.051 → 651.051 vuelos y 6 → 6 → 6 pistas, sin rechazos de vuelos ni pistas. |

## Distinción técnica

1. **Selección del alcance de la fuente:** limitar la consulta a SLC, al período abril de 2019–marzo de 2022 y a las columnas necesarias. Esto define qué extracto se solicita al proveedor/réplica; no modifica filas después de recibidas.
2. **Extracción:** serializar la respuesta en CSV con encabezado y conservar hashes y metadatos en `fuentes-historia.json`. El extracto resultante es el insumo que recibe Bronce.
3. **Limpieza y transformación:** convertir tipos, estandarizar textos, validar claves, deduplicar y excluir inválidos en Plata. Las causas y rechazos se documentan en el perfil de calidad y en las tablas de control.
4. **Eliminación de registros:** no se elimina una fila del extracto dentro de Bronce. Las exclusiones observadas (por ejemplo, filas climáticas de relleno/centinela o claves de aeropuerto/pista inválidas) ocurren en la etapa de calidad de Plata o durante la selección declarada del alcance, y no se presentan como filas cargadas en Bronce.

## Conclusión y estado

La implementación es técnicamente consistente con la lectura de R2/R3: Bronce conserva sin limpieza el extracto proyectado por el extractor y Plata concentra las transformaciones. La salvedad es material y debe permanecer visible: SLC, la ventana temporal y la proyección de columnas se determinan antes de Bronce, por lo que Bronce no es una copia nacional completa de las fuentes originales. No existe en el repositorio una aceptación explícita del docente para esta interpretación.

**Estado final de C-07: CUMPLE CON SALVEDAD / PENDIENTE DE CONFIRMACIÓN DOCENTE.** No se declara aprobación del criterio ni del docente. La ficha Anexo A y esta verificación dejan la limitación accesible para revisión.

## Referencias internas

- `docs/cifras_verificadas.md` — cifras de extracción y conciliación.
- `docs/mapeo_columnas.md` — reglas fuente → Bronce → Plata → Oro.
- `docs/evidencias/fuentes.md` y `docs/evidencias/fuentes-historia.json` — procedencia, consultas, columnas, volumen y SHA-256.
- `docs/evidencias/perfil_reglas.log` — perfilado de reglas de clima y aeropuertos.
- `Referencias/INF432_PF_Enunciado.docx` — R2, R3 y Anexo B.
