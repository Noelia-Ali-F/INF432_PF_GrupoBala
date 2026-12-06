SET NOCOUNT ON;
SELECT r.modelo,r.run_id,
       (SELECT COUNT(*) FROM gold.modelo_metrica m WHERE m.run_id=r.run_id) metricas,
       (SELECT COUNT(*) FROM gold.pronostico f WHERE f.run_id=r.run_id) pronosticos,
       (SELECT COUNT(*) FROM gold.riesgo_vuelo p WHERE p.run_id=r.run_id) predicciones,
       (SELECT COUNT(*) FROM gold.segmento_ruta s WHERE s.run_id=r.run_id) segmentos
FROM gold.modelo_run r ORDER BY r.modelo,r.run_id;
SELECT r.modelo,m.nombre,m.valor FROM gold.modelo_run r
JOIN gold.modelo_metrica m ON m.run_id=r.run_id ORDER BY r.modelo,r.run_id,m.nombre;
SELECT r.modelo,p.etapa,MIN(p.fecha) inicio,MAX(p.fecha) fin,COUNT(*) semanas,
       MIN(p.estimado) min_estimado,MAX(p.estimado) max_estimado,
       AVG(p.estimado) promedio
FROM gold.pronostico p JOIN gold.modelo_run r ON r.run_id=p.run_id
GROUP BY r.modelo,p.run_id,p.etapa ORDER BY r.modelo,p.run_id,p.etapa;
SELECT cluster,COUNT(*) rutas,SUM(vuelos) vuelos,AVG(tasa_atraso) atraso_promedio_ruta,
       AVG(tasa_cancelacion) cancelacion_promedio_ruta,
       AVG(retraso_promedio) retraso_medio_min,AVG(distancia) distancia_media_millas
FROM gold.vw_segmento_ruta GROUP BY cluster ORDER BY cluster;
IF (SELECT COUNT(DISTINCT modelo) FROM gold.modelo_run WHERE modelo IN ('Prophet','ARIMA','Arbol','KMeans'))<>4
 THROW 50107,'Faltan resultados de modelos',1;
