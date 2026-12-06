SET NOCOUNT ON;
IF DB_NAME() <> 'DW_INF432_Bala' THROW 50130,'Base inesperada para perfil de evidencia.',1;
WITH control AS (
  SELECT a.iata_code,
    IIF(s.elevacion=0,1,0) como_cero,
    IIF(EXISTS(SELECT 1 FROM gold.dim_aeropuerto g WHERE g.iata=s.iata AND g.aeropuerto_key<>-1),1,0) enlaza_oro
  FROM bronze.aeropuerto a LEFT JOIN silver.aeropuerto s ON s.iata=a.iata_code
  WHERE NULLIF(TRIM(a.elevation_ft),'') IS NULL
)
SELECT COUNT_BIG(*) faltantes_texto,SUM(como_cero) convertidos_a_cero,SUM(enlaza_oro) enlazados_oro FROM control;
