CREATE OR ALTER VIEW gold.vw_fact_vuelo AS
SELECT v.*,f.fecha,f.semana,f.mes,e.cancelado,e.desviado,
       CASE WHEN v.retraso IS NOT NULL THEN 1 ELSE 0 END evaluable,
       CASE WHEN v.retraso>=15 THEN 1 ELSE 0 END atrasado
FROM gold.fact_vuelo v JOIN gold.dim_fecha f ON f.fecha_key=v.fecha_key
JOIN gold.dim_estado_vuelo e ON e.estado_key=v.estado_key;
GO
CREATE OR ALTER VIEW gold.vw_serie_semanal AS
SELECT semana AS ds, COUNT_BIG(*) AS y
FROM gold.vw_fact_vuelo
GROUP BY semana
HAVING COUNT(DISTINCT fecha)=7;
GO
CREATE OR ALTER VIEW gold.vw_arbol AS
SELECT v.fecha, v.numero, a.codigo aerolinea, r.origen,r.destino,
       v.salida, v.llegada_programada, v.distancia, v.cancelado,v.desviado,v.evaluable,v.atrasado
FROM gold.vw_fact_vuelo v JOIN gold.dim_aerolinea a ON a.aerolinea_key=v.aerolinea_key
JOIN gold.dim_ruta r ON r.ruta_key=v.ruta_key;
GO
CREATE OR ALTER VIEW gold.vw_rutas AS
SELECT v.ruta_key,r.origen,r.destino,COUNT_BIG(*) vuelos,SUM(v.evaluable) evaluables,
       AVG(CAST(v.atrasado AS float))*COUNT_BIG(*)/NULLIF(SUM(v.evaluable),0) tasa_atraso,
       AVG(CAST(v.cancelado AS float)) tasa_cancelacion, AVG(CAST(v.retraso AS float)) retraso_promedio,
       AVG(CAST(v.distancia AS float)) distancia
FROM gold.vw_fact_vuelo v JOIN gold.dim_ruta r ON r.ruta_key=v.ruta_key
GROUP BY v.ruta_key,r.origen,r.destino;
GO
CREATE OR ALTER VIEW gold.vw_clima_operacion AS
WITH operacion AS (
 SELECT fecha_key,COUNT_BIG(*) vuelos,SUM(CONVERT(int,cancelado)) cancelados FROM gold.vw_fact_vuelo GROUP BY fecha_key
), causas AS (
 SELECT v.fecha_key,SUM(CONVERT(bigint,c.minutos)) minutos_atribuidos
 FROM gold.fact_retraso_causa c JOIN gold.fact_vuelo v ON c.vuelo_key=v.vuelo_key
 WHERE c.causa_key=2 GROUP BY v.fecha_key
)
SELECT d.fecha,c.*,o.vuelos,o.cancelados,COALESCE(a.minutos_atribuidos,0) minutos_atribuidos
FROM gold.fact_clima_diario c JOIN gold.dim_fecha d ON d.fecha_key=c.fecha_key
JOIN operacion o ON o.fecha_key=c.fecha_key LEFT JOIN causas a ON a.fecha_key=c.fecha_key;
GO
IF OBJECT_ID('gold.modelo_run') IS NULL
BEGIN
CREATE TABLE gold.modelo_run(
 run_id char(36) PRIMARY KEY, modelo varchar(24) NOT NULL, creado datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
 configuracion nvarchar(max) NOT NULL
);
CREATE TABLE gold.modelo_metrica(
 run_id char(36) NOT NULL REFERENCES gold.modelo_run, nombre varchar(80) NOT NULL, valor float NOT NULL,
 PRIMARY KEY(run_id,nombre)
);
CREATE TABLE gold.pronostico(
 run_id char(36) NOT NULL REFERENCES gold.modelo_run, etapa varchar(8) NOT NULL, fecha date NOT NULL,
 observado float, estimado float NOT NULL, inferior float, superior float,
 PRIMARY KEY(run_id,etapa,fecha)
);
CREATE TABLE gold.riesgo_vuelo(
 run_id char(36) NOT NULL REFERENCES gold.modelo_run, fecha date NOT NULL,
 aerolinea varchar(12) NOT NULL, numero varchar(12) NOT NULL, origen varchar(5) NOT NULL,
 destino varchar(5) NOT NULL, salida smallint NOT NULL, observado bit NOT NULL,
 predicho bit NOT NULL, probabilidad float NOT NULL,
 PRIMARY KEY(run_id,fecha,aerolinea,numero,origen,destino,salida)
);
CREATE TABLE gold.segmento_ruta(
 run_id char(36) NOT NULL REFERENCES gold.modelo_run, ruta_key int NOT NULL REFERENCES gold.dim_ruta,
 cluster int NOT NULL, vuelos int NOT NULL, tasa_atraso float NOT NULL, tasa_cancelacion float NOT NULL,
 retraso_promedio float NOT NULL, distancia float NOT NULL,
 PRIMARY KEY(run_id,ruta_key)
);
END;
GO

CREATE OR ALTER VIEW gold.vw_ultimo_modelo AS
WITH runs AS (
    SELECT *,ROW_NUMBER() OVER(PARTITION BY modelo ORDER BY creado DESC,run_id DESC) orden
    FROM gold.modelo_run
)
SELECT run_id,modelo,creado,configuracion FROM runs WHERE orden=1;
GO
CREATE OR ALTER VIEW gold.vw_pronostico AS
SELECT p.*,r.modelo,r.creado FROM gold.pronostico p JOIN gold.vw_ultimo_modelo r ON r.run_id=p.run_id;
GO
CREATE OR ALTER VIEW gold.vw_metricas_modelo AS
SELECT m.*,r.modelo,r.creado FROM gold.modelo_metrica m JOIN gold.vw_ultimo_modelo r ON r.run_id=m.run_id;
GO
CREATE OR ALTER VIEW gold.vw_riesgo_vuelo AS
SELECT p.* FROM gold.riesgo_vuelo p JOIN gold.vw_ultimo_modelo r ON r.run_id=p.run_id;
GO
CREATE OR ALTER VIEW gold.vw_segmento_ruta AS
SELECT s.* FROM gold.segmento_ruta s JOIN gold.vw_ultimo_modelo r ON r.run_id=s.run_id;
GO
