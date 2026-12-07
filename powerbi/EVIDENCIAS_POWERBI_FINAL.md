# Evidencias Power BI — estado de entrega

## Archivos reales

- El PBIX corregido de revisión interna pesa 10.760.442 bytes. La copia funcional anterior (10.755.600 bytes) figura en el historial del equipo como `backup/INF432_PF_GrupoBala_funcional_20261206.pbix`.
- INF432_PF_GrupoBala_Informes.pdf fue exportado nuevamente desde el PBIP corregido en Desktop el 6 de diciembre de 2026 y tiene cinco páginas.
- INF432_PF_GrupoBala.pbip, INF432_PF_GrupoBala.Report y INF432_PF_GrupoBala.SemanticModel son el editable local.
- 01 a 05 son renders PNG reales del PDF exportado.
- 06 es una captura real del modelo semántico abierto en Desktop.
- 07 es una captura real de la vista DAX del mismo Desktop autenticado, realizada manualmente por Wilma Noelia Ali Fernandez. La consulta visible ejecuta las siete medidas principales y muestra sus resultados; las ocho consultas completas y su conciliación están en [validación DAX autenticada](../docs/evidencias/powerbi/validacion-dax-autenticada.json). SHA-256 de la captura distribuida: `2A40C5C9BAB1134D8A0EE440ABCC013F2760078D0E975B0725575DC20F1BFF17`.

## Correcciones cuantitativas

C8 sigue la consulta oficial con segundo extremo. Por eso el total es 5.773.650 ft². El área C8 abierta es 5.039.700 ft² porque excluye la pista cerrada 14/32 de 733.950 ft². La diferencia no es una inconsistencia del modelo.

K-means usa el run operativo 6c543741-c1a4-4665-b0a4-5accae64c68b con min_evaluables = 100. Sus 190 rutas suman 650.695 vuelos. Los 356 vuelos restantes pertenecen a rutas dirigidas que no pasan el umbral y no se deben mezclar con el total de operación.

## Alcance y limitación del formato

El PBIX corregido fue guardado manualmente y sincronizado como `powerbi/INF432_PF_GrupoBala.pbix` (06/12/2026 19:07; 10.760.442 bytes). Su SHA-256 es AC78ED75130644E29044D1EE8486813FA3657AF41ACA7470752A51C871774EBB y coincide con el PBIX oficial incluido en el ZIP. La copia auxiliar _Corregido.pbix tiene un hash distinto. Las cinco páginas exportadas muestran `->`, los dos grupos de K-means, las seis instalaciones, C8 abierto (5.039.700 ft²) y C8 total (5.773.650 ft²); el eje mensual contiene los 36 meses. Permanecen documentados tres detalles visuales menores del PDF: desplazamiento horizontal de gráficos históricos, inventario parcialmente visible y título Prophet recortado.

Asistencia de IA: Codex construyó el PBIP/PBIR/TMDL, medidas DAX, controles y documentación. Las cifras provienen de Gold y de las ejecuciones documentadas. No se han modificado SQL Server, ETL, notebooks ni GitHub.

## Revisión documental para la entrega de Walter

Con asistencia de Codex se cotejaron los ocho grupos de resultados guardados de DAX con los [controles SQL](../docs/evidencias/powerbi/controles-sql.txt). Coinciden dentro de la precisión decimal de las exportaciones. La revisión estática del PBIP confirmó cinco páginas, 17 tablas con particiones en modo Importación, 19 relaciones, 53 medidas y referencias SQL al esquema `gold`.

[Captura original de la consulta DAX de Wilma Noelia Ali Fernandez](07_validacion_dax_sql.png). Se conservan el archivo y el SHA-256 originales.