# Hallazgos y correcciones — cierre complementario Etapa 1

- La carpeta autorizada fue C:\Users\ASUS ROG M16\Downloads\INF432_Bala_integracion; la carpeta INF432_PF_GrupoBala se consultó únicamente para comparación y referencias oficiales.
- Las diferencias de hashes entre ambas carpetas son reales; la copia anterior no tiene repositorio Git. La versión usada por R9 coincide con integración para README, 01_base.sql, 02_pruebas.sql, ejecutar_todo.sql, etl/fuentes.py y etl/cargar.py. El instalador temporal R9 conservó el setvar antiguo; por eso se ejecutó una instalación adicional, aislada y sin ETL, con el instalador definitivo de integración.
- La contradicción NUL era de evidencia: 3.245.572 bytes existen en los CSV y se observan en Bronce con comparación binaria. Plata los elimina mediante TRIM(NCHAR(0) FROM ...). No hay pérdida antes de Bronce.
- La instalación definitiva aislada DW_INF432_Bala_Aceptacion_E1_R9_FINAL_20261207 terminó con código 0, creó 35 tablas, 10 procedimientos, 11 vistas y 27 FKs confiables, y dejó todos los hechos en cero.
- La base operativa conserva 4 cargas, 651.051 vuelos, 115.680 causas y 6 pistas. Las definiciones de 10 procedimientos y 11 vistas y el catálogo de tablas/columnas coinciden con R9 por SHA-256 de sys.sql_modules.
- La base definitiva con datos para Etapa 2 sigue siendo DW_INF432_Bala_Aceptacion_E1_R9_20261207, con run_id efectivos 1, 2 y 4; run_id 3 fue consumido por una prueba transaccional con rollback.
- No se ejecutaron notebooks, minería, ETL adicional, commits, push, merge ni tags.
