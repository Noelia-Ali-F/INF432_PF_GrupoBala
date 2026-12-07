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
SELECT ruta_key,CONCAT(origen,' → ',destino) ruta FROM gold.dim_ruta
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
SELECT CONCAT(r.origen,' → ',r.destino) ruta,r.origen,r.destino,CONCAT('Grupo ',s.cluster) grupo,s.vuelos,s.distancia,s.tasa_atraso,s.tasa_cancelacion,s.retraso_promedio FROM gold.vw_segmento_ruta s JOIN gold.dim_ruta r ON s.ruta_key=r.ruta_key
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

La etiqueta de ruta usa ASCII `->` para evitar que el renderizador sustituya el separador Unicode por `?`. La consulta C8 de Gold usa `extremo_alto IS NOT NULL`, por lo que el área total C8 es 5.773.650 ft²; la medida Área abierta C8 es el subconjunto adicional con estado Abierta y vale 5.039.700 ft². K-means recibe las 190 rutas de Gold con al menos 100 llegadas evaluables y conserva su run operativo en Oro.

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
