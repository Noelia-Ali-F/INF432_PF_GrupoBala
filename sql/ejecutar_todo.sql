SET NOCOUNT ON;
IF DB_NAME()<>'DW_INF432_Bala' THROW 50000,'Base incorrecta',1;
SET XACT_ABORT ON;

DECLARE @esperados int=TRY_CONVERT(int,SESSION_CONTEXT(N'inf432_vuelos_esperados')),
        @pistas_esperadas int=TRY_CONVERT(int,SESSION_CONTEXT(N'inf432_pistas_esperadas')),
        @fecha_inventario date=TRY_CONVERT(date,SESSION_CONTEXT(N'inf432_fecha_inventario'));

IF @esperados IS NULL OR @pistas_esperadas IS NULL OR @fecha_inventario IS NULL OR @@TRANCOUNT=0
    THROW 50005,'Cargue las tablas temporales de origen mediante etl/cargar.py',1;

TRUNCATE TABLE bronze.vuelo;
TRUNCATE TABLE bronze.aeropuerto;
TRUNCATE TABLE bronze.clima;
TRUNCATE TABLE bronze.pista;
EXEC bronze.usp_vuelo;
EXEC bronze.usp_aeropuerto;
EXEC bronze.usp_clima;
EXEC bronze.usp_pista;

INSERT etl.carga DEFAULT VALUES;
DECLARE @id bigint=SCOPE_IDENTITY();
EXEC silver.usp_cargar @id;
EXEC silver.usp_pistas @id;
EXEC gold.usp_cargar @fecha_inventario;
EXEC gold.usp_inventario_pista @fecha_inventario;
UPDATE etl.carga SET fin=SYSUTCDATETIME(),
    vuelos_bronze=(SELECT COUNT(*) FROM bronze.vuelo),
    vuelos_silver=(SELECT COUNT(*) FROM silver.vuelo),
    rechazados=(SELECT COUNT(*) FROM etl.rechazo WHERE run_id=@id),
    vuelos_gold=(SELECT COUNT(*) FROM gold.fact_vuelo),
    aeropuertos_bronze=(SELECT COUNT(*) FROM bronze.aeropuerto),
    clima_bronze=(SELECT COUNT(*) FROM bronze.clima),
    clima_silver=(SELECT COUNT(*) FROM silver.clima),
    clima_gold=(SELECT COUNT(*) FROM gold.fact_clima_diario),
    fecha_inventario=@fecha_inventario,
    pistas_bronze=(SELECT COUNT(*) FROM bronze.pista),
    pistas_silver=(SELECT COUNT(*) FROM silver.pista),
    pistas_rechazadas=(SELECT COUNT(*) FROM etl.rechazo_pista WHERE run_id=@id),
    pistas_gold=(SELECT COUNT(*) FROM gold.vw_inventario_pista WHERE fecha=@fecha_inventario)
WHERE run_id=@id;
IF EXISTS(SELECT 1 FROM etl.carga WHERE run_id=@id AND
          (vuelos_bronze<>vuelos_silver+rechazados OR vuelos_silver<>vuelos_gold
           OR vuelos_bronze<>@esperados OR vuelos_gold<5000 OR clima_gold=0
           OR pistas_bronze<>@pistas_esperadas OR pistas_bronze<>pistas_silver+pistas_rechazadas
           OR pistas_silver<>pistas_gold OR pistas_gold=0))
    THROW 50003,'No concilian las capas o no hay volumen suficiente',1;
SELECT * FROM etl.carga WHERE run_id=@id;
