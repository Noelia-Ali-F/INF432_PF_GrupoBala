# Conciliación de cifras usadas en las diapositivas

Las cifras se tomaron de `docs/cifras_verificadas.md`, las evidencias de reconstrucción y los artefactos definitivos de Power BI/minería. Cuando se indica una reconstrucción, no se presenta como una nueva ejecución de la base operativa.

| Tema | Cifra mostrada | Fuente local |
|---|---:|---|
| Vuelos históricos SLC | 651.051 | `docs/cifras_verificadas.md`; evidencias de control |
| Periodo de vuelos | abril de 2019 a marzo de 2022, 36 meses | `docs/cifras_verificadas.md` |
| Serie de pronóstico | 156 semanas, 143 de entrenamiento y 13 de prueba | evidencias de Prophet y ARIMA |
| Llegadas evaluables | 640.193 | `docs/cifras_verificadas.md` |
| Llegadas puntuales | 559.195 | `docs/cifras_verificadas.md` |
| A15 | 87,347878 % | `docs/cifras_verificadas.md` |
| Cancelaciones | 9.683; tasa 1,487287 % | `docs/cifras_verificadas.md` |
| Desvíos | 1.175 | `docs/cifras_verificadas.md` |
| Prophet | RMSE 1.360,92; MAPE 32,51 %; cobertura 2/13 | `docs/evidencias/mineria/aceptacion_e2_20261207/README.md` |
| ARIMA | RMSE 100,09; MAPE 1,92 %; cobertura 13/13 | `docs/evidencias/mineria/aceptacion_e2_20261207/README.md` |
| Referencia estacional | RMSE 231,47; MAPE 4,74 % | `docs/evidencias/mineria/aceptacion_e2_20261207/README.md` |
| Árbol de decisión | 52.919 predicciones; ROC-AUC 0,6201; precision 25,30 %; recall 36,96 %; balanced accuracy 58,87 % | evidencias de minería y Oro |
| K-means | 190 rutas evaluadas; 650.695 vuelos asociados; 356 excluidos; silhouette 0,4270; ARI medio 0,9865 | `docs/evidencias/reconstruccion/kmeans-orden-DOT.json` y evidencias E2 |
| K-means, menor riesgo relativo | 133 rutas; atraso medio 9,74 %; cancelación media 1,09 % | evidencias de perfiles de segmentación |
| K-means, mayor riesgo relativo | 57 rutas; atraso medio 17,40 %; cancelación media 2,04 % | evidencias de perfiles de segmentación |
| Inventario C8 | 6 instalaciones: 5.779.099 pies²; 4 con dos extremos: 5.773.650 pies²; 3 abiertas con dos extremos: 5.039.700 pies² | `docs/evidencias/reconstruccion/r9_20261207/consultas-c1-c8.log` y controles C8 |
| Power BI | 17 tablas, 19 relaciones, 53 medidas y 5 páginas | `powerbi/MODELO_SEMANTICO.md`, `powerbi/MEDIDAS_DAX.md` y PDF oficial; las cinco páginas fueron incorporadas como imágenes en la diapositiva 15 |

La reducción de MAPE de ARIMA frente a la referencia se presenta como aproximada: con los valores no redondeados 4,7445 % y 1,9159 % es aproximadamente 59,6 %. Limitaciones mantenidas: periodo histórico hasta marzo de 2022, pronósticos históricos, condiciones específicas de licencia TranStats/BTS y aceptación docente de C-07 aún no demostrada. La presentación no afirma despliegue operativo ni impactos financieros realizados.
