# Verificación de licencia y procedencia BTS

Fecha de consulta: 2026-12-06. Se revisaron páginas oficiales de BTS/DOT, el catálogo federal Data.gov y la documentación de la réplica ClickHouse. No se descargaron nuevos datos.

## Procedencia

La fuente original usada por este proyecto es **Bureau of Transportation Statistics (BTS), Reporting Carrier On-Time Performance (1987-present)**, publicada por el U.S. Department of Transportation. No debe confundirse con **U.S. Marketing Air Carriers On-time Performance**, que es otro conjunto del catálogo Data.gov. La página TranStats describe los datos de Reporting Carrier como reportados por compañías aéreas estadounidenses certificadas y el catálogo federal describe el conjunto como “carrier monthly on time performance”.

Fuentes oficiales consultadas:

- BTS TranStats, Airline On-Time Statistics: <https://www.transtats.bts.gov/ONTIME/>
- BTS, Data Release Information: <https://www.transtats.bts.gov/releaseinfo.asp>
- BTS, Data Dictionary/Glossary: <https://www.transtats.bts.gov/printglossary.asp>
- Data.gov, U.S. Marketing Air Carriers On-time Performance: <https://catalog.data.gov/dataset/u-s-marketing-air-carriers-on-time-performance>
- Data.gov, Performance (BTS): <https://catalog.data.gov/dataset/performance-321c9>
- DOT Order 1351.34, Data Management Policy: <https://www.transportation.gov/sites/dot.gov/files/2023-04/Policy%20-%20Data%20Management%20-%201351.34.pdf>
- ClickHouse, sample dataset documentation: <https://clickhouse.com/docs/getting-started/sample-datasets/ontime>

## Lo que sí está verificado

Data.gov marca el conjunto de BTS como `accessLevel: public` y proporciona como licencia el enlace **USA government works**. La política DOT 1351.34 establece que los datos producidos por DOT están libres de protección de copyright dentro de Estados Unidos y que DOT evita restricciones de reutilización cuando corresponde. Esto respalda el uso académico y la redistribución de un extracto público, sujeto a las condiciones aplicables y a no incluir información confidencial.

BTS también documenta el significado del dato: una operación programada es un segmento sin escalas y una llegada con menos de 15 minutos de retraso se considera puntual. La réplica ClickHouse es un servicio/tabla derivada (`ontime`) consultada por HTTP; su documentación y términos del servicio no constituyen una licencia del conjunto BTS ni sustituyen la procedencia original.

## Lo que no se debe afirmar

No se encontró una licencia individual específica en la ficha directa de TranStats equivalente a una licencia Creative Commons. Por tanto, se conserva la limitación: el catálogo Data.gov y la política DOT aportan fundamento oficial de obra gubernamental y acceso público, pero el proyecto no declara una licencia individual más específica para cada archivo TranStats. La réplica ClickHouse añade condiciones de uso del servicio y debe citarse como réplica, no como propietario del dato.

## Conclusión

El uso académico del extracto público BTS está respaldado por procedencia oficial, acceso público y la política de obras gubernamentales de DOT. La redistribución de extractos debe limitarse a las columnas y alcance documentados, excluir PII y conservar URL, fecha, hash y cita. La confirmación final del docente sobre redistribución y criterio C-07 permanece abierta.

## Referencia APA 7

Bureau of Transportation Statistics. (s. f.). *Airline On-Time Statistics*. U.S. Department of Transportation. https://www.transtats.bts.gov/ONTIME/

U.S. Department of Transportation. (2023). *DOT Order 1351.34: Data Management Policy*. https://www.transportation.gov/sites/dot.gov/files/2023-04/Policy%20-%20Data%20Management%20-%201351.34.pdf

ClickHouse. (s. f.). *OnTime sample dataset*. https://clickhouse.com/docs/getting-started/sample-datasets/ontime
