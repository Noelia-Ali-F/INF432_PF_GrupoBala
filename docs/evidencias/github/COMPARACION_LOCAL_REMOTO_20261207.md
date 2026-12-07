# Comparación física local frente a `main` remoto

La comparación se realizó contra el clon auxiliar de `main` en `ea3dade15c9abeddf6bd89d081c31e088efae9c0`. La carpeta de integración no fue actualizada automáticamente.

## Conteos de la instantánea

- Archivos físicos locales: **295**.
- Archivos físicos del clon remoto: **282**.
- Archivos remotos ausentes localmente: **0**.
- Archivos locales que no forman parte de `main`: **13**.
- Archivos comunes con contenido distinto: **40**.

Los 13 elementos locales no remotos son evidencias locales de diapositivas aún no publicadas, cachés o archivos regenerables de Power BI y `__pycache__`; no se eliminaron:

```text
docs/evidencias/diapositivas/CONCILIACION_CIFRAS_DIAPOSITIVAS_FINAL.md
docs/evidencias/diapositivas/INVENTARIO_DIAPOSITIVAS_FINAL.md
docs/evidencias/diapositivas/README.md
docs/evidencias/diapositivas/SHA256_MANIFEST_DIAPOSITIVAS_20261207.txt
docs/evidencias/diapositivas/TRAZABILIDAD_RUBRICA_DIAPOSITIVAS_FINAL.md
docs/evidencias/diapositivas/VALIDACION_VISUAL_DIAPOSITIVAS_FINAL.md
etl/__pycache__/cargar.cpython-314.pyc
etl/__pycache__/fuentes.cpython-314.pyc
mineria/__pycache__/comun.cpython-314.pyc
powerbi/INF432_PF_GrupoBala.Report/.pbi/localSettings.json
powerbi/INF432_PF_GrupoBala.SemanticModel/.pbi/cache.abf
powerbi/INF432_PF_GrupoBala.SemanticModel/.pbi/editorSettings.json
powerbi/INF432_PF_GrupoBala.SemanticModel/.pbi/localSettings.json
```

## Archivos comunes con divergencia local

La divergencia corresponde a cambios locales pendientes de publicación o a versiones incorporadas por Walter en `main`; no se resolvió automáticamente para no sobrescribir trabajo. Los archivos son:

```text
README.md
docs/CIERRE_ENTREGA_FINAL.md
docs/CUMPLIMIENTO_ENUNCIADO_FINAL.md
docs/INF432_PF_GrupoBala_Anexo_A.docx
docs/INF432_PF_GrupoBala_Anexo_A.pdf
docs/INF432_PF_GrupoBala_Diapositivas.pdf
docs/INF432_PF_GrupoBala_Diapositivas.pptx
docs/auditoria_final/VERIFICACION_CRITERIO_C07.md
docs/auditoria_final/VERIFICACION_LICENCIA_BTS.md
docs/auditoria_final/VERIFICACION_R2_R3_20261207.md
docs/auditoria_final/VERIFICACION_SQL_SERVER.md
docs/diapositivas/AUDITORIA_DIAPOSITIVAS_FINAL.md
docs/evidencias/README_CENTRALIZACION_ETAPAS_1_3.md
docs/evidencias/mineria/aceptacion_e2_20261207/CIERRE_CONCILIACION_E2_20261207.md
docs/evidencias/mineria/aceptacion_e2_20261207/INVENTARIO_FISICO_E2_CIERRE_20261207.md
docs/evidencias/mineria/aceptacion_e2_20261207/README.md
docs/evidencias/mineria/aceptacion_e2_20261207/SHA256_MANIFEST.txt
docs/evidencias/mineria/aceptacion_e2_20261207/SHA256_MANIFEST_CIERRE_E2_20261207.txt
docs/evidencias/mineria/aceptacion_e2_20261207/comun_py_verificacion_20261207.txt
docs/evidencias/mineria/aceptacion_e2_20261207/consultas_dax_e2_20261207.dax
docs/evidencias/mineria/aceptacion_e2_20261207/consultas_sql_e2_20261207.sql
docs/evidencias/mineria/aceptacion_e2_20261207/vw_arbol_definicion_20261207.sql
docs/evidencias/reconstruccion/r2r3-backup-operativa-20261207.md
docs/evidencias/reconstruccion/r2r3-cargas-20261207.log
docs/evidencias/reconstruccion/r9-nul-verification-20261207.json
docs/evidencias/reconstruccion/r9_20261207/SHA256_MANIFEST.txt
docs/evidencias/reconstruccion/r9_20261207/catalogo_r9.json
docs/evidencias/reconstruccion/r9_20261207/cifras_consolidadas.csv
docs/evidencias/reconstruccion/r9_20261207/correccion_r9.diff
docs/evidencias/reconstruccion/r9_20261207/git-estado-actual.txt
docs/evidencias/reconstruccion/r9_20261207/git_estado.txt
docs/evidencias/reconstruccion/r9_20261207/hallazgos_y_correcciones.md
docs/evidencias/reconstruccion/r9_20261207/hashes_fuentes_bronce.json
docs/evidencias/reconstruccion/r9_20261207/instalacion-definitiva-integracion.log
docs/evidencias/reconstruccion/r9_20261207/matriz-final-cierre.md
docs/evidencias/reconstruccion/r9_20261207/nul-y-lineas-corregido.txt
docs/evidencias/reconstruccion/r9_20261207/preservacion.txt
docs/informe/AUDITORIA_INFORME_FINAL.md
powerbi/EVIDENCIAS_POWERBI_FINAL.md
```

No hay archivos remotos ausentes localmente. Las carpetas `sql/`, `etl/` y `mineria/` no presentan divergencias de contenido entre los archivos comunes de esta instantánea; los binarios PBIX/PDF también coinciden. Los cambios documentales y evidencias de diapositivas permanecen locales para una revisión posterior de Etapas 5–6.

## Pendientes de publicación posteriores a la Etapa 4

Estos archivos locales presentan divergencias frente a `main` y deben revisarse antes de cualquier publicación posterior:

- **Etapa 5 — informe y documentación:** informe DOCX/PDF, Anexo A DOCX/PDF, Bitácora ETL PDF, `docs/CIERRE_ENTREGA_FINAL.md`, `docs/CUMPLIMIENTO_ENUNCIADO_FINAL.md`, las verificaciones de licencia/C-07/R2-R3/SQL Server, `docs/informe/AUDITORIA_INFORME_FINAL.md`, `docs/cifras_verificadas.md` y evidencias de minería/reconstrucción.
- **Etapa 6 — diapositivas:** `docs/INF432_PF_GrupoBala_Diapositivas.pptx`, su PDF, `docs/diapositivas/AUDITORIA_DIAPOSITIVAS_FINAL.md` y los seis archivos de `docs/evidencias/diapositivas/`.

No se considera pendiente técnico ningún archivo de `sql/`, `etl/` o `mineria/` por esta comparación; sus archivos comunes son byte a byte equivalentes al clon de `main`. Las divergencias documentales se conservan localmente y no se integran automáticamente.
