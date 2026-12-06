SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
IF OBJECT_ID('gold.fact_inventario_pista') IS NULL
BEGIN
    BEGIN TRANSACTION;
    CREATE TABLE gold.dim_pista (
        pista_key int IDENTITY PRIMARY KEY, ourairports_id int NOT NULL UNIQUE,
        extremo_bajo varchar(8), extremo_alto varchar(8)
    );
    CREATE TABLE gold.dim_superficie_pista (
        superficie_key int IDENTITY PRIMARY KEY, codigo varchar(32) NOT NULL UNIQUE, descripcion nvarchar(80)
    );
    CREATE TABLE gold.dim_estado_pista (
        estado_pista_key int PRIMARY KEY, iluminada bit, cerrada bit
    );
    CREATE TABLE gold.fact_inventario_pista (
        fecha_key int NOT NULL REFERENCES gold.dim_fecha, pista_key int NOT NULL REFERENCES gold.dim_pista,
        aeropuerto_key int NOT NULL REFERENCES gold.dim_aeropuerto,
        superficie_key int NOT NULL REFERENCES gold.dim_superficie_pista,
        estado_pista_key int NOT NULL REFERENCES gold.dim_estado_pista,
        largo_pies int NOT NULL CHECK(largo_pies>0), ancho_pies int NOT NULL CHECK(ancho_pies>0),
        PRIMARY KEY(fecha_key,pista_key)
    );
    CREATE INDEX IX_inventario_aeropuerto ON gold.fact_inventario_pista(aeropuerto_key,fecha_key);
    SET IDENTITY_INSERT gold.dim_pista ON;
    INSERT gold.dim_pista(pista_key,ourairports_id) VALUES(-1,-1);
    SET IDENTITY_INSERT gold.dim_pista OFF;
    SET IDENTITY_INSERT gold.dim_superficie_pista ON;
    INSERT gold.dim_superficie_pista(superficie_key,codigo,descripcion) VALUES(-1,'?',N'Desconocida');
    SET IDENTITY_INSERT gold.dim_superficie_pista OFF;
    INSERT gold.dim_estado_pista VALUES(-1,NULL,NULL),(1,0,0),(2,1,0),(3,0,1),(4,1,1);
    COMMIT TRANSACTION;
END;
GO
CREATE OR ALTER PROCEDURE gold.usp_inventario_pista @fecha date
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @fecha_key int=(SELECT fecha_key FROM gold.dim_fecha WHERE fecha=@fecha);
    IF @fecha_key IS NULL THROW 50004,'Fecha de inventario fuera del calendario',1;

    UPDATE d SET extremo_bajo=s.extremo_bajo,extremo_alto=s.extremo_alto
    FROM gold.dim_pista d JOIN silver.pista s ON s.id=d.ourairports_id;

    INSERT gold.dim_pista(ourairports_id,extremo_bajo,extremo_alto)
    SELECT s.id,s.extremo_bajo,s.extremo_alto FROM silver.pista s
    WHERE NOT EXISTS(SELECT 1 FROM gold.dim_pista d WHERE d.ourairports_id=s.id);

    INSERT gold.dim_superficie_pista(codigo,descripcion)
    SELECT DISTINCT s.superficie,
       CASE s.superficie WHEN 'ASP' THEN N'Asfalto' WHEN 'CON' THEN N'Concreto' ELSE s.superficie END
    FROM silver.pista s WHERE s.superficie IS NOT NULL
    AND NOT EXISTS(SELECT 1 FROM gold.dim_superficie_pista d WHERE d.codigo=s.superficie);

    DELETE FROM gold.fact_inventario_pista WHERE fecha_key=@fecha_key;

    INSERT gold.fact_inventario_pista
    SELECT @fecha_key,p.pista_key,COALESCE(a.aeropuerto_key,-1),COALESCE(t.superficie_key,-1),
           1+s.iluminada+2*s.cerrada,s.largo_pies,s.ancho_pies
    FROM silver.pista s JOIN gold.dim_pista p ON p.ourairports_id=s.id
    LEFT JOIN gold.dim_superficie_pista t ON t.codigo=s.superficie
    OUTER APPLY(SELECT TOP(1) aeropuerto_key FROM gold.dim_aeropuerto WHERE iata='SLC' ORDER BY aeropuerto_key DESC) a;
END;
GO
CREATE OR ALTER VIEW gold.vw_inventario_pista AS
SELECT i.*,f.fecha,a.iata,p.extremo_bajo,p.extremo_alto,t.descripcion superficie,e.iluminada,e.cerrada,
       CONVERT(bigint,i.largo_pies)*i.ancho_pies area_rectangular_pies2
FROM gold.fact_inventario_pista i JOIN gold.dim_fecha f ON f.fecha_key=i.fecha_key
JOIN gold.dim_aeropuerto a ON a.aeropuerto_key=i.aeropuerto_key
JOIN gold.dim_pista p ON p.pista_key=i.pista_key
JOIN gold.dim_superficie_pista t ON t.superficie_key=i.superficie_key
JOIN gold.dim_estado_pista e ON e.estado_pista_key=i.estado_pista_key;
GO
