-- Definiciones obtenidas con OBJECT_DEFINITION mediante SELECT.
CREATE VIEW gold.vw_fact_vuelo AS
SELECT v.*,f.fecha,f.semana,f.mes,e.cancelado,e.desviado,
       CASE WHEN v.retraso IS NOT NULL THEN 1 ELSE 0 END evaluable,
       CASE WHEN v.retraso>=15 THEN 1 ELSE 0 END atrasado
FROM gold.fact_vuelo v JOIN gold.dim_fecha f ON f.fecha_key=v.fecha_key
JOIN gold.dim_estado_vuelo e ON e.estado_key=v.estado_key;

CREATE VIEW gold.vw_arbol AS
SELECT v.fecha, v.numero, a.codigo aerolinea, r.origen,r.destino,
       v.salida, v.llegada_programada, v.distancia, v.cancelado,v.desviado,v.evaluable,v.atrasado
FROM gold.vw_fact_vuelo v JOIN gold.dim_aerolinea a ON a.aerolinea_key=v.aerolinea_key
JOIN gold.dim_ruta r ON r.ruta_key=v.ruta_key;
