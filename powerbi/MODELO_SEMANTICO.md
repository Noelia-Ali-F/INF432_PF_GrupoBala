# Modelo semántico del Grupo Bala

Modo Importación. Cada partición contiene un SELECT contra Gold de DW_INF432_Bala. Origen y Destino son dos dimensiones de rol. Las ejecuciones operativas proceden de las vistas por modelo. El inventario conserva su propia fecha de captura. Los segmentos y la evaluación retrospectiva conservan el contexto de la ejecución. Los cuatro conteos de la matriz del árbol conservan las 52.919 predicciones agregadas por clase observada y predicha.

## Particiones

### Vuelos

```sql
SELECT fecha_key, aerolinea_key, origen_key, destino_key, ruta_key,vuelo_key,evaluable,atrasado,CONVERT(int,cancelado) cancelado,CONVERT(int,desviado) desviado,retraso FROM gold.vw_fact_vuelo
```

### Calendario

```sql
SELECT fecha_key,fecha,CONVERT(char(7),mes,126) mes FROM gold.dim_fecha WHERE fecha_key IN (SELECT fecha_key FROM gold.vw_fact_vuelo UNION SELECT fecha_key FROM gold.vw_clima_operacion)
```

### Aerolinea

```sql
SELECT aerolinea_key,codigo FROM gold.dim_aerolinea
```

### Origen

```sql
SELECT aeropuerto_key,iata FROM gold.dim_aeropuerto
```

### Destino

```sql
SELECT aeropuerto_key,iata FROM gold.dim_aeropuerto
```

### Ruta

```sql
SELECT ruta_key,CONCAT(origen,' -> ',destino) ruta FROM gold.dim_ruta
```

### Demoras

```sql
SELECT v.fecha_key,v.aerolinea_key,v.origen_key,v.destino_key,v.ruta_key,h.vuelo_key,h.causa_key,h.minutos FROM gold.fact_retraso_causa h JOIN gold.fact_vuelo v ON v.vuelo_key=h.vuelo_key
```

### Causa

```sql
SELECT causa_key,nombre FROM gold.dim_causa_retraso
```

### Interrupciones

```sql
SELECT v.fecha_key,v.aerolinea_key,v.origen_key,v.destino_key,v.ruta_key,h.vuelo_key,h.motivo_key FROM gold.fact_interrupcion h JOIN gold.fact_vuelo v ON v.vuelo_key=h.vuelo_key
```

### Motivo

```sql
SELECT motivo_key,nombre FROM gold.dim_motivo_cancelacion
```

### Clima

```sql
SELECT fecha_key,nieve_mm,precipitacion_mm,profundidad_nieve_mm,temperatura_max_c,temperatura_min_c,CASE WHEN nieve_mm IS NULL THEN 'Sin medición' WHEN nieve_mm>0 THEN 'Con nieve' ELSE 'Sin nieve' END grupo,vuelos,cancelados FROM gold.vw_clima_operacion
```

### Pistas

```sql
SELECT pista_key,fecha,CONCAT(extremo_bajo,COALESCE('/'+extremo_alto,'')) instalacion,superficie, IIF(cerrada=1,'Cerrada','Abierta') estado,IIF(iluminada=1,'Sí','No') iluminacion,largo_pies,ancho_pies,area_rectangular_pies2,IIF(extremo_alto IS NULL,0,1) c8 FROM gold.vw_inventario_pista
```

### Arbol

```sql
SELECT IIF(observado=1,'Atrasado','Puntual') observado,IIF(predicho=1,'Atrasado','Puntual') predicho,COUNT_BIG(*) cantidad FROM gold.vw_riesgo_vuelo GROUP BY observado,predicho
```

### Segmentos

```sql
SELECT CONCAT(r.origen,' -> ',r.destino) ruta,r.origen,r.destino,CONCAT('Grupo ',s.cluster) grupo,s.vuelos,s.distancia,s.tasa_atraso,s.tasa_cancelacion,s.retraso_promedio FROM gold.vw_segmento_ruta s JOIN gold.dim_ruta r ON s.ruta_key=r.ruta_key
```

### Evaluacion

```sql
SELECT modelo,nombre,valor,run_id FROM gold.vw_metricas_modelo
```

### Pronosticos

```sql
SELECT modelo,etapa,fecha,observado,estimado,inferior,superior FROM gold.vw_pronostico
```

### Semanas

```sql
SELECT d.fecha,s.y,CASE WHEN s.y IS NULL THEN 'Futuro' WHEN EXISTS(SELECT 1 FROM gold.vw_pronostico p WHERE p.fecha=d.fecha AND etapa='prueba') THEN 'Prueba' ELSE 'Entrenamiento' END etapa FROM (SELECT ds fecha FROM gold.vw_serie_semanal UNION SELECT fecha FROM gold.vw_pronostico) d LEFT JOIN gold.vw_serie_semanal s ON s.ds=d.fecha
```

## Decisiones de conciliación

Las consultas M efectivas de `Ruta` y `Segmentos` usan el separador ASCII `->` (no `→`) para evitar sustituciones por `?` en el renderizador. La consulta C8 de Gold usa `extremo_alto IS NOT NULL`, por lo que el área total C8 es 5.773.650 ft²; la medida Área abierta C8 es el subconjunto adicional con estado Abierta y vale 5.039.700 ft². K-means recibe las 190 rutas de Gold con al menos 100 llegadas evaluables y conserva su run operativo en Oro.

## Relaciones activas

| Dimensión (1) | Tabla filtrada (*) |
|---|---|
| Calendario.fecha_key | Vuelos.fecha_key |
| Aerolinea.aerolinea_key | Vuelos.aerolinea_key |
| Origen.aeropuerto_key | Vuelos.origen_key |
| Destino.aeropuerto_key | Vuelos.destino_key |
| Ruta.ruta_key | Vuelos.ruta_key |
| Calendario.fecha_key | Demoras.fecha_key |
| Aerolinea.aerolinea_key | Demoras.aerolinea_key |
| Origen.aeropuerto_key | Demoras.origen_key |
| Destino.aeropuerto_key | Demoras.destino_key |
| Ruta.ruta_key | Demoras.ruta_key |
| Calendario.fecha_key | Interrupciones.fecha_key |
| Aerolinea.aerolinea_key | Interrupciones.aerolinea_key |
| Origen.aeropuerto_key | Interrupciones.origen_key |
| Destino.aeropuerto_key | Interrupciones.destino_key |
| Ruta.ruta_key | Interrupciones.ruta_key |
| Causa.causa_key | Demoras.causa_key |
| Motivo.motivo_key | Interrupciones.motivo_key |
| Calendario.fecha_key | Clima.fecha_key |
| Semanas.fecha | Pronosticos.fecha |

## Estado de cierre de Etapa 3

El PBIX principal es `powerbi/INF432_PF_GrupoBala_Informes.pbix` (Import, 10.754.154 bytes, SHA-256 `5F3042929EC4141C5D13DAF854A8AC0DA0F074384258B8DC8FE289DA8951A1C4`). El PDF asociado tiene cinco páginas, 544.005 bytes y SHA-256 `3B9599EEE6E22BDB5E07DB0C80F9CE17A4E0910B5D7D83992B9AEBC473C7206E`; fue exportado tras reabrir el PBIX corregido. La definición PBIP/PBIR valida con cero errores; la comprobación local final registró nueve advertencias exclusivamente por esquemas remotos no descargables. La serie mensual consultada por el modelo cubre 36 meses (`2019-04`–`2022-03`).

## Correspondencia dimensional y R7

| Dimensión física de Oro | Representación en Power BI | Tratamiento |
|---|---|---|
| `dim_fecha` | `Calendario` | Directa; filtra Vuelos, Demoras, Interrupciones y Clima. |
| `dim_hora` | No utilizada | La granularidad oficial del informe es fecha/mes; no se inventó una dimensión horaria. |
| `dim_aerolinea` | `Aerolinea` | Directa. |
| `dim_aeropuerto` | `Origen` y `Destino` | Dos roles de la misma dimensión física. |
| `dim_ruta` | `Ruta` | Directa; la etiqueta usa `->` ASCII. |
| `dim_estado_vuelo` | Columnas de `Vuelos` | Atributos de estado (`evaluable`, `atrasado`, `cancelado`, `desviado`) incorporados en la vista Gold. |
| `dim_banda_distancia` | No utilizada | La distancia se consume como atributo de `Segmentos`; no se agregó una relación artificial. |
| `dim_causa_retraso` | `Causa` | Directa; se relaciona con `Demoras`. |
| `dim_motivo_cancelacion` | `Motivo` | Directa; se relaciona con `Interrupciones`. |
| `dim_estacion_meteo` | `Clima` | Atributos y clasificación de la vista Gold (`grupo`, nieve, precipitación). |
| `dim_pista` | `Pistas` | Directa; conserva fecha de captura e indicador C8. |
| `dim_superficie_pista` | `Pistas.superficie` | Atributo incorporado en la vista de inventario. |
| `dim_estado_pista` | `Pistas.estado` | Atributo incorporado en la vista de inventario. |

Las restantes tablas (`Vuelos`, `Demoras`, `Interrupciones`, `Arbol`, `Segmentos`, `Evaluacion`, `Pronosticos` y `Semanas`) son hechos o resultados derivados con grano documentado en sus consultas, no dimensiones adicionales. El modelo conserva 17 tablas, 19 relaciones activas, cardinalidades muchos-a-uno y filtrado unidireccional. Esta constelación satisface R7 sin duplicar hechos ni crear relaciones artificiales; las vistas Gold evitan cruzar poblaciones incompatibles.

## Pruebas funcionales registradas

La revisión final en Power BI Desktop comprobó navegación entre las cinco páginas, segmentadores de mes/aerolínea/origen/destino o grupo, interacción visual y actualización de los KPI al cambiar de página. La tabla de perfil de rutas muestra simultáneamente Grupo 0 (133 rutas; 9,74 %), Grupo 1 (57 rutas; 17,40 %) y Total (190 rutas). El 12,04 % es promedio simple por ruta; el 12,65 % es tasa global sobre llegadas evaluables. No se alteraron medidas ni datos.
