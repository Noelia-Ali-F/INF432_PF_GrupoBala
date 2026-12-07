# Validación visual y estructural

## Resultado

- PPTX: 18 diapositivas, editable, formato 16:9 (960 × 540 pt), 2.121.445 bytes.
- PDF: 18 páginas, tamaño 960 × 540 pt, 1.135.273 bytes.
- Notas: 18 archivos `notesSlide` y contenido de exposición registrado en cada diapositiva.
- Marcadores de plantilla pendientes: 0.
- Tamaño mínimo medido en texto de contenido: 14 pt.
- Tiempo acumulado en las notas: 20:00.
- Integridad OOXML: `inspect_presentation_package_integrity.py` sin hallazgos.
- Geometría: `inspect_presentation_layout_geometry.py` sin hallazgos para 18 diapositivas y 12.192.000 × 6.858.000 EMU.

## Inspección visual

Se renderizaron las 18 páginas del PDF a PNG y se revisaron la composición general y a tamaño completo las diapositivas modificadas. No se observaron textos cortados, objetos fuera del lienzo, superposiciones ni marcadores de la plantilla.

Correcciones visuales verificadas:

1. Diapositiva 2: se retiraron los conteos históricos de commits y se dejó el estado de integración con PR #7 integrado, sin atribuir cifras no verificadas.
2. Diapositiva 14: K-means se expresa como `Menor riesgo relativo` (133 rutas) y `Mayor riesgo relativo` (57 rutas), sin fijar el significado a los identificadores 0 o 1.
3. Diapositiva 14: el llamado D3 usa el perfil semántico de mayor riesgo.
4. Diapositiva 16: la recomendación D3 usa las 57 rutas de mayor riesgo relativo.
5. Diapositiva 18: se aclara que `entrega-final` existe y que los PR #6 y #7 están integrados.
6. Diapositiva 15: se reemplazó la imagen principal y las cuatro imágenes de notas por las cinco páginas del PDF oficial Power BI (SHA `3B9599EEE6E22BDB5E07DB0C80F9CE17A4E0910B5D7D83992B9AEBC473C7206E`); la revisión de rutas muestra los perfiles semánticos.
7. Diapositiva 8: se separaron las tres cargas R9 (`run_id` 1, 2 y 4) de las dos cargas históricas y se identificó el origen histórico de la cifra de 566 exclusiones climáticas.
8. Diapositivas 10–14 y 16–18: notas completadas con fórmulas, parámetros, periodos, responsables, limitaciones y el estado real de los PR #5, #6 y #7. La nota de la diapositiva 11 explicita que Ljung–Box no rechaza al 5 % la hipótesis nula de ausencia de autocorrelación conjunta; la tabla D3 de la diapositiva 16 fija monitoreo mensual comparando silueta, ARI y composición.

La revisión visual no modifica ni vuelve a ejecutar SQL Server, ETL, notebooks, Power BI o minería. La validación se realizó renderizando el PDF exportado desde la misma presentación y revisando un montaje de las 18 páginas; no se observaron textos cortados, solapamientos ni objetos fuera del lienzo.
