IF DB_ID(N'$(INF432_DB)') IS NULL
    EXEC(N'CREATE DATABASE [$(INF432_DB)]');
GO
USE [$(INF432_DB)];
GO
IF SCHEMA_ID('bronze') IS NULL EXEC('CREATE SCHEMA bronze');
IF SCHEMA_ID('silver') IS NULL EXEC('CREATE SCHEMA silver');
IF SCHEMA_ID('gold') IS NULL EXEC('CREATE SCHEMA gold');
IF SCHEMA_ID('etl') IS NULL EXEC('CREATE SCHEMA etl');
IF DATABASE_PRINCIPAL_ID('pbi_reader') IS NULL CREATE ROLE pbi_reader;
GRANT SELECT ON SCHEMA::gold TO pbi_reader;
IF OBJECT_ID('etl.carga') IS NULL
CREATE TABLE etl.carga (
    run_id bigint IDENTITY PRIMARY KEY,
    inicio datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
    fin datetime2 NULL,
    vuelos_bronze int NULL,
    vuelos_silver int NULL,
    rechazados int NULL,
    vuelos_gold int NULL,
    aeropuertos_bronze int NULL,
    clima_bronze int NULL,
    clima_silver int NULL,
    clima_gold int NULL,
    rechazos_fuente int NULL,
    exclusiones_alcance int NULL,
    diagnosticos_fuente int NULL
);
IF OBJECT_ID('etl.rechazo') IS NULL
CREATE TABLE etl.rechazo (
    run_id bigint NOT NULL REFERENCES etl.carga(run_id),
    fila bigint NOT NULL,
    regla varchar(64) NOT NULL,
    PRIMARY KEY(run_id, fila)
);
IF COL_LENGTH('etl.carga','rechazos_fuente') IS NULL
    ALTER TABLE etl.carga ADD rechazos_fuente int NULL, exclusiones_alcance int NULL,
        diagnosticos_fuente int NULL;
IF OBJECT_ID('etl.rechazo_fuente') IS NULL
CREATE TABLE etl.rechazo_fuente (
    rechazo_fuente_id bigint IDENTITY PRIMARY KEY,
    run_id bigint NOT NULL REFERENCES etl.carga(run_id),
    fuente varchar(32) NOT NULL,
    archivo nvarchar(260) NOT NULL,
    fila bigint NOT NULL,
    clave_negocio nvarchar(200) NULL,
    valor_original nvarchar(4000) NULL,
    regla varchar(64) NOT NULL,
    motivo nvarchar(500) NOT NULL,
    clasificacion varchar(16) NOT NULL,
    procesado datetime2 NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT CK_rechazo_fuente_clasificacion CHECK (clasificacion IN ('calidad','alcance','diagnostico'))
);
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='IX_rechazo_fuente_run_regla' AND object_id=OBJECT_ID('etl.rechazo_fuente'))
    CREATE INDEX IX_rechazo_fuente_run_regla ON etl.rechazo_fuente(run_id, fuente, clasificacion, regla);
GO
CREATE OR ALTER PROCEDURE etl.usp_registrar_rechazos_fuente @run_id bigint
AS
BEGIN
    SET NOCOUNT ON;
    INSERT etl.rechazo_fuente(run_id,fuente,archivo,fila,clave_negocio,valor_original,regla,motivo,clasificacion)
    SELECT @run_id,fuente,archivo,fila,clave_negocio,valor_original,regla,motivo,clasificacion
    FROM #rechazo_fuente;
END;
GO
