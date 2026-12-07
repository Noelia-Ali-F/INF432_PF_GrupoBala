# Verificación directa de SQL Server

Fecha: 2026-12-06. Actividad exclusivamente de diagnóstico y `SELECT`; no se ejecutaron ETL, DDL, cargas ni cambios de configuración.

## Motor y conexión

| Comprobación | Resultado |
|---|---|
| Instancia detectada | `MSSQLSERVER` / `MSSQL17.MSSQLSERVER` |
| Servicio | `MSSQLSERVER` Running, Automatic |
| SQL Server | 17.0.1000.7, Standard Developer Edition (64-bit) |
| Equipo/usuario | Omitidos de la documentación pública; la evidencia cruda fue sanitizada |
| Transporte | Shared memory; protocolo TSQL |
| Autenticación | `IsIntegratedSecurityOnly=1`; Windows integrada confirmada |
| Permisos actuales | `sysadmin=1`, `db_owner=1`, `db_datareader=1` |
| Bases disponibles | `DW_INF432_Bala` y `DW_INF432_Bala_PruebaETL` |
| SQL Browser | Stopped/Disabled; no era necesario para memoria compartida |
| TCP/IP / Named Pipes | Registro: ambos `Enabled=0`; no se modificaron |

La primera ejecución en el entorno restringido de Codex falló con memoria compartida `[5]` y timeout porque no podía abrir Service Control Manager. La ejecución elevada, estrictamente de lectura, conectó correctamente con `sqlcmd -S lpc:. -E -C`.

## Resultados directos

La salida completa está en `evidencia_sql_server_select.txt` y C8 en `evidencia_sql_server_c8.txt`.

- Tablas: Bronce (`aeropuerto` 2.059, `clima` 576, `pista` 6, `vuelo` 651.051), Plata (`aeropuerto` 2.059, `clima` 17.290, `pista` 6, `vuelo` 651.051) y Oro.
- Oro: 5 hechos, 13 dimensiones, `fact_vuelo` 651.051, `fact_retraso_causa` 115.680, `fact_interrupcion` 10.858, `fact_clima_diario` 1.096, `fact_inventario_pista` 6.
- Control ETL: cuatro registros históricos (`run_id` 1, 2, 4 y 5); los dos finales tienen 651.051 → 651.051 → 651.051 y 6 → 6 → 6 pistas, con cero rechazos.
- Resultados persistidos: 78 pronósticos totales entre Prophet, ARIMA y Referencia; 52.919 predicciones de Árbol; 190 segmentos K-means; 40 métricas; 5 ejecuciones en `gold.modelo_run`.
- `run_id` observados: Prophet `01f2fc53-4931-4d2a-9989-06e4ccac5565`, ARIMA `641d9932-bdef-4ceb-9806-8fd2c87e4840`, Referencia `9b52b085-32dd-40c4-a2ec-b08a4cea982f`, Árbol `e2c41bdf-86f5-40d7-91aa-a708800ea890`, K-means `6c543741-c1a4-4665-b0a4-5accae64c68b`.
- `pbi_reader` tiene como miembro a `GrupoBalaPBI`.
- C8, filtrando instalaciones con segundo extremo: total 5.773.650, abierta 5.039.700, cuatro instalaciones. Área de todas las instalaciones: 5.779.099 según la evidencia y consulta de control documentada.

La evidencia directa confirma las cifras centrales y resuelve el pendiente de conexión. La salida pública omite cuenta y equipo; la consulta original fue ejecutada con autenticación integrada.

## Seguimiento estructural R2/R3 (07/12/2026)

Después de crear un respaldo `COPY_ONLY` con `CHECKSUM` y verificarlo con
`RESTORE VERIFYONLY`, se instaló sobre `DW_INF432_Bala` únicamente la estructura
de control definida en `sql/00_base_y_esquemas/01_base.sql`: las tres columnas
adicionales de `etl.carga`, `etl.rechazo_fuente`, su índice y
`etl.usp_registrar_rechazos_fuente`. No se ejecutó ETL, no se insertaron
rechazos históricos y no se alteraron las filas de Oro. El control posterior
conservó 651.051 vuelos, cuatro cargas y dejó `etl.rechazo_fuente` con 0 filas.
La evidencia del respaldo está en
`docs/evidencias/reconstruccion/r2r3-backup-operativa-20261207.md`.
