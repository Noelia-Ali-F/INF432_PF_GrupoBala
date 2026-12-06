IF OBJECT_ID('silver.pista') IS NULL
CREATE TABLE silver.pista (
    id int PRIMARY KEY, aeropuerto_ref int NOT NULL, largo_pies int NOT NULL, ancho_pies int NOT NULL,
    superficie varchar(32), iluminada bit NOT NULL, cerrada bit NOT NULL,
    extremo_bajo varchar(8) NOT NULL, extremo_alto varchar(8)
);
GO
CREATE OR ALTER PROCEDURE silver.usp_pistas @run_id bigint
AS
BEGIN
    SET NOCOUNT ON;
    DELETE silver.pista;

    SELECT b.fila,TRY_CONVERT(int,b.id) id,TRY_CONVERT(int,airport_ref) aeropuerto_ref,
      TRY_CONVERT(int,length_ft) largo_pies,TRY_CONVERT(int,width_ft) ancho_pies,
      NULLIF(UPPER(TRIM(surface)),'') superficie,TRY_CONVERT(int,NULLIF(TRIM(lighted),'')) iluminada,
      TRY_CONVERT(int,NULLIF(TRIM(closed),'')) cerrada,NULLIF(UPPER(TRIM(le_ident)),'') extremo_bajo,
      NULLIF(UPPER(TRIM(he_ident)),'') extremo_alto,a.id referencia
    INTO #tipos FROM bronze.pista b
    LEFT JOIN silver.aeropuerto a ON a.id=TRY_CONVERT(int,b.airport_ref) AND a.iata='SLC'
    WHERE UPPER(TRIM(b.airport_ident))='KSLC';

    WITH validadas AS (
      SELECT *,ROW_NUMBER() OVER(PARTITION BY id ORDER BY fila) ordinal
      FROM #tipos WHERE id>0 AND referencia IS NOT NULL AND largo_pies>0 AND ancho_pies>0
        AND iluminada IN (0,1) AND cerrada IN (0,1) AND extremo_bajo IS NOT NULL
    )
    SELECT * INTO #validas FROM validadas;
    INSERT etl.rechazo_pista
    SELECT @run_id,b.fila,CASE WHEN v.fila IS NOT NULL THEN 'pista_duplicada' ELSE 'clave_o_geometria_invalida' END
    FROM bronze.pista b LEFT JOIN #validas v ON v.fila=b.fila WHERE ISNULL(v.ordinal,0)<>1;
    INSERT silver.pista
    SELECT id,aeropuerto_ref,largo_pies,ancho_pies,superficie,iluminada,cerrada,extremo_bajo,extremo_alto
    FROM #validas WHERE ordinal=1;
END;
GO
