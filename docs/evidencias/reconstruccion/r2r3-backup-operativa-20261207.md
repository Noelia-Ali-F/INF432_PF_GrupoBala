# Respaldo recuperable de `DW_INF432_Bala`

Fecha de ejecución: 2026-12-07 (hora local de la laptop).

Antes de aplicar la estructura R2/R3 se ejecutó un respaldo **COPY_ONLY, INIT y CHECKSUM** mediante autenticación integrada, fuera del repositorio:

```text
C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\Backup\DW_INF432_Bala_pre_R2R3_20261207.bak
```

Resultado real del comando de respaldo:

```text
BACKUP DATABASE successfully processed 51241 pages
```

Verificación posterior:

```text
The backup set on file 1 is valid.
```

La comprobación se realizó con `RESTORE VERIFYONLY ... WITH CHECKSUM`; no se restauró ni se modificó ninguna base durante esta verificación. El archivo permanece administrado por el servicio de SQL Server y está fuera del repositorio.

## Cambios estructurales posteriores

Con el respaldo verificado se ejecutó `sql/00_base_y_esquemas/01_base.sql` sobre `DW_INF432_Bala`. La ejecución fue no destructiva: creó/aseguró las columnas de control de `etl.carga`, la tabla `etl.rechazo_fuente`, su índice y `etl.usp_registrar_rechazos_fuente`.

Control posterior:

- `gold.fact_vuelo`: 651.051 filas (sin cambio).
- `gold.fact_inventario_pista`: 6 filas.
- `gold.fact_clima_diario`: 1.096 filas.
- `etl.carga`: 4 cargas históricas (sin reejecutar ETL).
- `etl.rechazo_fuente`: 0 filas en la operativa; no se fabricaron rechazos históricos.
- La recarga operativa queda pendiente de una autorización explícita si se requiere persistir los 242 rechazos de la reconstrucción corregida con un `run_id` nuevo.
