SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
IF OBJECT_ID('gold.fact_vuelo') IS NULL
BEGIN
BEGIN TRANSACTION;
IF OBJECT_ID('gold.dim_fecha') IS NULL
CREATE TABLE gold.dim_fecha (
 fecha_key int IDENTITY PRIMARY KEY, fecha date NOT NULL UNIQUE, semana date, mes date, anio smallint
);
IF OBJECT_ID('gold.dim_hora') IS NULL
CREATE TABLE gold.dim_hora (hora_key int PRIMARY KEY, hora tinyint UNIQUE);
IF OBJECT_ID('gold.dim_aerolinea') IS NULL
CREATE TABLE gold.dim_aerolinea (
 aerolinea_key int IDENTITY PRIMARY KEY, codigo varchar(12) NOT NULL, dot_id int, iata varchar(8),
 desde date NOT NULL, hasta date NULL, UNIQUE(codigo,desde)
);
CREATE UNIQUE INDEX UX_aerolinea_actual ON gold.dim_aerolinea(codigo) WHERE hasta IS NULL;
CREATE TABLE gold.dim_aeropuerto (
 aeropuerto_key int IDENTITY PRIMARY KEY, dot_id int NOT NULL UNIQUE, iata varchar(5), nombre nvarchar(200),
 ciudad nvarchar(100), estado varchar(5), pais varchar(3), region varchar(12), tipo varchar(25),
 lat decimal(9,6), lon decimal(9,6), elevacion int
);
CREATE TABLE gold.dim_ruta (
 ruta_key int IDENTITY PRIMARY KEY, origen_dot int NOT NULL, destino_dot int NOT NULL,
 origen varchar(5), destino varchar(5), UNIQUE(origen_dot,destino_dot)
);
CREATE TABLE gold.dim_estado_vuelo (
 estado_key int PRIMARY KEY, cancelado bit, desviado bit, nombre nvarchar(40)
);
CREATE TABLE gold.dim_banda_distancia (banda_key int PRIMARY KEY, nombre varchar(20));
CREATE TABLE gold.dim_causa_retraso (causa_key int PRIMARY KEY, nombre varchar(30));
CREATE TABLE gold.dim_motivo_cancelacion (motivo_key int PRIMARY KEY, codigo varchar(1), nombre varchar(30));
CREATE TABLE gold.dim_estacion_meteo (estacion_key int PRIMARY KEY, codigo char(11), aeropuerto_iata varchar(5));

SET IDENTITY_INSERT gold.dim_fecha ON;
INSERT gold.dim_fecha(fecha_key,fecha) VALUES(-1,'19000101');
SET IDENTITY_INSERT gold.dim_fecha OFF;
SET IDENTITY_INSERT gold.dim_aerolinea ON;
INSERT gold.dim_aerolinea(aerolinea_key,codigo,desde) VALUES(-1,'?', '19000101');
SET IDENTITY_INSERT gold.dim_aerolinea OFF;
SET IDENTITY_INSERT gold.dim_aeropuerto ON;
INSERT gold.dim_aeropuerto(aeropuerto_key,dot_id,iata,nombre) VALUES(-1,-1,'?',N'Desconocido');
SET IDENTITY_INSERT gold.dim_aeropuerto OFF;
SET IDENTITY_INSERT gold.dim_ruta ON;
INSERT gold.dim_ruta(ruta_key,origen_dot,destino_dot,origen,destino) VALUES(-1,-1,-1,'?','?');
SET IDENTITY_INSERT gold.dim_ruta OFF;
INSERT gold.dim_hora VALUES(-1,NULL);
INSERT gold.dim_hora SELECT value+1,value FROM GENERATE_SERIES(0,23);
INSERT gold.dim_estado_vuelo VALUES(-1,NULL,NULL,N'Desconocido'),(1,0,0,N'Operado'),(2,1,0,N'Cancelado'),(3,0,1,N'Desviado'),(4,1,1,N'Cancelado y desviado');
INSERT gold.dim_banda_distancia VALUES(-1,'Desconocida'),(1,'1-499 mi'),(2,'500-999 mi'),(3,'1000-1499 mi'),(4,'1500+ mi');
INSERT gold.dim_causa_retraso VALUES(-1,'Desconocida'),(1,'Aerolinea'),(2,'Meteorologia'),(3,'NAS'),(4,'Seguridad'),(5,'Rotacion de aeronave');
INSERT gold.dim_motivo_cancelacion VALUES(-1,NULL,'Desconocido'),(1,'A','Aerolinea'),(2,'B','Meteorologia'),(3,'C','NAS'),(4,'D','Seguridad');
INSERT gold.dim_estacion_meteo VALUES(-1,NULL,NULL),(1,'USW00024127','SLC');

CREATE TABLE gold.fact_vuelo (
 vuelo_key bigint NOT NULL PRIMARY KEY,
 fecha_key int NOT NULL REFERENCES gold.dim_fecha, hora_key int NOT NULL REFERENCES gold.dim_hora,
 aerolinea_key int NOT NULL REFERENCES gold.dim_aerolinea, origen_key int NOT NULL REFERENCES gold.dim_aeropuerto,
 destino_key int NOT NULL REFERENCES gold.dim_aeropuerto, ruta_key int NOT NULL REFERENCES gold.dim_ruta,
 estado_key int NOT NULL REFERENCES gold.dim_estado_vuelo, banda_key int NOT NULL REFERENCES gold.dim_banda_distancia,
 numero varchar(12) NOT NULL, salida smallint NOT NULL, llegada_programada smallint, retraso smallint,
 distancia smallint NOT NULL, UNIQUE(fecha_key,aerolinea_key,numero,origen_key,destino_key,salida)
);
CREATE INDEX IX_vuelo_ruta_fecha ON gold.fact_vuelo(ruta_key,fecha_key) INCLUDE(estado_key,retraso);
CREATE TABLE gold.fact_retraso_causa (
 vuelo_key bigint NOT NULL REFERENCES gold.fact_vuelo, causa_key int NOT NULL REFERENCES gold.dim_causa_retraso,
 minutos smallint NOT NULL CHECK(minutos>0), PRIMARY KEY(vuelo_key,causa_key)
);
CREATE TABLE gold.fact_interrupcion (
 vuelo_key bigint NOT NULL PRIMARY KEY REFERENCES gold.fact_vuelo,
 motivo_key int NOT NULL REFERENCES gold.dim_motivo_cancelacion
);
CREATE TABLE gold.fact_clima_diario (
 fecha_key int NOT NULL REFERENCES gold.dim_fecha, estacion_key int NOT NULL REFERENCES gold.dim_estacion_meteo,
 precipitacion_mm decimal(8,1), nieve_mm int, profundidad_nieve_mm int,
 temperatura_max_c decimal(8,1), temperatura_min_c decimal(8,1), viento_ms decimal(8,1),
 PRIMARY KEY(fecha_key,estacion_key)
);
COMMIT TRANSACTION;
END;
GO
CREATE OR ALTER PROCEDURE gold.usp_aerolinea_scd2
    @codigo varchar(12), @dot_id int, @iata varchar(8), @desde date
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
       SELECT 1 FROM gold.dim_aerolinea WHERE codigo=@codigo AND hasta IS NULL
       AND (dot_id<>@dot_id OR ISNULL(iata,'')<>ISNULL(@iata,'')) AND desde<@desde
    )
    UPDATE gold.dim_aerolinea SET hasta=@desde WHERE codigo=@codigo AND hasta IS NULL;
    IF NOT EXISTS(SELECT 1 FROM gold.dim_aerolinea WHERE codigo=@codigo AND hasta IS NULL)
      INSERT gold.dim_aerolinea(codigo,dot_id,iata,desde) VALUES(@codigo,@dot_id,@iata,@desde);
END;
GO
CREATE OR ALTER PROCEDURE gold.usp_cargar @fecha_inventario date=NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @inicio date=(SELECT MIN(fecha) FROM silver.vuelo),
            @fin date=(SELECT MAX(fecha) FROM silver.vuelo);
    IF @inicio IS NULL THROW 50001,'No existen vuelos validos',1;
    SET @inicio=DATEFROMPARTS(YEAR(@inicio),1,1);
    SET @fin=DATEFROMPARTS(YEAR(@fin)+1,12,31);
    IF @fecha_inventario>@fin SET @fin=DATEFROMPARTS(YEAR(@fecha_inventario),12,31);
    INSERT gold.dim_fecha(fecha,semana,mes,anio)
    SELECT d.fecha,DATEADD(day,-(DATEDIFF(day,'19000101',d.fecha)%7),d.fecha),
           DATEFROMPARTS(YEAR(d.fecha),MONTH(d.fecha),1),YEAR(d.fecha)
    FROM GENERATE_SERIES(0,DATEDIFF(day,@inicio,@fin)) n
    CROSS APPLY(VALUES(DATEADD(day,n.value,@inicio))) d(fecha)
    WHERE NOT EXISTS(SELECT 1 FROM gold.dim_fecha f WHERE f.fecha=d.fecha);

    WITH observados AS (
       SELECT aerolinea, aerolinea_dot, aerolinea_iata, fecha,
              LAG(aerolinea_iata) OVER(PARTITION BY aerolinea ORDER BY fecha) iata_anterior,
              LAG(aerolinea_dot) OVER(PARTITION BY aerolinea ORDER BY fecha) dot_anterior
       FROM (SELECT aerolinea,fecha,MIN(aerolinea_dot) aerolinea_dot,MIN(aerolinea_iata) aerolinea_iata
             FROM silver.vuelo GROUP BY aerolinea,fecha) a
    )
    SELECT aerolinea, aerolinea_dot, aerolinea_iata, fecha INTO #cambio
    FROM observados WHERE dot_anterior IS NULL OR dot_anterior<>aerolinea_dot
                         OR ISNULL(iata_anterior,'')<>ISNULL(aerolinea_iata,'');
    DECLARE @codigo varchar(12),@dot int,@iata varchar(8),@fecha date;
    DECLARE cambios CURSOR LOCAL FAST_FORWARD FOR
        SELECT aerolinea,aerolinea_dot,aerolinea_iata,fecha FROM #cambio ORDER BY fecha,aerolinea;
    OPEN cambios;
    FETCH NEXT FROM cambios INTO @codigo,@dot,@iata,@fecha;
    WHILE @@FETCH_STATUS=0
    BEGIN
        EXEC gold.usp_aerolinea_scd2 @codigo,@dot,@iata,@fecha;
        FETCH NEXT FROM cambios INTO @codigo,@dot,@iata,@fecha;
    END;
    CLOSE cambios;
    DEALLOCATE cambios;

    WITH a AS (
        SELECT origen_id id, origen iata, origen_ciudad ciudad, origen_estado estado, fecha,fila FROM silver.vuelo
        UNION ALL
        SELECT destino_id,destino,destino_ciudad,destino_estado,fecha,fila FROM silver.vuelo
    ), reciente AS (
        SELECT *,ROW_NUMBER() OVER(PARTITION BY id ORDER BY fecha DESC,fila DESC) rn FROM a
    )
    SELECT r.id,r.iata,COALESCE(s.nombre,r.ciudad) nombre,r.ciudad,r.estado,
           s.pais,s.region,s.tipo,s.lat,s.lon,s.elevacion INTO #aeropuerto
    FROM reciente r LEFT JOIN silver.aeropuerto s ON s.iata=r.iata WHERE r.rn=1;
    UPDATE g SET iata=a.iata,nombre=a.nombre,ciudad=a.ciudad,estado=a.estado,pais=a.pais,
                 region=a.region,tipo=a.tipo,lat=a.lat,lon=a.lon,elevacion=a.elevacion
    FROM gold.dim_aeropuerto g JOIN #aeropuerto a ON a.id=g.dot_id;
    INSERT gold.dim_aeropuerto(dot_id,iata,nombre,ciudad,estado,pais,region,tipo,lat,lon,elevacion)
    SELECT id,iata,nombre,ciudad,estado,pais,region,tipo,lat,lon,elevacion FROM #aeropuerto a
    WHERE NOT EXISTS(SELECT 1 FROM gold.dim_aeropuerto g WHERE g.dot_id=a.id);

    INSERT gold.dim_ruta(origen_dot,destino_dot,origen,destino)
    SELECT origen_id,destino_id,MIN(origen),MIN(destino) FROM silver.vuelo v
    WHERE NOT EXISTS(SELECT 1 FROM gold.dim_ruta r WHERE r.origen_dot=v.origen_id AND r.destino_dot=v.destino_id)
    GROUP BY origen_id,destino_id;

    DELETE gold.fact_retraso_causa;
    DELETE gold.fact_interrupcion;
    DELETE gold.fact_clima_diario;
    DELETE gold.fact_vuelo;
    INSERT gold.fact_vuelo(vuelo_key,fecha_key,hora_key,aerolinea_key,origen_key,destino_key,ruta_key,
                          estado_key,banda_key,numero,salida,llegada_programada,retraso,distancia)
    SELECT v.fila,f.fecha_key,CASE WHEN v.salida=2400 THEN 1 ELSE v.salida/100+1 END,
           COALESCE(a.aerolinea_key,-1),COALESCE(o.aeropuerto_key,-1),COALESCE(d.aeropuerto_key,-1),
           COALESCE(r.ruta_key,-1),1+v.cancelado+2*v.desviado,
           CASE WHEN v.distancia<500 THEN 1 WHEN v.distancia<1000 THEN 2 WHEN v.distancia<1500 THEN 3 ELSE 4 END,
           v.numero,v.salida,v.llegada_programada,v.retraso,v.distancia
    FROM silver.vuelo v JOIN gold.dim_fecha f ON f.fecha=v.fecha
    LEFT JOIN gold.dim_aerolinea a ON a.codigo=v.aerolinea AND v.fecha>=a.desde AND (a.hasta IS NULL OR v.fecha<a.hasta)
    LEFT JOIN gold.dim_aeropuerto o ON o.dot_id=v.origen_id
    LEFT JOIN gold.dim_aeropuerto d ON d.dot_id=v.destino_id
    LEFT JOIN gold.dim_ruta r ON r.origen_dot=v.origen_id AND r.destino_dot=v.destino_id;

    INSERT gold.fact_retraso_causa
    SELECT v.fila,c.causa_key,c.minutos
    FROM silver.vuelo v CROSS APPLY (VALUES(1,v.causa_aerolinea),(2,v.causa_clima),(3,v.causa_nas),
                                           (4,v.causa_seguridad),(5,v.causa_rotacion)) c(causa_key,minutos)
    WHERE v.retraso>=15 AND c.minutos>0;
    INSERT gold.fact_interrupcion
    SELECT v.fila,COALESCE(m.motivo_key,-1) FROM silver.vuelo v
    LEFT JOIN gold.dim_motivo_cancelacion m ON v.cancelado=1 AND m.codigo=v.motivo
    WHERE v.cancelado=1 OR v.desviado=1;
    INSERT gold.fact_clima_diario
    SELECT f.fecha_key,e.estacion_key,
           MAX(CASE WHEN c.elemento='PRCP' THEN c.valor/10.0 END),
           MAX(CASE WHEN c.elemento='SNOW' THEN c.valor END),
           MAX(CASE WHEN c.elemento='SNWD' THEN c.valor END),
           MAX(CASE WHEN c.elemento='TMAX' THEN c.valor/10.0 END),
           MAX(CASE WHEN c.elemento='TMIN' THEN c.valor/10.0 END),
           MAX(CASE WHEN c.elemento='AWND' THEN c.valor/10.0 END)
    FROM silver.clima c JOIN gold.dim_fecha f ON f.fecha=c.fecha
    JOIN gold.dim_estacion_meteo e ON e.codigo=c.estacion
    WHERE c.fecha BETWEEN (SELECT MIN(fecha) FROM silver.vuelo) AND (SELECT MAX(fecha) FROM silver.vuelo)
    GROUP BY f.fecha_key,e.estacion_key;
END;
GO
