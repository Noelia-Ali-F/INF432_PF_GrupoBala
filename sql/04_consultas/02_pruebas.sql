SET NOCOUNT ON;
SET XACT_ABORT ON;
IF SCHEMA_ID('bronze') IS NULL OR SCHEMA_ID('silver') IS NULL
   OR SCHEMA_ID('gold') IS NULL OR SCHEMA_ID('etl') IS NULL
   THROW 50100,'Base incorrecta: faltan esquemas del proyecto',1;
SELECT * FROM etl.carga ORDER BY run_id;
SELECT regla,COUNT(*) filas FROM etl.rechazo GROUP BY regla;
SELECT MIN(fecha) desde,MAX(fecha) hasta,COUNT(DISTINCT mes) meses,COUNT_BIG(*) vuelos,
       SUM(evaluable) evaluables,SUM(evaluable-atrasado) puntuales,
       SUM(CONVERT(int,cancelado)) cancelados,SUM(CONVERT(int,desviado)) desviados,
       SUM(CONVERT(bigint,distancia)) millas
FROM gold.vw_fact_vuelo;
SELECT COUNT(*) semanas,MIN(ds) primera,MAX(ds) ultima FROM gold.vw_serie_semanal;
SELECT (SELECT COUNT(*) FROM gold.fact_retraso_causa) causas,
       (SELECT COUNT(*) FROM gold.fact_interrupcion) interrupciones,
       (SELECT COUNT(*) FROM gold.fact_clima_diario) dias_clima;
SELECT COUNT(*) aeropuertos,SUM(CASE WHEN lat IS NOT NULL THEN 1 ELSE 0 END) con_referencia
FROM gold.dim_aeropuerto WHERE aeropuerto_key<>-1;
SELECT SUM(CAST(CASE WHEN o.lat IS NOT NULL THEN 1 ELSE 0 END AS bigint)
         +CASE WHEN d.lat IS NOT NULL THEN 1 ELSE 0 END) extremos_con_referencia,
       2*COUNT_BIG(*) extremos
FROM gold.fact_vuelo f JOIN gold.dim_aeropuerto o ON o.aeropuerto_key=f.origen_key
JOIN gold.dim_aeropuerto d ON d.aeropuerto_key=f.destino_key;
IF (SELECT SUM(CONVERT(bigint,distancia)) FROM silver.vuelo) <>
   (SELECT SUM(CONVERT(bigint,distancia)) FROM gold.fact_vuelo)
  THROW 50101,'Plata y Oro no concilian distancia',1;
IF (SELECT COUNT(*) FROM etl.carga WHERE fin IS NOT NULL)<2
  THROW 50102,'Se requieren dos cargas completas',1;
IF EXISTS(SELECT 1 FROM gold.fact_vuelo WHERE origen_key=-1 OR destino_key=-1 OR aerolinea_key=-1 OR ruta_key=-1)
  THROW 50103,'Clave de dimension inesperadamente desconocida',1;
BEGIN TRANSACTION;
EXEC gold.usp_aerolinea_scd2 '__SCD_TEST',1,'X1','20000101';
EXEC gold.usp_aerolinea_scd2 '__SCD_TEST',1,'X1','20000102';
EXEC gold.usp_aerolinea_scd2 '__SCD_TEST',1,'X2','20000103';
IF (SELECT COUNT(*) FROM gold.dim_aerolinea WHERE codigo='__SCD_TEST')<>2
 OR NOT EXISTS(SELECT 1 FROM gold.dim_aerolinea WHERE codigo='__SCD_TEST' AND iata='X1' AND hasta='20000103')
 OR NOT EXISTS(SELECT 1 FROM gold.dim_aerolinea WHERE codigo='__SCD_TEST' AND iata='X2' AND hasta IS NULL)
 THROW 50104,'Fallo prueba SCD2',1;
ROLLBACK;
SELECT 'SCD2: dos versiones, misma observacion no duplica, rollback' prueba;
BEGIN TRANSACTION;
CREATE USER prueba_pbi_bala WITHOUT LOGIN;
ALTER ROLE pbi_reader ADD MEMBER prueba_pbi_bala;
EXECUTE AS USER='prueba_pbi_bala';
IF HAS_PERMS_BY_NAME('gold.vw_fact_vuelo','OBJECT','SELECT')<>1
 OR COALESCE(HAS_PERMS_BY_NAME('bronze.vuelo','OBJECT','SELECT'),0)<>0
 OR COALESCE(HAS_PERMS_BY_NAME('silver.vuelo','OBJECT','SELECT'),0)<>0
 OR COALESCE(HAS_PERMS_BY_NAME('etl.carga','OBJECT','SELECT'),0)<>0
 OR COALESCE(HAS_PERMS_BY_NAME('gold.fact_vuelo','OBJECT','INSERT'),0)<>0
BEGIN
 REVERT;
 THROW 50105,'Fallo prueba permisos Power BI',1;
END;
REVERT;
ROLLBACK;
SELECT 'pbi_reader: lectura de Oro; sin SELECT Bronce ni INSERT Oro' prueba;


BEGIN TRANSACTION;
SELECT TOP(1) [FlightDate], [Reporting_Airline], [DOT_ID_Reporting_Airline], [IATA_CODE_Reporting_Airline], [Flight_Number_Reporting_Airline], [OriginAirportID], [Origin], [OriginCityName], [OriginState], [DestAirportID], [Dest], [DestCityName], [DestState], [CRSDepTime], [CRSArrTime], [ArrTime], [ArrDelay], [Cancelled], [CancellationCode], [Diverted], [Distance], [CarrierDelay], [WeatherDelay], [NASDelay], [SecurityDelay], [LateAircraftDelay] INTO #vuelo_prueba FROM bronze.vuelo ORDER BY fila;
TRUNCATE TABLE bronze.vuelo;
TRUNCATE TABLE silver.vuelo;
INSERT bronze.vuelo([FlightDate], [Reporting_Airline], [DOT_ID_Reporting_Airline], [IATA_CODE_Reporting_Airline], [Flight_Number_Reporting_Airline], [OriginAirportID], [Origin], [OriginCityName], [OriginState], [DestAirportID], [Dest], [DestCityName], [DestState], [CRSDepTime], [CRSArrTime], [ArrTime], [ArrDelay], [Cancelled], [CancellationCode], [Diverted], [Distance], [CarrierDelay], [WeatherDelay], [NASDelay], [SecurityDelay], [LateAircraftDelay])
SELECT [FlightDate], [Reporting_Airline], [DOT_ID_Reporting_Airline], [IATA_CODE_Reporting_Airline], [Flight_Number_Reporting_Airline], [OriginAirportID], [Origin], [OriginCityName], [OriginState], [DestAirportID], [Dest], [DestCityName], [DestState], [CRSDepTime], [CRSArrTime], [ArrTime], [ArrDelay], [Cancelled], [CancellationCode], [Diverted], [Distance], [CarrierDelay], [WeatherDelay], [NASDelay], [SecurityDelay], [LateAircraftDelay] FROM #vuelo_prueba CROSS JOIN (VALUES(1),(2),(3)) n(id);
UPDATE bronze.vuelo SET FlightDate='fecha-invalida' WHERE fila=3;
INSERT etl.carga DEFAULT VALUES;
DECLARE @prueba_calidad bigint=SCOPE_IDENTITY();
EXEC silver.usp_cargar @prueba_calidad;
IF (SELECT COUNT(*) FROM silver.vuelo)<>1
 OR (SELECT COUNT(*) FROM etl.rechazo WHERE run_id=@prueba_calidad AND regla='vuelo_duplicado')<>1
 OR (SELECT COUNT(*) FROM etl.rechazo WHERE run_id=@prueba_calidad AND regla='clave_o_estado_invalido')<>1
 THROW 50106,'Fallo prueba de calidad',1;

DECLARE @aeropuerto_prueba varchar(5)=(SELECT origen FROM silver.vuelo),
        @dot_prueba int=(SELECT origen_id FROM silver.vuelo);
DECLARE @sk_antes int=(SELECT aeropuerto_key FROM gold.dim_aeropuerto WHERE dot_id=@dot_prueba);
UPDATE silver.aeropuerto SET nombre=N'Prueba temporal de SCD1' WHERE iata=@aeropuerto_prueba;
EXEC gold.usp_cargar;
IF NOT EXISTS (
 SELECT 1 FROM gold.dim_aeropuerto WHERE dot_id=@dot_prueba AND aeropuerto_key=@sk_antes
   AND nombre=N'Prueba temporal de SCD1'
)
 THROW 50110,'Fallo prueba SCD1',1;
ROLLBACK;
SELECT 'SCD1: atributo actualizado con la misma clave sustituta, rollback' prueba;
SELECT 'Calidad: 3 entradas, 1 valida, 1 duplicada, 1 invalida, rollback' prueba;
SELECT fecha,COUNT(*) filas,
       SUM(CASE WHEN extremo_alto IS NOT NULL AND cerrada=0 THEN 1 ELSE 0 END) pistas_abiertas_en_inventario,
       SUM(CASE WHEN extremo_alto IS NOT NULL AND cerrada=0 THEN area_rectangular_pies2 ELSE 0 END) area_rectangular_pies2,
       SUM(CASE WHEN extremo_alto IS NULL THEN 1 ELSE 0 END) helisuperficies
FROM gold.vw_inventario_pista GROUP BY fecha ORDER BY fecha;
IF (SELECT COUNT(*) FROM etl.carga WHERE pistas_gold IS NOT NULL AND fin IS NOT NULL)<2
 THROW 50108,'Se requieren dos recargas completas con el inventario',1;
IF EXISTS(SELECT 1 FROM gold.fact_inventario_pista WHERE aeropuerto_key=-1)
 THROW 50109,'Inventario sin relacion con dim_aeropuerto',1;
SELECT SUM(CASE WHEN t.name LIKE 'fact[_]%' THEN 1 ELSE 0 END) hechos,
       SUM(CASE WHEN t.name LIKE 'dim[_]%' THEN 1 ELSE 0 END) dimensiones
FROM sys.tables t WHERE t.schema_id=SCHEMA_ID('gold');
