IF OBJECT_ID('bronze.vuelo') IS NULL
CREATE TABLE bronze.vuelo (
    fila bigint IDENTITY PRIMARY KEY,
    [FlightDate] nvarchar(200),
    [Reporting_Airline] nvarchar(200),
    [DOT_ID_Reporting_Airline] nvarchar(200),
    [IATA_CODE_Reporting_Airline] nvarchar(200),
    [Flight_Number_Reporting_Airline] nvarchar(200),
    [OriginAirportID] nvarchar(200),
    [Origin] nvarchar(200),
    [OriginCityName] nvarchar(200),
    [OriginState] nvarchar(200),
    [DestAirportID] nvarchar(200),
    [Dest] nvarchar(200),
    [DestCityName] nvarchar(200),
    [DestState] nvarchar(200),
    [CRSDepTime] nvarchar(200),
    [CRSArrTime] nvarchar(200),
    [ArrTime] nvarchar(200),
    [ArrDelay] nvarchar(200),
    [Cancelled] nvarchar(200),
    [CancellationCode] nvarchar(200),
    [Diverted] nvarchar(200),
    [Distance] nvarchar(200),
    [CarrierDelay] nvarchar(200),
    [WeatherDelay] nvarchar(200),
    [NASDelay] nvarchar(200),
    [SecurityDelay] nvarchar(200),
    [LateAircraftDelay] nvarchar(200)
);
GO
CREATE OR ALTER PROCEDURE bronze.usp_vuelo
AS
BEGIN
    SET NOCOUNT ON;
    INSERT bronze.vuelo ([FlightDate], [Reporting_Airline], [DOT_ID_Reporting_Airline], [IATA_CODE_Reporting_Airline], [Flight_Number_Reporting_Airline], [OriginAirportID], [Origin], [OriginCityName], [OriginState], [DestAirportID], [Dest], [DestCityName], [DestState], [CRSDepTime], [CRSArrTime], [ArrTime], [ArrDelay], [Cancelled], [CancellationCode], [Diverted], [Distance], [CarrierDelay], [WeatherDelay], [NASDelay], [SecurityDelay], [LateAircraftDelay])
    SELECT [FlightDate], [Reporting_Airline], [DOT_ID_Reporting_Airline], [IATA_CODE_Reporting_Airline], [Flight_Number_Reporting_Airline], [OriginAirportID], [Origin], [OriginCityName], [OriginState], [DestAirportID], [Dest], [DestCityName], [DestState], [CRSDepTime], [CRSArrTime], [ArrTime], [ArrDelay], [Cancelled], [CancellationCode], [Diverted], [Distance], [CarrierDelay], [WeatherDelay], [NASDelay], [SecurityDelay], [LateAircraftDelay] FROM #lote_vuelo ORDER BY ordinal;
END;
GO
IF OBJECT_ID('bronze.aeropuerto') IS NULL
CREATE TABLE bronze.aeropuerto (
    fila bigint IDENTITY PRIMARY KEY,
    [id] nvarchar(200),
    [ident] nvarchar(200),
    [type] nvarchar(200),
    [name] nvarchar(200),
    [latitude_deg] nvarchar(200),
    [longitude_deg] nvarchar(200),
    [elevation_ft] nvarchar(200),
    [iso_country] nvarchar(200),
    [iso_region] nvarchar(200),
    [municipality] nvarchar(200),
    [iata_code] nvarchar(200)
);
GO
CREATE OR ALTER PROCEDURE bronze.usp_aeropuerto
AS
BEGIN
    SET NOCOUNT ON;
    INSERT bronze.aeropuerto ([id], [ident], [type], [name], [latitude_deg], [longitude_deg], [elevation_ft], [iso_country], [iso_region], [municipality], [iata_code])
    SELECT [id], [ident], [type], [name], [latitude_deg], [longitude_deg], [elevation_ft], [iso_country], [iso_region], [municipality], [iata_code] FROM #lote_aeropuerto ORDER BY ordinal;
END;
GO
IF OBJECT_ID('bronze.clima') IS NULL
CREATE TABLE bronze.clima (
    fila bigint IDENTITY PRIMARY KEY,
    [linea] nvarchar(300)
);
GO
CREATE OR ALTER PROCEDURE bronze.usp_clima
AS
BEGIN
    SET NOCOUNT ON;
    INSERT bronze.clima ([linea])
    SELECT [linea] FROM #lote_clima ORDER BY ordinal;
END;
GO
