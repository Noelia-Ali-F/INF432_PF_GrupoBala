# Centralización de evidencias — Etapas 1 y 3

Fecha de verificación: 07/12/2026.

La carpeta definitiva es:

`C:\Users\ASUS ROG M16\Downloads\INF432_Bala_integracion`

## Organización

```text
docs/evidencias/
├── (evidencias existentes de fuentes, Oro, minería y cifras)
├── powerbi/                         # 6 evidencias DAX/PBIR/SQL
├── mineria/aceptacion_e2_20261207/ # ejecución y cierre complementario de Etapa 2
└── reconstruccion/
    ├── (reconstrucciones históricas y R2/R3)
    └── r9_20261207/                 # 21 archivos R9 + manifiesto SHA-256
```

Los siete PNG definitivos, el PDF, el PBIX, el proyecto PBIP/PBIR/TMDL,
`MEDIDAS_DAX.md` y `MODELO_SEMANTICO.md` permanecen en `powerbi/`; no se
duplicaron dentro de `docs/evidencias/`.

## Evidencias centralizadas

| Etapa | Evidencia | Ruta original | Ruta definitiva | Estado |
|---|---|---|---|---|
| Etapa 1 | Reconstrucción histórica y R2/R3 | Ya estaban en `docs/evidencias/reconstruccion/` | Misma ruta | Conservadas |
| Etapa 1 | Paquete R9 corregido | `AppData\Local\Temp\INF432_Aceptacion_E1_Cierre_20261207_corregido.zip` | `docs/evidencias/reconstruccion/r9_20261207/` | 21 archivos copiados; hashes en `SHA256_MANIFEST.txt` |
| Etapa 1 | Verificación NUL corregida | Evidencia R9 externa | `docs/evidencias/reconstruccion/r9-nul-verification-20261207.json` | Ya estaba centralizada |
| Etapa 3 | DAX, PBIR y conciliación SQL | `docs/evidencias/powerbi/` | Misma ruta | Conservadas |
| Etapa 3 | Capturas definitivas | `powerbi/01_*.png` a `07_*.png` | Misma ruta | Conservadas |
| Etapa 2 | Cuatro notebooks ejecutados, métricas, gráficos y conciliación SQL–DAX | `docs/evidencias/mineria/aceptacion_e2_20261207/` | 19 archivos físicos; 18 entradas en el manifiesto de cierre (el manifiesto no se auto incluye) | Verificadas; permutación K-means documentada |

## Conteos y tamaños

- Reconstrucción y evidencias técnicas: 51 archivos bajo `docs/evidencias/reconstruccion/`.
- Evidencias Power BI: 6 archivos bajo `docs/evidencias/powerbi/`.
- Capturas definitivas Power BI: 7 PNG en `powerbi/`.
- Evidencias totales bajo `docs/evidencias/`: 858.755 bytes, correspondiente a la instantánea anterior a esta actualización documental; editar este README puede modificar el tamaño total.
- Archivos R9 copiados: 21, más `SHA256_MANIFEST.txt`; 76.826 bytes.
- Complemento de cierre de Etapa 2: 19 archivos físicos, 783.927 bytes; 18 archivos están validados por `SHA256_MANIFEST_CIERRE_E2_20261207.txt`.
- Conteo físico registrado antes de esta edición del README: 113 archivos, 1.643.484 bytes bajo `docs/evidencias/`; editar este índice puede modificar ese total.

## Cierre funcional de Power BI

El PBIX oficial corregido y el PDF exportado permanecen centralizados en `powerbi/`:

| Artefacto | Tamaño | SHA-256 | Verificación |
|---|---:|---|---|
| `powerbi/INF432_PF_GrupoBala_Informes.pbix` | 10.754.154 bytes | `5F3042929EC4141C5D13DAF854A8AC0DA0F074384258B8DC8FE289DA8951A1C4` | Reabierto en Power BI Desktop; 17 tablas, 19 relaciones y 53 medidas |
| `powerbi/INF432_PF_GrupoBala_Informes.pdf` | 544.005 bytes | `3B9599EEE6E22BDB5E07DB0C80F9CE17A4E0910B5D7D83992B9AEBC473C7206E` | Exportación real de 5 páginas |

La corrección de K-means quedó incorporada al PBIP/PBIR/TMDL y al PBIX: **Menor riesgo relativo = 133 rutas** y **Mayor riesgo relativo = 57 rutas**, independientemente del identificador numérico del grupo. La conciliación DAX–SQL y la validación estructural PBIR están en `docs/evidencias/powerbi/`.

## Paquetes externos conservados como respaldo

No se copiaron los ZIP para evitar duplicar ZIP y contenido descomprimido.
Permanecen fuera del repositorio:

- `AppData\Local\Temp\INF432_Aceptacion_E1_20261207\INF432_Aceptacion_E1_20261207.zip` — SHA-256 `9DF316C6345413C2700BE95EC03EC21C5267EE6CE3EFC05CA3B4438BB1CCBCC5`.
- `AppData\Local\Temp\INF432_Aceptacion_E1_Cierre_20261207.zip` — SHA-256 `5AA160E7B2D2B95732A4036045F75B0DD93AAF554C265A8241787B9EFADD8F85`.
- `AppData\Local\Temp\INF432_Aceptacion_E1_Cierre_20261207_corregido.zip` — SHA-256 `E5FDC32F484F0BC926F258FAD19053957636C989209EB9F1BCDBCC1BAFAA1B70`.

## Seguridad y publicación

La revisión no encontró contraseñas, tokens, cadenas de conexión con secretos,
bases completas, cachés ni datasets dentro de los archivos centralizados. Los
logs de rutas locales se consideran evidencia interna; no se recomienda
publicarlos sin sanitización adicional. No se ejecutaron operaciones Git.

Las 12 copias intermedias PBIX, además del PBIX oficial, fueron únicamente
identificadas; no se movieron ni eliminaron. El PBIX oficial continúa siendo
`powerbi/INF432_PF_GrupoBala_Informes.pbix`.
