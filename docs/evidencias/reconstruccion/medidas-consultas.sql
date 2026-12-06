-- distancia_millas (bronce)
SELECT SUM(TRY_CONVERT(bigint,TRY_CONVERT(decimal(10,2),Distance))) FROM bronze.vuelo;

-- distancia_millas (plata)
SELECT SUM(CONVERT(bigint,distancia)) FROM silver.vuelo;

-- distancia_millas (oro)
SELECT SUM(CONVERT(bigint,distancia)) FROM gold.fact_vuelo;

-- causas_minutos (plata)
SELECT SUM(CONVERT(bigint,v.minutos)) FROM silver.vuelo CROSS APPLY(VALUES(causa_aerolinea),(causa_clima),(causa_nas),(causa_seguridad),(causa_rotacion)) v(minutos) WHERE retraso>=15 AND minutos>0;

-- causas_minutos (oro)
SELECT SUM(CONVERT(bigint,minutos)) FROM gold.fact_retraso_causa;

-- precipitacion_mm_ventana_vuelos (plata)
SELECT SUM(CONVERT(decimal(20,1),valor/10.0)) FROM silver.clima WHERE elemento='PRCP' AND fecha BETWEEN (SELECT MIN(fecha) FROM silver.vuelo) AND (SELECT MAX(fecha) FROM silver.vuelo);

-- precipitacion_mm_ventana_vuelos (oro)
SELECT SUM(precipitacion_mm) FROM gold.fact_clima_diario;

-- nieve_mm_ventana_vuelos (plata)
SELECT SUM(CONVERT(bigint,valor)) FROM silver.clima WHERE elemento='SNOW' AND fecha BETWEEN (SELECT MIN(fecha) FROM silver.vuelo) AND (SELECT MAX(fecha) FROM silver.vuelo);

-- nieve_mm_ventana_vuelos (oro)
SELECT SUM(CONVERT(bigint,nieve_mm)) FROM gold.fact_clima_diario;

-- area_rectangular_inventario_pies2 (bronce)
SELECT SUM(TRY_CONVERT(bigint,length_ft)*TRY_CONVERT(bigint,width_ft)) FROM bronze.pista;

-- area_rectangular_inventario_pies2 (plata)
SELECT SUM(CONVERT(bigint,largo_pies)*ancho_pies) FROM silver.pista;

-- area_rectangular_inventario_pies2 (oro)
SELECT SUM(CONVERT(bigint,largo_pies)*ancho_pies) FROM gold.fact_inventario_pista;
