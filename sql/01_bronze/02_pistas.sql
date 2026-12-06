IF COL_LENGTH('etl.carga','pistas_bronze') IS NULL
ALTER TABLE etl.carga ADD fecha_inventario date NULL, pistas_bronze int NULL,
    pistas_silver int NULL, pistas_rechazadas int NULL, pistas_gold int NULL;
IF OBJECT_ID('etl.rechazo_pista') IS NULL
CREATE TABLE etl.rechazo_pista (
    run_id bigint NOT NULL REFERENCES etl.carga, fila bigint NOT NULL, regla varchar(64) NOT NULL,
    PRIMARY KEY(run_id,fila)
);
IF OBJECT_ID('bronze.pista') IS NULL
CREATE TABLE bronze.pista (
    fila bigint IDENTITY PRIMARY KEY,
    id nvarchar(200), airport_ref nvarchar(200), airport_ident nvarchar(200),
    length_ft nvarchar(200), width_ft nvarchar(200), surface nvarchar(200),
    lighted nvarchar(200), closed nvarchar(200), le_ident nvarchar(200), he_ident nvarchar(200)
);
GO
CREATE OR ALTER PROCEDURE bronze.usp_pista
AS
BEGIN
    SET NOCOUNT ON;
    INSERT bronze.pista(id,airport_ref,airport_ident,length_ft,width_ft,surface,lighted,closed,le_ident,he_ident)
    SELECT id,airport_ref,airport_ident,length_ft,width_ft,surface,lighted,closed,le_ident,he_ident
    FROM #lote_pista ORDER BY ordinal;
END;
GO
