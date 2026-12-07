# Procedimiento de cierre y entrega · INF432 GrupoBala

Este procedimiento documenta el cierre autorizado sin reescribir el historial. La copia local parte de `main` sincronizada con `origin/main`; la etiqueta anotada `entrega-final` ya existe y apunta al commit publicado `c9dd075a3e92946f9b4985d0db114df226b57c4a`. Esta corrección documental no ejecuta commit, push, merge ni operaciones sobre la etiqueta. Tampoco se ejecutan ETL, notebooks ni SQL Server.

## Estado y revisión previa

Desde la raíz del clon:

```powershell
$ErrorActionPreference = 'Stop'
git status --short --branch
git branch -a
git remote -v
git rev-parse HEAD
git rev-parse origin/main
git log --oneline --decorate -17
git tag --list
git diff --check
```

El estado publicado de referencia es `main...origin/main` en `c9dd075a3e92946f9b4985d0db114df226b57c4a`, cuatro ramas remotas (`main`, `noelia`, `alexander`, `walter`) y la etiqueta `entrega-final` apuntando a ese mismo commit. Los cambios locales posteriores deben distinguirse de la versión etiquetada y no se consideran publicados hasta un commit y push autorizados.

## Lista explícita para revisar y agregar

La integración debe incluir las rutas documentales nuevas o corregidas:

```powershell
git add -- `
  .gitignore `
  README.md `
  docs/CUMPLIMIENTO_ENUNCIADO_FINAL.md `
  docs/CIERRE_ENTREGA_FINAL.md `
  docs/INF432_PF_GrupoBala_Informe.docx `
  docs/INF432_PF_GrupoBala_Informe.pdf `
  docs/INF432_PF_GrupoBala_Bitacora_ETL.pdf `
  docs/INF432_PF_GrupoBala_Diapositivas.pptx `
  docs/INF432_PF_GrupoBala_Diapositivas.pdf `
  docs/informe/INF432_PF_GrupoBala_Informe.docx `
  docs/informe/INF432_PF_GrupoBala_Informe.pdf `
  docs/diapositivas/INF432_PF_GrupoBala_Diapositivas.pptx `
  docs/diapositivas/INF432_PF_GrupoBala_Diapositivas.pdf `
  docs/informe/AUDITORIA_INFORME_FINAL.md `
  docs/diapositivas/AUDITORIA_DIAPOSITIVAS_FINAL.md `
  docs/INF432_PF_GrupoBala_Anexo_A.docx `
  docs/INF432_PF_GrupoBala_Anexo_A.pdf `
  docs/auditoria_final/VERIFICACION_LICENCIA_BTS.md `
  docs/auditoria_final/VERIFICACION_SQL_SERVER.md `
  docs/auditoria_final/VERIFICACION_CRITERIO_C07.md
```

La lista explícita evita incorporar datos, cachés, respaldos o configuraciones privadas. El PBIX oficial corregido es `powerbi/INF432_PF_GrupoBala_Informes.pbix`, 10.754.154 bytes, SHA-256 `5F3042929EC4141C5D13DAF854A8AC0DA0F074384258B8DC8FE289DA8951A1C4`. El PDF asociado tiene 5 páginas, 544.005 bytes y SHA-256 `3B9599EEE6E22BDB5E07DB0C80F9CE17A4E0910B5D7D83992B9AEBC473C7206E`.

## Validación antes de autorizar un commit

```powershell
git status --short
git diff --cached --check
git diff --cached --stat
git diff --cached --name-status
git diff --cached -- README.md .gitignore docs/CUMPLIMIENTO_ENUNCIADO_FINAL.md docs/CIERRE_ENTREGA_FINAL.md
git ls-files | Select-String '(^|/)\\.env$|\\.bak$|\\.mdf$|\\.ldf$|\\.pbi/|\\.venv|/tmp/'
```

Confirmar que los cinco entregables documentales están directamente en `docs/`, que el PDF de Power BI usa `INF432_PF_GrupoBala_Informes.pdf`, que el README no enlaza rutas antiguas y que el PBIX no se incorpora a un commit documental sin autorización expresa.

## Commit y push directo a `main`, solo con autorización

```powershell
git config user.name
git config user.email
git var GIT_AUTHOR_IDENT
git commit -m 'docs: cerrar cumplimiento y estructura de entrega'
git push origin main
```

La cuenta y el correo deben pertenecer a la persona que autoriza el cierre. No se deben cambiar autores ni reescribir commits previos. El commit se registra directamente en `main`; se conservan únicamente `main`, `noelia`, `alexander` y `walter`. No se crea otra rama ni otro Pull Request.

## PBIX obligatorio

El archivo oficial es `powerbi/INF432_PF_GrupoBala_Informes.pbix`, de 10.754.154 bytes y SHA-256 `5F3042929EC4141C5D13DAF854A8AC0DA0F074384258B8DC8FE289DA8951A1C4`. La vía Import fue autorizada por el grupo y las salvedades de procedencia/licencia permanecen documentadas; no se afirma una licencia específica de TranStats ni aprobación docente. El PBIX es un entregable local de esta carpeta y no se publica desde este cierre en GitHub.

```powershell
Get-FileHash powerbi/INF432_PF_GrupoBala_Informes.pbix -Algorithm SHA256
```

El PBIP, PBIR, TMDL y PDF permanecen disponibles como soporte. El PBIP no sustituye al PBIX exigido por `6.2`.

## Docente y Classroom

El enunciado indica que el aula virtual recibe el enlace al repositorio. Si el repositorio es privado, entrar a **Settings → Collaborators → Add people**, usar el usuario real del docente confirmado por el grupo y comprobar la aceptación desde la cuenta del docente. No inventar el usuario ni afirmar acceso sin comprobación. El enlace previsto para Classroom es:

`https://github.com/Noelia-Ali-F/INF432_PF_GrupoBala`

## Etiqueta `entrega-final`

La etiqueta ya existe. El identificador oficial del grupo es `GrupoBala`, sin G## adicional. No se debe crear otra etiqueta, moverla ni retrofecharla durante esta revisión. La aprobación del Anexo A y la defensa oral siguen siendo asuntos docentes externos y no se inventan.

```powershell
git fetch origin --tags
git rev-parse origin/main
git ls-remote --tags origin refs/tags/entrega-final 'refs/tags/entrega-final^{}'
git rev-parse entrega-final
git rev-parse entrega-final^{}
```

Verificar el commit apuntado por la referencia pelada del tag y clonar esa etiqueta en una carpeta nueva. Solo después entregar el enlace en Classroom.
