-- C1 (D1): demanda por mes y subtotal general.
SELECT mes, COUNT_BIG(*) vuelos FROM gold.vw_fact_vuelo GROUP BY ROLLUP(mes) ORDER BY mes;
-- C2 (D2): puntualidad y cambio mensual en puntos porcentuales.
WITH mes AS (
 SELECT mes,100.0*SUM(evaluable-atrasado)/NULLIF(SUM(evaluable),0) a15
 FROM gold.vw_fact_vuelo GROUP BY mes
)
SELECT mes,a15,a15-LAG(a15) OVER(ORDER BY mes) cambio_pp FROM mes ORDER BY mes;
-- C3 (D3): ranking de aerolineas por puntualidad con volumen minimo.
WITH aerolinea AS (
 SELECT a.codigo, SUM(v.evaluable) n, 100.0*SUM(v.evaluable-v.atrasado)/NULLIF(SUM(v.evaluable),0) a15
 FROM gold.vw_fact_vuelo v JOIN gold.dim_aerolinea a ON a.aerolinea_key=v.aerolinea_key
 GROUP BY a.codigo HAVING SUM(v.evaluable)>=100
)
SELECT *,DENSE_RANK() OVER(ORDER BY a15 DESC) puesto FROM aerolinea ORDER BY puesto,codigo;
-- C4 (D2): causas de retraso por mes y subtotales sin duplicar el denominador de vuelos.
SELECT v.mes,d.nombre,SUM(CONVERT(bigint,c.minutos)) minutos
FROM gold.fact_retraso_causa c JOIN gold.vw_fact_vuelo v ON v.vuelo_key=c.vuelo_key
JOIN gold.dim_causa_retraso d ON d.causa_key=c.causa_key
GROUP BY ROLLUP(v.mes,d.nombre) ORDER BY v.mes,d.nombre;
-- C5 (D3): rutas con mayor tasa de atraso.
SELECT *,DENSE_RANK() OVER(ORDER BY tasa_atraso DESC) puesto
FROM gold.vw_rutas WHERE evaluables>=100 ORDER BY puesto,origen,destino;
-- C6 (D4): tasa ponderada en dias con medicion de nieve.
SELECT CASE WHEN nieve_mm>0 THEN 'Nieve' ELSE 'Sin nieve' END grupo,
       COUNT(*) dias,SUM(vuelos) vuelos,SUM(cancelados) cancelados,
       100.0*SUM(cancelados)/NULLIF(SUM(vuelos),0) pct_cancelacion,
       SUM(minutos_atribuidos) minutos_clima
FROM gold.vw_clima_operacion WHERE nieve_mm IS NOT NULL
GROUP BY CASE WHEN nieve_mm>0 THEN 'Nieve' ELSE 'Sin nieve' END;
-- C7 (D2): conciliacion de medidas con el contexto mensual.
SELECT mes,COUNT_BIG(*) vuelos,SUM(evaluable) evaluables,SUM(evaluable-atrasado) puntuales,
       SUM(CONVERT(int,cancelado)) cancelados,AVG(CAST(retraso AS float)) retraso_medio
FROM gold.vw_fact_vuelo GROUP BY mes ORDER BY mes;
-- C8 (D4): superficie inventariada para contrastar el plan de inspeccion invernal.
-- El rectangulo aproxima la superficie, y no representa area operable en tiempo real.
SELECT fecha,superficie,cerrada,COUNT(*) instalaciones,
       SUM(area_rectangular_pies2) area_aproximada_pies2
FROM gold.vw_inventario_pista
WHERE extremo_alto IS NOT NULL
GROUP BY fecha,superficie,cerrada
ORDER BY fecha,superficie,cerrada;
