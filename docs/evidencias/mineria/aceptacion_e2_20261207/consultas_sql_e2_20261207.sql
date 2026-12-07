-- Consultas SELECT ejecutadas para la conciliación; no contienen DDL/DML.
SELECT DB_NAME() AS db_name, COUNT_BIG(*) AS vuelos,
       SUM(evaluable) AS evaluables,
       SUM(CASE WHEN evaluable=1 AND atrasado=0 THEN 1 ELSE 0 END) AS puntuales,
       SUM(CASE WHEN cancelado=1 THEN 1 ELSE 0 END) AS cancelaciones,
       SUM(CASE WHEN desviado=1 THEN 1 ELSE 0 END) AS desvios,
       SUM(CASE WHEN retraso>0 THEN retraso ELSE 0 END) AS minutos_positivos
FROM gold.vw_fact_vuelo;

SELECT COUNT_BIG(*) AS semanas, MIN(ds) AS inicio, MAX(ds) AS fin
FROM gold.vw_serie_semanal;

SELECT SUM(minutos) AS minutos_atribuidos
FROM gold.fact_retraso_causa;

SELECT 'modelo_run' AS tabla, COUNT_BIG(*) AS filas FROM gold.modelo_run
UNION ALL SELECT 'modelo_metrica', COUNT_BIG(*) FROM gold.modelo_metrica
UNION ALL SELECT 'pronostico', COUNT_BIG(*) FROM gold.pronostico
UNION ALL SELECT 'riesgo_vuelo', COUNT_BIG(*) FROM gold.riesgo_vuelo
UNION ALL SELECT 'segmento_ruta', COUNT_BIG(*) FROM gold.segmento_ruta;

SELECT SUM(CASE WHEN evaluables>=100 THEN 1 ELSE 0 END) AS rutas_segmentadas,
       SUM(CASE WHEN evaluables>=100 THEN vuelos ELSE 0 END) AS vuelos_segmentados,
       SUM(CASE WHEN evaluables<100 THEN vuelos ELSE 0 END) AS vuelos_excluidos
FROM gold.vw_rutas;
