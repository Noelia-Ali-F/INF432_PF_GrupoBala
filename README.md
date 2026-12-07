# INF432 · GrupoBala

Sistema de soporte a la toma de decisiones para la operación y puntualidad de un aeropuerto hub. El caso académico usa vuelos vinculados con Salt Lake City (SLC) para apoyar decisiones de dotación semanal, contingencias de llegada, revisión de rutas y operación invernal.

Universidad Autónoma Gabriel René Moreno · Facultad de Ingeniería en Ciencias de la Computación y Telecomunicaciones (FICCT) · INF432, Sistemas para el Soporte a la Toma de Decisiones · Ing. Oscar Abuawad · Gestión II/2026.

| Integrante | Registro | GitHub | Aporte acordado | Trabajo integrado |
|---|---:|---|---:|---|
| Wilma Noelia Ali Fernandez | 215048415 | `Noelia-Ali-F` | 40 % | SQL Server, DW, Bronce/Plata/Oro, ETL, procedimientos, consultas y pruebas · PR #2 |
| Alexander Acarapi Villarroel | 221063706 | `alexanderaav03` | 30 % | Prophet, ARIMA, árbol de decisión, K-means, notebooks, métricas y evidencias · PR #3 |
| Walter Rodriguez Aguilera | 213114976 | `WalterRoAg` | 30 % | Power BI, DAX y documentación · PR #4 |

El reparto corresponde al acuerdo de los tres integrantes. Los aportes se pueden revisar en el [historial del repositorio](https://github.com/Noelia-Ali-F/INF432_PF_GrupoBala/pulls?q=is%3Apr+is%3Amerged). El enunciado identifica la versión evaluable mediante la etiqueta `entrega-final`.

## Arquitectura y fuentes

El ETL de Python prepara los extractos y SQL Server carga Bronce → Plata → Oro mediante procedimientos almacenados. Bronce guarda el extracto entregado por el extractor. Plata aplica tipado, reglas de calidad y correspondencias. Oro expone cinco hechos y trece dimensiones. Los notebooks leen vistas de Oro y escriben allí las métricas y resultados. Power BI importa de Oro. El [diagrama ETL](docs/evidencias/arquitectura-etl.png), el [modelo dimensional](docs/evidencias/modelo-dimensional.png) y el [mapeo de columnas](docs/mapeo_columnas.md) describen el flujo.

| Fuente | Uso y condiciones |
|---|---|
| [BTS Reporting Carrier On-Time Performance](https://www.transtats.bts.gov/Fields.asp?gnoyr_VQ=FGJ) | Origen federal de los vuelos. El catálogo federal y la política del DOT documentan el respaldo general para obras gubernamentales. La licencia individual de las descargas TranStats sigue sin confirmarse. |
| [Réplica OnTime de ClickHouse](https://clickhouse.com/docs/getting-started/sample-datasets/ontime) | Extracción HTTP de vuelos SLC, abril de 2019 a marzo de 2022. Las condiciones del servicio de réplica se distinguen de las del dato de origen. |
| [OurAirports](https://ourairports.com/data/) | Catálogos CSV de aeropuertos y pistas en dominio público, según el proveedor. El inventario SLC corresponde a la instantánea del 06/12/2026. |
| [NOAA GHCN-Daily](https://doi.org/10.7289/V5D21VHZ) | Registros diarios de la estación USW00024127. La [ficha federal](https://catalog.data.gov/dataset/global-historical-climatology-network-daily-ghcn-daily-version-3) consigna CC0. |

Las URL de descarga, filtros, volúmenes y huellas están en la [evidencia de fuentes](docs/evidencias/fuentes.md) y el [manifiesto](docs/evidencias/fuentes-historia.json). El extractor crea `data/raw/` y `data/processed/` localmente.

## Requisitos y estructura

Windows con PowerShell 7, Git, `curl.exe`, SQL Server 17 (17.0.1000.7 en la verificación), `sqlcmd`, Microsoft ODBC Driver 18, Python 3.14.8 y Power BI Desktop 2.160.1233.0. Las dependencias de Python, incluidas pyodbc, Jupyter, Prophet, pmdarima y scikit-learn, están fijadas en [requirements.txt](mineria/requirements.txt). La instalación y las pruebas de reconstrucción requieren permisos para crear y escribir la base en un equipo de pruebas aislado.

| Ruta | Contenido |
|---|---|
| `sql/` | Instalación, esquemas y control, capas, procedimientos, consultas y pruebas |
| `etl/` | Extracción y orquestación de la carga |
| `mineria/` | Cuatro notebooks, módulo común y dependencias |
| `powerbi/` | Proyecto PBIP, definición del informe PBIR, modelo TMDL, PDF, medidas y evidencias |
| `docs/` | Arquitectura, diccionario, mapeo, bitácora, informe, diapositivas y evidencias |

## Reconstrucción desde una base vacía

Usar una VM o laptop de pruebas con SQL Server local. Ejecutar desde la raíz de una copia separada. La reconstrucción crea `DW_INF432_Bala` en esa máquina. Las pruebas SCD usan una transacción con cambios temporales y rollback. La instalación, cargas y notebooks escriben en el destino aislado.

```powershell
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$equipoPrueba = Read-Host 'Nombre de la VM o laptop de pruebas, confirmado con hostname'
if ($env:COMPUTERNAME -ne $equipoPrueba) { throw 'Esta terminal no corresponde al equipo aislado' }
if (!(Test-Path .env)) { Copy-Item .env.example .env }
# .env es una plantilla local. Los scripts leen la variable del proceso.
$env:INF432_SQL_SERVER = 'lpc:.'
$env:INF432_SQL_DATABASE = 'DW_INF432_Bala'
sqlcmd -S lpc:. -E -C -d master -b -W -Q "SET NOCOUNT ON; SELECT SERVERPROPERTY('MachineName') AS equipo_sql, CONNECTIONPROPERTY('net_transport') AS transporte; IF COALESCE(CONNECTIONPROPERTY('net_transport'),'') <> 'Shared memory' THROW 51000,'Transporte no local',1; IF DB_ID(N'DW_INF432_Bala') IS NOT NULL THROW 51001,'La base ya existe; usar otra instancia aislada',1;"
```

Comprobar que `equipo_sql` corresponde al equipo de pruebas antes de continuar. Para reproducir la misma instantánea, cotejar una copia autorizada de los extractos procesados originales con el manifiesto, depositarla en `data/processed/` y omitir el comando `etl/fuentes.py --replica`. Si se regeneran los insumos con ese comando, conservar el manifiesto original aparte. La réplica y los catálogos vivos pueden arrojar hashes distintos.

```powershell
python -m venv .venv-reconstruccion
$python = '.\.venv-reconstruccion\Scripts\python.exe'
& $python -m pip install -r mineria/requirements.txt
& $python -m ipykernel install --prefix .venv-reconstruccion --name python3
& $python -X utf8 etl/fuentes.py --replica
sqlcmd -S lpc:. -E -C -b -I -f 65001 -v INF432_DB=DW_INF432_Bala -i sql/instalar.sql
& $python -u -X utf8 etl/cargar.py --cargas 2
sqlcmd -S lpc:. -E -C -d $env:INF432_SQL_DATABASE -b -I -W -i sql/04_consultas/02_pruebas.sql
sqlcmd -S lpc:. -E -C -d $env:INF432_SQL_DATABASE -b -I -W -i sql/04_consultas/01_analiticas.sql
```

[Instalar](sql/instalar.sql) ejecuta estos archivos en orden. El [cargador](etl/cargar.py) prepara las tablas temporales de origen y llama a [ejecutar_todo.sql](sql/ejecutar_todo.sql) en la misma conexión.

1. `sql/00_base_y_esquemas/01_base.sql`
2. `sql/01_bronze/01_carga.sql`
3. `sql/01_bronze/02_pistas.sql`
4. `sql/02_silver/01_carga.sql`
5. `sql/02_silver/02_pistas.sql`
6. `sql/03_gold/01_modelo.sql`
7. `sql/03_gold/02_vistas_modelos.sql`
8. `sql/03_gold/03_pistas.sql`

Ejecutar los notebooks en la copia aislada. `--inplace` guarda allí las nuevas salidas.

```powershell
$env:MPLBACKEND = 'Agg'
$env:OMP_NUM_THREADS = '2'
$env:OPENBLAS_NUM_THREADS = '2'
$notebooks = @(
    'mineria/01_prophet.ipynb'
    'mineria/02_arima_y_comparacion.ipynb'
    'mineria/03_arbol_decision.ipynb'
    'mineria/04_kmeans.ipynb'
)
foreach ($notebook in $notebooks) {
    & $python -m nbconvert --execute --to notebook --inplace --ExecutePreprocessor.kernel_name=python3 --ExecutePreprocessor.timeout=900 $notebook
}
sqlcmd -S lpc:. -E -C -d $env:INF432_SQL_DATABASE -b -I -W -i sql/04_consultas/03_modelos.sql
```

## Power BI

Abrir [el proyecto PBIP](powerbi/INF432_PF_GrupoBala.pbip) en Desktop. Mantener juntas las carpetas `.Report` y `.SemanticModel`. En **Archivo → Opciones y configuración → Configuración de origen de datos**, seleccionar la conexión SQL local `lpc:.` / `DW_INF432_Bala` y configurar credenciales autorizadas de lectura. El rol SQL `pbi_reader` concede lectura en Oro. Actualizar desde **Inicio → Actualizar** y usar la vista de consultas DAX para los [controles](docs/evidencias/powerbi/controles.dax).

El [PBIX definitivo](powerbi/INF432_PF_GrupoBala_Informes.pbix), el [PDF de cinco páginas](powerbi/INF432_PF_GrupoBala_Informes.pdf), las [medidas DAX](powerbi/MEDIDAS_DAX.md), el [modelo semántico](powerbi/MODELO_SEMANTICO.md) y la [evidencia de Power BI](powerbi/EVIDENCIAS_POWERBI_FINAL.md) acompañan el proyecto. El PBIX Import publicado contiene los datos necesarios para conservar el funcionamiento verificado. La procedencia BTS y las salvedades de licencia específica se documentan en las evidencias; esta publicación no afirma una aprobación docente ni una licencia adicional.

## Resultados y documentación

Se verificaron 651.051 vuelos programados en 36 meses, 640.193 llegadas evaluables, 559.195 puntuales (A15 de 87,35 %), 9.683 cancelaciones (1,49 %) y 1.175 desvíos. Las dos cargas finales conciliaron 651.051 vuelos en cada capa. Oro conserva 78 pronósticos entre Prophet, ARIMA y la referencia estacional, 52.919 predicciones del árbol, 190 segmentos de K-means y 40 métricas. El área C8 es 5.773.650 ft² total y 5.039.700 ft² abierta. Ver [cifras verificadas](docs/cifras_verificadas.md) y [bitácora ETL](docs/INF432_PF_GrupoBala_Bitacora_ETL.pdf).

- [Informe editable](docs/INF432_PF_GrupoBala_Informe.docx) y [PDF](docs/INF432_PF_GrupoBala_Informe.pdf).
- [Diapositivas editables](docs/INF432_PF_GrupoBala_Diapositivas.pptx) y [PDF](docs/INF432_PF_GrupoBala_Diapositivas.pdf).
- [Bitácora ETL](docs/INF432_PF_GrupoBala_Bitacora_ETL.pdf), [diccionario de datos](docs/diccionario_datos.md) y [validación DAX–SQL](docs/evidencias/powerbi/validacion-dax-autenticada.json).
- [Anexo A · ficha del proyecto (DOCX)](docs/INF432_PF_GrupoBala_Anexo_A.docx) y [PDF](docs/INF432_PF_GrupoBala_Anexo_A.pdf).
- [Matriz de cumplimiento](docs/CUMPLIMIENTO_ENUNCIADO_FINAL.md), [verificación C-07](docs/auditoria_final/VERIFICACION_CRITERIO_C07.md), [verificación aislada R2/R3](docs/auditoria_final/VERIFICACION_R2_R3_20261207.md) y [procedimiento de cierre](docs/CIERRE_ENTREGA_FINAL.md).

El histórico termina en marzo de 2022. El escenario SLC, su período y columnas constituyen el dataset elegido por el grupo; Bronce conserva ese extracto y Plata normaliza los `FixedString`. No existe una aceptación docente específica publicada para C-07. La prueba aislada registró diferencias en seis métricas de sensibilidad de K-means respecto de la corrida histórica conservada. El PDF de Power BI mantiene desplazamiento horizontal en gráficos históricos, inventario parcialmente visible y un título de Prophet recortado.

## Uso de IA

El equipo utilizó Claude como herramienta de apoyo para el análisis, la planificación y el diseño del proyecto, y Codex como asistente para la implementación, documentación y validación técnica. ChatGPT se utilizó como apoyo en la revisión documental.


Los resultados presentados se sustentan en datos reales, consultas SQL, métricas de los algoritmos y evidencias de validación del proyecto. El informe técnico detalla el alcance del uso de estas herramientas.
