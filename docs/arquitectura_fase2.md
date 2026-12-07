# Arquitectura definitiva de Fase 2

```mermaid
flowchart LR
  BTS["BTS On-Time · réplica SQL de ClickHouse · CSV SLC"]
  OA["OurAirports · aeropuertos y pistas · CSV"]
  NOAA["NOAA · USW00024127 · ancho fijo"]
  RAW["Extractos de alcance y manifiesto"]
  BR["Bronce · vuelo, aeropuerto, clima, pista"]
  SI["Plata · vuelo, aeropuerto, clima, pista"]
  GO["Oro · cinco hechos y trece dimensiones"]
  CT["Control ETL · carga y rechazos"]
  PY["Python · Prophet, ARIMA, árbol y k-means"]
  MO["Oro · ejecuciones, métricas y salidas físicas"]
  BI["Power BI Desktop · Importación desde Oro"]
  BTS --> RAW
  OA --> RAW
  NOAA --> RAW
  RAW -->|Lotes temporales ODBC y procedimientos| BR
  BR -->|Conversión, reglas y desduplicación| SI
  SI -->|Calendario, SCD y carga dimensional| GO
  BR -.-> CT
  SI -.-> CT
  GO -.-> CT
  GO -->|Vistas| PY
  PY -->|Guardar con run_id| MO
  GO -->|Vistas operativas| BI
  MO -->|Vistas de resultados| BI
```

La carga se ejecuta en una transacción de la base local `DW_INF432_Bala`. Windows autentica por memoria compartida. El recambio de hechos operativos conserva dimensiones y resultados de minería. El consumo Power BI está implementado en `powerbi/INF432_PF_GrupoBala_Informes.pbix` (Import), con 17 tablas, 19 relaciones, 53 medidas y cinco páginas; su SHA-256 está registrado en `docs/cifras_verificadas.md` y la validación DAX–SQL se conserva en `powerbi/EVIDENCIAS_POWERBI_FINAL.md`.

El diagrama físico de los hechos y dimensiones está en `docs/diccionario_datos.md`. Véase el catálogo real en `docs/evidencias/catalogo-columnas-oro.csv`, `integridad-catalogo-oro.csv`, `indices-oro.csv` y `tamano-tablas-sql.csv`.
