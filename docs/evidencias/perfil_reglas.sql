-- Auditoría posterior de solo lectura sobre DW_INF432_Bala.
-- Conteos mutuamente excluyentes cuando se indica precedencia.
SET NOCOUNT ON;
IF DB_NAME() <> 'DW_INF432_Bala' THROW 50130,'Base inesperada para perfil de evidencia.',1;

-- Aeropuertos: factores de descarte según silver.usp_cargar.
WITH parsed AS (
  SELECT fila, UPPER(TRIM(iata_code)) iata, LEN(TRIM(iata_code)) largo,
    TRY_CONVERT(int,id) id_num FROM bronze.aeropuerto
), valid AS (
  SELECT *, ROW_NUMBER() OVER(PARTITION BY iata ORDER BY id_num,fila) n
  FROM parsed WHERE largo BETWEEN 1 AND 5 AND id_num>0
), diagnostico AS (
  SELECT 'aeropuerto' fuente, CASE
    WHEN p.largo IS NULL OR p.largo NOT BETWEEN 1 AND 5 THEN 'IATA longitud invalida o ausente'
    WHEN p.id_num IS NULL OR p.id_num <= 0 THEN 'ID no convertible o no positivo'
    WHEN v.n>1 THEN 'IATA duplicado: permanecio el menor ID'
    ELSE 'Aceptado' END regla
  FROM parsed p LEFT JOIN valid v ON v.fila=p.fila
), reglas AS (
  SELECT regla FROM (VALUES ('IATA longitud invalida o ausente'),('ID no convertible o no positivo'),
    ('IATA duplicado: permanecio el menor ID'),('Aceptado')) r(regla)
)
SELECT 'aeropuerto' fuente,r.regla, COUNT_BIG(d.regla) filas
FROM reglas r LEFT JOIN diagnostico d ON d.regla=r.regla GROUP BY r.regla
UNION ALL SELECT 'aeropuerto','Total Bronce',COUNT_BIG(*) FROM bronze.aeropuerto
UNION ALL SELECT 'aeropuerto','Total Plata real',COUNT_BIG(*) FROM silver.aeropuerto;

-- Auditoría de atributos. Texto vacío y nulo se diagnostican por separado del resultado de TRY_CONVERT.
SELECT 'aeropuerto' fuente,atributo,
 SUM(CAST(CASE WHEN NULLIF(TRIM(valor),'') IS NULL THEN 1 ELSE 0 END AS bigint)) vacios_o_nulos,
 SUM(CAST(CASE WHEN NULLIF(TRIM(valor),'') IS NOT NULL AND tipado_invalido=1 THEN 1 ELSE 0 END AS bigint)) no_convertibles_no_vacios,
 SUM(CAST(fuera_rango AS bigint)) fuera_rango,
 SUM(CAST(CASE WHEN no_normalizado=1 THEN 1 ELSE 0 END AS bigint)) con_cambio_trim_o_mayuscula
FROM bronze.aeropuerto a CROSS APPLY(VALUES
  ('id',a.id,IIF(TRY_CONVERT(int,a.id) IS NULL,1,0),IIF(TRY_CONVERT(int,a.id)<=0,1,0),0),
  ('ident',a.ident,0,0,0),
  ('iata_code',a.iata_code,0,IIF(LEN(TRIM(a.iata_code)) NOT BETWEEN 1 AND 5,1,0),IIF(
     HASHBYTES('SHA2_256',a.iata_code)<>HASHBYTES('SHA2_256',UPPER(TRIM(a.iata_code))),1,0)),
  ('name',a.name,0,0,IIF(DATALENGTH(a.name)<>DATALENGTH(TRIM(a.name)),1,0)),
  ('type',a.type,0,0,IIF(DATALENGTH(a.type)<>DATALENGTH(TRIM(a.type)),1,0)),
  ('iso_country',a.iso_country,0,0,0),
  ('iso_region',a.iso_region,0,0,0),
  ('municipality',a.municipality,0,0,IIF(DATALENGTH(a.municipality)<>DATALENGTH(TRIM(a.municipality)),1,0)),
  ('latitude_deg',a.latitude_deg,IIF(TRY_CONVERT(decimal(9,6),a.latitude_deg) IS NULL,1,0),
    IIF(TRY_CONVERT(decimal(9,6),a.latitude_deg) NOT BETWEEN -90 AND 90,1,0),0),
  ('longitude_deg',a.longitude_deg,IIF(TRY_CONVERT(decimal(9,6),a.longitude_deg) IS NULL,1,0),
    IIF(TRY_CONVERT(decimal(9,6),a.longitude_deg) NOT BETWEEN -180 AND 180,1,0),0),
  ('elevation_ft',a.elevation_ft,IIF(TRY_CONVERT(int,a.elevation_ft) IS NULL,1,0),0,0)
) p(atributo,valor,tipado_invalido,fuera_rango,no_normalizado)
GROUP BY atributo ORDER BY atributo;

SELECT COUNT_BIG(*) aeropuertos_oro,
 SUM(CAST(CASE WHEN a.lat IS NOT NULL AND a.lon IS NOT NULL THEN 1 ELSE 0 END AS int)) coordenadas_presentes,
 SUM(CAST(CASE WHEN s.iata IS NOT NULL THEN 1 ELSE 0 END AS int)) enlazados_plata
FROM gold.dim_aeropuerto a LEFT JOIN silver.aeropuerto s ON s.iata=a.iata WHERE a.aeropuerto_key<>-1;

-- Candidatos meteorológicos: hasta 31 por línea y clasificación en orden de precedencia.
-- Fecha inexistente precede al centinela para separar el relleno de días de los faltantes reales.
WITH slots AS (
  SELECT b.fila,d.value dia, DATALENGTH(b.linea) largo_bytes, LEFT(b.linea,11) estacion,
    TRY_CONVERT(date,SUBSTRING(b.linea,12,6)+RIGHT('0'+CONVERT(varchar(2),d.value),2),112) fecha,
    SUBSTRING(b.linea,18,4) elemento, TRY_CONVERT(int,SUBSTRING(b.linea,22+8*(d.value-1),5)) valor,
    SUBSTRING(b.linea,28+8*(d.value-1),1) qflag
  FROM bronze.clima b CROSS JOIN GENERATE_SERIES(1,31) d
), elegibles AS (
  SELECT *,ROW_NUMBER() OVER(PARTITION BY estacion,fecha,elemento ORDER BY valor DESC,fila,dia) n
  FROM slots WHERE largo_bytes=538 AND qflag=' ' AND fecha IS NOT NULL AND valor<>-9999
), c AS (
  SELECT s.elemento, CASE
    WHEN s.largo_bytes IS NULL OR s.largo_bytes<>538 THEN 'Longitud de linea invalida'
    WHEN s.fecha IS NULL THEN 'Dia no existe en calendario'
    WHEN s.qflag<>' ' THEN 'QFLAG indica control de calidad'
    WHEN s.valor IS NULL THEN 'Valor no convertible'
    WHEN s.valor=-9999 THEN 'Centinela de faltante'
    WHEN e.n>1 THEN 'Duplicado estacion fecha elemento'
    ELSE 'Conservado en Plata' END regla
  FROM slots s LEFT JOIN elegibles e ON e.fila=s.fila AND e.dia=s.dia
), reglas AS (
  SELECT regla FROM (VALUES ('Longitud de linea invalida'),('Dia no existe en calendario'),
    ('QFLAG indica control de calidad'),('Valor no convertible'),('Centinela de faltante'),
    ('Duplicado estacion fecha elemento'),('Conservado en Plata')) r(regla)
), elem AS (SELECT DISTINCT elemento FROM c)
SELECT elem.elemento,r.regla,COUNT_BIG(c.regla) posiciones
FROM elem CROSS JOIN reglas r LEFT JOIN c ON c.elemento=elem.elemento AND c.regla=r.regla
GROUP BY elem.elemento,r.regla ORDER BY elem.elemento,r.regla;

-- Banderas efectivas: los campos MFLAG y SFLAG no excluyen registros.
WITH flags AS (
 SELECT SUBSTRING(b.linea,18,4) elemento, TRY_CONVERT(date,SUBSTRING(b.linea,12,6)+RIGHT('0'+CONVERT(varchar(2),d.value),2),112) fecha,
  SUBSTRING(b.linea,27+8*(d.value-1),1) mflag, SUBSTRING(b.linea,28+8*(d.value-1),1) qflag,
  SUBSTRING(b.linea,29+8*(d.value-1),1) sflag
 FROM bronze.clima b CROSS JOIN GENERATE_SERIES(1,31) d WHERE DATALENGTH(b.linea)=538
)
SELECT elemento, NULLIF(qflag,' ') qflag,COUNT_BIG(*) posiciones
FROM flags WHERE fecha IS NOT NULL GROUP BY elemento,qflag ORDER BY elemento,qflag;

WITH periodo AS (SELECT MIN(fecha) desde,MAX(fecha) hasta FROM silver.vuelo)
SELECT elemento,COUNT_BIG(*) plata,MIN(fecha) primera,MAX(fecha) ultima,
  SUM(CAST(CASE WHEN fecha BETWEEN desde AND hasta THEN 1 ELSE 0 END AS bigint)) en_ventana_oro,
  SUM(CAST(CASE WHEN fecha NOT BETWEEN desde AND hasta THEN 1 ELSE 0 END AS bigint)) fuera_ventana_oro,
  SUM(CAST(CASE WHEN elemento IN ('PRCP','SNOW','SNWD','AWND') AND valor<0 THEN 1 ELSE 0 END AS bigint)) negativos_no_temperatura
FROM silver.clima CROSS JOIN periodo GROUP BY elemento ORDER BY elemento;

SELECT COUNT_BIG(*) dias_oro,COUNT(precipitacion_mm) PRCP,COUNT(nieve_mm) SNOW,COUNT(profundidad_nieve_mm) SNWD,
       COUNT(temperatura_max_c) TMAX,COUNT(temperatura_min_c) TMIN,COUNT(viento_ms) AWND,
       SUM(IIF(temperatura_max_c<temperatura_min_c,1,0)) dias_TMAX_menor_TMIN
FROM gold.fact_clima_diario;

-- Rechazos realmente persistidos en los dos run_id de la versión final; el cero procede de COUNT.
WITH reglas AS (
  SELECT regla FROM (VALUES ('clave_o_estado_invalido'),('vuelo_duplicado'),
  ('clave_o_geometria_invalida'),('pista_duplicada')) r(regla)
), r AS (
 SELECT run_id,regla FROM etl.rechazo WHERE run_id IN (4,5)
 UNION ALL SELECT run_id,regla FROM etl.rechazo_pista WHERE run_id IN (4,5)
)
SELECT c.run_id,reglas.regla,COUNT_BIG(r.regla) filas
FROM etl.carga c CROSS JOIN reglas LEFT JOIN r ON r.run_id=c.run_id AND r.regla=reglas.regla
WHERE c.run_id IN (4,5) AND c.fin IS NOT NULL GROUP BY c.run_id,reglas.regla ORDER BY c.run_id,reglas.regla;
