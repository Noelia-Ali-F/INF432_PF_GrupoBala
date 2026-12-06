IF DB_ID(N'DW_INF432_Bala') IS NULL
    EXEC(N'CREATE DATABASE DW_INF432_Bala');
GO
USE DW_INF432_Bala;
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
    clima_gold int NULL
);
IF OBJECT_ID('etl.rechazo') IS NULL
CREATE TABLE etl.rechazo (
    run_id bigint NOT NULL REFERENCES etl.carga(run_id),
    fila bigint NOT NULL,
    regla varchar(64) NOT NULL,
    PRIMARY KEY(run_id, fila)
);
GO
