# Medidas del informe

Las 53 expresiones corresponden al PBIX definitivo, cotejadas con la extracción de su modelo semántico.

## Vuelos programados

Tabla Vuelos. Formato #,0.

```dax
COUNTROWS(Vuelos)
```

## Evaluables

Tabla Vuelos. Formato #,0.

```dax
SUM(Vuelos[evaluable])
```

## Puntuales

Tabla Vuelos. Formato #,0.

```dax
[Evaluables]-SUM(Vuelos[atrasado])
```

## A15

Tabla Vuelos. Formato 0.00%.

```dax
DIVIDE([Puntuales],[Evaluables])
```

## Cancelaciones

Tabla Vuelos. Formato #,0.

```dax
SUM(Vuelos[cancelado])
```

## Tasa de cancelación

Tabla Vuelos. Formato 0.00%.

```dax
DIVIDE([Cancelaciones],[Vuelos programados])
```

## Desvíos

Tabla Vuelos. Formato #,0.

```dax
SUM(Vuelos[desviado])
```

## Tasa de atraso

Tabla Vuelos. Formato 0.00%.

```dax
DIVIDE(SUM(Vuelos[atrasado]),[Evaluables])
```

## Retraso medio

Tabla Vuelos. Formato #,0.00.

```dax
AVERAGE(Vuelos[retraso])
```

## Minutos positivos

Tabla Vuelos. Formato #,0.

```dax
CALCULATE(SUM(Vuelos[retraso]),Vuelos[retraso]>0)
```

## Minutos atribuidos

Tabla Demoras. Formato #,0.

```dax
SUM(Demoras[minutos])
```

## Interrupciones registradas

Tabla Interrupciones. Formato #,0.

```dax
COUNTROWS(Interrupciones)
```

## Vuelos del grupo

Tabla Clima. Formato #,0.

```dax
SUM(Clima[vuelos])
```

## Cancelados del grupo

Tabla Clima. Formato #,0.

```dax
SUM(Clima[cancelados])
```

## Tasa del grupo

Tabla Clima. Formato 0.00%.

```dax
DIVIDE([Cancelados del grupo],[Vuelos del grupo])
```

## Tasa · Con nieve

Tabla Clima. Formato 0.00%.

```dax
CALCULATE([Tasa del grupo],Clima[grupo]="Con nieve")
```

## Vuelos · Con nieve

Tabla Clima. Formato #,0.

```dax
CALCULATE([Vuelos del grupo],Clima[grupo]="Con nieve")
```

## Tasa · Sin nieve

Tabla Clima. Formato 0.00%.

```dax
CALCULATE([Tasa del grupo],Clima[grupo]="Sin nieve")
```

## Vuelos · Sin nieve

Tabla Clima. Formato #,0.

```dax
CALCULATE([Vuelos del grupo],Clima[grupo]="Sin nieve")
```

## Tasa · Sin medición

Tabla Clima. Formato 0.00%.

```dax
CALCULATE([Tasa del grupo],Clima[grupo]="Sin medición")
```

## Vuelos · Sin medición

Tabla Clima. Formato #,0.

```dax
CALCULATE([Vuelos del grupo],Clima[grupo]="Sin medición")
```

## Nieve (mm)

Tabla Clima. Formato #,0.00.

```dax
SUM(Clima[nieve_mm])
```

## Precipitación (mm)

Tabla Clima. Formato #,0.00.

```dax
SUM(Clima[precipitacion_mm])
```

## Instalaciones

Tabla Pistas. Formato #,0.

```dax
COUNTROWS(Pistas)
```

## Área total (ft²)

Tabla Pistas. Formato #,0.

```dax
SUM(Pistas[area_rectangular_pies2])
```

## Área C8 (ft²)

Tabla Pistas. Formato #,0.

```dax
CALCULATE([Área total (ft²)],Pistas[c8]=1)
```

## Área abierta C8

Tabla Pistas. Formato #,0.

```dax
CALCULATE([Área C8 (ft²)],Pistas[estado]="Abierta")
```

## Predicciones

Tabla Arbol. Formato #,0.

```dax
SUM(Arbol[cantidad])
```

## ROC AUC

Tabla Evaluacion. Formato 0.0000.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="Arbol",Evaluacion[nombre]="roc_auc")
```

## Precisión

Tabla Evaluacion. Formato 0.00%.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="Arbol",Evaluacion[nombre]="precision")
```

## Sensibilidad

Tabla Evaluacion. Formato 0.00%.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="Arbol",Evaluacion[nombre]="recall")
```

## Exactitud balanceada

Tabla Evaluacion. Formato 0.00%.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="Arbol",Evaluacion[nombre]="balanced_accuracy")
```

## Silueta

Tabla Evaluacion. Formato 0.0000.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="KMeans",Evaluacion[nombre]="silueta_k2")
```

## ARI medio

Tabla Evaluacion. Formato 0.0000.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="KMeans",Evaluacion[nombre]="estabilidad_ari_media")
```

## ARI mínimo

Tabla Evaluacion. Formato 0.0000.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="KMeans",Evaluacion[nombre]="estabilidad_ari_min")
```

## Grupos

Tabla Evaluacion. Formato 0.

```dax
CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]="KMeans",Evaluacion[nombre]="k")
```

## Rutas

Tabla Segmentos. Formato #,0.

```dax
COUNTROWS(Segmentos)
```

## Distancia (mi)

Tabla Segmentos. Formato #,0.00.

```dax
AVERAGE(Segmentos[distancia])
```

## Atraso por ruta

Tabla Segmentos. Formato 0.00%.

```dax
AVERAGE(Segmentos[tasa_atraso])
```

## Cancelación por ruta

Tabla Segmentos. Formato 0.00%.

```dax
AVERAGE(Segmentos[tasa_cancelacion])
```

## Demora por ruta

Tabla Segmentos. Formato #,0.00.

```dax
AVERAGE(Segmentos[retraso_promedio])
```

## Volumen por ruta

Tabla Segmentos. Formato #,0.

```dax
SUM(Segmentos[vuelos])
```

## Vuelos observados

Tabla Semanas. Formato #,0.

```dax
SUM(Semanas[y])
```

## Prophet

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[estimado]),Pronosticos[modelo]="Prophet")
```

## Prophet inferior

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[inferior]),Pronosticos[modelo]="Prophet")
```

## Prophet superior

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[superior]),Pronosticos[modelo]="Prophet")
```

## ARIMA

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[estimado]),Pronosticos[modelo]="ARIMA")
```

## ARIMA inferior

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[inferior]),Pronosticos[modelo]="ARIMA")
```

## ARIMA superior

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[superior]),Pronosticos[modelo]="ARIMA")
```

## Referencia

Tabla Pronosticos. Formato #,0.

```dax
CALCULATE(SUM(Pronosticos[estimado]),Pronosticos[modelo]="Referencia")
```

## RMSE

Tabla Pronosticos. Formato #,0.00.

```dax
VAR metodo = SELECTEDVALUE(Pronosticos[modelo]) RETURN CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]=metodo,Evaluacion[nombre]="rmse")
```

## MAPE

Tabla Pronosticos. Formato 0.00%.

```dax
VAR metodo = SELECTEDVALUE(Pronosticos[modelo]) RETURN CALCULATE(SELECTEDVALUE(Evaluacion[valor]),Evaluacion[modelo]=metodo,Evaluacion[nombre]="mape_pct")/100
```

## Cobertura 95 %

Tabla Pronosticos. Formato 0.00%.

```dax
VAR validas = FILTER(Pronosticos,Pronosticos[etapa]="prueba" && NOT ISBLANK(Pronosticos[observado]) && NOT ISBLANK(Pronosticos[inferior]) && NOT ISBLANK(Pronosticos[superior])) RETURN IF(HASONEVALUE(Pronosticos[modelo]),DIVIDE(COUNTROWS(FILTER(validas,Pronosticos[observado]>=Pronosticos[inferior] && Pronosticos[observado]<=Pronosticos[superior])),COUNTROWS(validas)))
```

## Control del PBIX definitivo

El modelo contiene 53 medidas DAX en 17 tablas y se conecta exclusivamente a `gold` de `DW_INF432_Bala` en modo Import. La conciliación autenticada con SQL Server para los siete KPI principales coincide: 651.051 vuelos, 640.193 evaluables, 559.195 puntuales, A15 87,3478779 %, 9.683 cancelaciones, tasa 1,4872875 % y 1.175 desvíos. El rango mensual de la página de resumen es de 36 meses (`2019-04`–`2022-03`).

