IF OBJECT_ID('silver.vuelo') IS NULL
CREATE TABLE silver.vuelo (
    fila bigint PRIMARY KEY, fecha date NOT NULL, aerolinea varchar(12) NOT NULL,
    aerolinea_dot int NOT NULL, aerolinea_iata varchar(8) NULL, numero varchar(12) NOT NULL,
    origen_id int NOT NULL, origen varchar(5) NOT NULL, origen_ciudad nvarchar(100), origen_estado varchar(5),
    destino_id int NOT NULL, destino varchar(5) NOT NULL, destino_ciudad nvarchar(100), destino_estado varchar(5),
    salida smallint NOT NULL, llegada_programada smallint NULL, retraso smallint NULL,
    cancelado bit NOT NULL, desviado bit NOT NULL, motivo varchar(1), distancia smallint NOT NULL,
    causa_aerolinea smallint, causa_clima smallint, causa_nas smallint, causa_seguridad smallint, causa_rotacion smallint,
    UNIQUE(fecha, aerolinea, numero, origen_id, destino_id, salida)
);
IF OBJECT_ID('silver.aeropuerto') IS NULL
CREATE TABLE silver.aeropuerto (
    iata varchar(5) PRIMARY KEY, id int NOT NULL, nombre nvarchar(200), tipo varchar(25), pais varchar(3),
    region varchar(12), municipio nvarchar(150), lat decimal(9,6), lon decimal(9,6), elevacion int
);
IF OBJECT_ID('silver.clima') IS NULL
CREATE TABLE silver.clima (
    estacion char(11) NOT NULL, fecha date NOT NULL, elemento char(4) NOT NULL, valor int NOT NULL,
    PRIMARY KEY(estacion, fecha, elemento)
);
GO
CREATE OR ALTER PROCEDURE silver.usp_cargar @run_id bigint
AS
BEGIN
    SET NOCOUNT ON;
    DELETE silver.vuelo;
    DELETE silver.aeropuerto;
    DELETE silver.clima;

    SELECT fila, TRY_CONVERT(date, FlightDate, 23) fecha,
           NULLIF(UPPER(TRIM(TRIM(NCHAR(0) FROM Reporting_Airline))), '') aerolinea,
           TRY_CONVERT(int, DOT_ID_Reporting_Airline) aerolinea_dot,
           NULLIF(UPPER(TRIM(TRIM(NCHAR(0) FROM IATA_CODE_Reporting_Airline))), '') aerolinea_iata,
           NULLIF(TRIM(TRIM(NCHAR(0) FROM Flight_Number_Reporting_Airline)), '') numero,
           TRY_CONVERT(int, OriginAirportID) origen_id, UPPER(TRIM(TRIM(NCHAR(0) FROM Origin))) origen,
           TRIM(TRIM(NCHAR(0) FROM OriginCityName)) origen_ciudad, UPPER(TRIM(TRIM(NCHAR(0) FROM OriginState))) origen_estado,
           TRY_CONVERT(int, DestAirportID) destino_id, UPPER(TRIM(TRIM(NCHAR(0) FROM Dest))) destino,
           TRIM(TRIM(NCHAR(0) FROM DestCityName)) destino_ciudad, UPPER(TRIM(TRIM(NCHAR(0) FROM DestState))) destino_estado,
           TRY_CONVERT(smallint, NULLIF(TRIM(CRSDepTime), '')) salida,
           TRY_CONVERT(smallint, NULLIF(TRIM(CRSArrTime), '')) llegada_programada,
           TRY_CONVERT(smallint, NULLIF(TRIM(ArrTime), '')) llegada_real,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(ArrDelay), ''))) retraso,
           TRY_CONVERT(int, TRY_CONVERT(decimal(3,2), NULLIF(TRIM(Cancelled), ''))) cancelado,
           TRY_CONVERT(int, TRY_CONVERT(decimal(3,2), NULLIF(TRIM(Diverted), ''))) desviado,
           NULLIF(TRIM(TRIM(NCHAR(0) FROM CancellationCode)), '') motivo,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(Distance), ''))) distancia,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(CarrierDelay), ''))) causa_aerolinea,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(WeatherDelay), ''))) causa_clima,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(NASDelay), ''))) causa_nas,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(SecurityDelay), ''))) causa_seguridad,
           TRY_CONVERT(smallint, TRY_CONVERT(decimal(10,2), NULLIF(TRIM(LateAircraftDelay), ''))) causa_rotacion
    INTO #tipado FROM bronze.vuelo;

    INSERT etl.rechazo
    SELECT @run_id, fila, 'clave_o_estado_invalido'
    FROM #tipado
    WHERE fecha IS NULL OR aerolinea IS NULL OR aerolinea_dot IS NULL OR numero IS NULL
       OR ISNULL(origen_id,0)<=0 OR ISNULL(destino_id,0)<=0 OR NULLIF(origen,'') IS NULL
       OR NULLIF(destino,'') IS NULL OR (origen<>'SLC' AND destino<>'SLC')
       OR salida IS NULL OR salida NOT BETWEEN 0 AND 2400 OR salida%100>=60
       OR cancelado IS NULL OR cancelado NOT IN (0,1) OR desviado IS NULL OR desviado NOT IN (0,1)
       OR ISNULL(distancia,0)<=0;
    SELECT t.*, ROW_NUMBER() OVER (
       PARTITION BY fecha,aerolinea,numero,origen_id,destino_id,salida
       ORDER BY fila) AS duplicado
    INTO #validos FROM #tipado t
    WHERE NOT EXISTS(SELECT 1 FROM etl.rechazo r WHERE r.run_id=@run_id AND r.fila=t.fila);
    INSERT etl.rechazo SELECT @run_id, fila, 'vuelo_duplicado' FROM #validos WHERE duplicado>1;
    INSERT silver.vuelo
    SELECT fila,fecha,aerolinea,aerolinea_dot,aerolinea_iata,numero,origen_id,origen,origen_ciudad,origen_estado,
           destino_id,destino,destino_ciudad,destino_estado,salida,llegada_programada,
           CASE WHEN cancelado=0 AND desviado=0 AND llegada_real IS NOT NULL
                     AND (llegada_real<>0 OR retraso<>0) THEN retraso END,
           cancelado,desviado,motivo,distancia,causa_aerolinea,causa_clima,causa_nas,causa_seguridad,causa_rotacion
    FROM #validos WHERE duplicado=1;

    WITH a AS (
        SELECT *, ROW_NUMBER() OVER(PARTITION BY UPPER(TRIM(iata_code)) ORDER BY TRY_CONVERT(int,id),fila) n
        FROM bronze.aeropuerto WHERE LEN(TRIM(iata_code)) BETWEEN 1 AND 5 AND TRY_CONVERT(int,id)>0
    )
    INSERT silver.aeropuerto
    SELECT UPPER(TRIM(iata_code)), TRY_CONVERT(int,id), TRIM(name), TRIM(type), iso_country, iso_region,
           TRIM(municipality), TRY_CONVERT(decimal(9,6),latitude_deg),
           TRY_CONVERT(decimal(9,6),longitude_deg), TRY_CONVERT(int,NULLIF(TRIM(elevation_ft),''))
    FROM a WHERE n=1;

    WITH datos AS (
        SELECT LEFT(linea,11) estacion, TRY_CONVERT(date,SUBSTRING(linea,12,6)+RIGHT('0'+CONVERT(varchar(2),d.value),2),112) fecha,
               SUBSTRING(linea,18,4) elemento, TRY_CONVERT(int,SUBSTRING(linea,22+8*(d.value-1),5)) valor
        FROM bronze.clima CROSS JOIN GENERATE_SERIES(1,31) d
        WHERE DATALENGTH(linea)=538 AND SUBSTRING(linea,28+8*(d.value-1),1)=' '
    )
    INSERT silver.clima
    SELECT estacion,fecha,elemento,MAX(valor) FROM datos
    WHERE fecha IS NOT NULL AND valor<>-9999
    GROUP BY estacion,fecha,elemento;
END;
GO
