# INF432_PF_GrupoBala

## Data warehouse de operaciones SLC

La rama incorpora el modelo dimensional y la carga local de BTS On-Time, OurAirports y NOAA. Incluye procedimientos de Bronce, Plata y Oro, consultas operativas y pruebas de calidad, SCD1/SCD2 y conciliación. El catálogo de Oro contiene los contratos de consumo para la siguiente integración.

### Ejecución en una instancia de prueba

Utilizar Windows, SQL Server 17, ODBC Driver 18, Python 3.14 y autenticación integrada. Estos comandos requieren una instancia local aislada donde DW_INF432_Bala no exista. Comprobar la instancia y el nombre de base antes de instalar. La prueba registrada usó DW_INF432_Bala_PruebaETL y se adaptó únicamente el nombre en la copia de trabajo.

```powershell
python -m pip install pyodbc==5.5.0
python -X utf8 etl/fuentes.py --replica
sqlcmd -S lpc:. -E -C -b -I -f 65001 -i sql/instalar.sql
python -X utf8 etl/cargar.py --cargas 2
sqlcmd -S lpc:. -E -C -d DW_INF432_Bala -b -I -W -i sql/04_consultas/02_pruebas.sql
sqlcmd -S lpc:. -E -C -d DW_INF432_Bala -b -I -W -i sql/04_consultas/01_analiticas.sql
```

Las referencias vivas pueden cambiar la fecha de inventario o el contenido. Para reproducir la instantánea exacta usar los extractos procesados originales por un canal autorizado y cotejar el manifiesto. Los archivos fuente se obtienen mediante el extractor y quedan fuera de Git.

### Evidencias y atribución

El [perfil de fuentes](docs/perfil_calidad.md), el [mapeo](docs/mapeo_columnas.md) y el [diccionario](docs/diccionario_datos.md) documentan transformaciones, granos y reglas. Las dos cargas aisladas y sus controles están en [evidencias de reconstrucción](docs/evidencias/reconstruccion/).

Wilma Noelia Ali Fernandez publica desde su cuenta los componentes asignados de SQL Server, DW, ETL, consultas y validación. Codex asistió en la implementación, las pruebas, el perfilado, la documentación y la preparación de esta rama. Los notebooks y el paquete de resultados de minería, Power BI y los entregables finales corresponden a sus responsables y se integrarán por separado.
