# Procedimiento de cierre y entrega · INF432 GrupoBala

Este procedimiento prepara la integración sin reescribir el historial. La copia local parte de `main` en `a82bcd5`, sincronizada con `origin/main` al iniciar este cierre. En esta fase no se ejecutaron commit, push, merge, tag, ETL, notebooks ni SQL Server.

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

El estado esperado antes de incorporar cambios era `main...origin/main` en `a82bcd5`, cuatro ramas remotas (`main`, `noelia`, `alexander`, `walter`) y ninguna etiqueta. Después de este cierre local habrá modificaciones y movimientos sin commit, que deben revisarse manualmente.

## Lista explícita para revisar y agregar

La integración debe incluir las rutas que se modificaron o se movieron:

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
  docs/actualizada/INF432_PF_GrupoBala_Bitacora_ETL.pdf `
  docs/diapositivas/INF432_PF_GrupoBala_Diapositivas.pptx `
  docs/diapositivas/INF432_PF_GrupoBala_Diapositivas.pdf `
  docs/informe/AUDITORIA_INFORME_FINAL.md `
  docs/diapositivas/AUDITORIA_DIAPOSITIVAS_FINAL.md
```

La lista explícita permite que Git detecte los movimientos y evita incorporar datos, cachés, respaldos o configuraciones privadas. El PBIX oficial local `powerbi/INF432_PF_GrupoBala_Informes.pbix` no se agrega mientras la vía de distribución y la licencia no estén confirmadas. Si el docente autoriza su publicación, agregarlo por ruta exacta y verificar el hash antes del commit.

## Validación antes de autorizar un commit

```powershell
git status --short
git diff --cached --check
git diff --cached --stat
git diff --cached --name-status
git diff --cached -- README.md .gitignore docs/CUMPLIMIENTO_ENUNCIADO_FINAL.md docs/CIERRE_ENTREGA_FINAL.md
git ls-files | Select-String '(^|/)\\.env$|\\.bak$|\\.mdf$|\\.ldf$|\\.pbi/|\\.venv|/tmp/'
```

Confirmar que los cinco entregables documentales están directamente en `docs/`, que el PDF de Power BI usa `INF432_PF_GrupoBala_Informes.pdf`, que el README no enlaza rutas antiguas y que no se incorporó el PBIX sin autorización.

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

El archivo local oficial es `powerbi/INF432_PF_GrupoBala_Informes.pbix`, de 10.760.442 bytes y SHA-256 `AC78ED75130644E29044D1EE8486813FA3657AF41ACA7470752A51C871774EBB`. Antes de publicarlo, comprobar que el docente acepta la vía y que las condiciones de BTS/ClickHouse permiten compartir el archivo. Si se publica:

```powershell
Get-FileHash powerbi/INF432_PF_GrupoBala_Informes.pbix -Algorithm SHA256
git add -- powerbi/INF432_PF_GrupoBala_Informes.pbix
git diff --cached --stat
```

El PBIP, PBIR, TMDL y PDF permanecen disponibles como soporte. El PBIP no sustituye al PBIX exigido por `6.2`.

## Docente y Classroom

El enunciado indica que el aula virtual recibe el enlace al repositorio. Si el repositorio es privado, entrar a **Settings → Collaborators → Add people**, usar el usuario real del docente confirmado por el grupo y comprobar la aceptación desde la cuenta del docente. No inventar el usuario ni afirmar acceso sin comprobación. El enlace previsto para Classroom es:

`https://github.com/Noelia-Ali-F/INF432_PF_GrupoBala`

## Etiqueta `entrega-final`

Crear el tag solamente cuando el commit definitivo en `main` esté publicado, el PBIX tenga una vía aceptada, el número de grupo esté resuelto si corresponde y el docente haya autorizado el cierre. La fecha de creación será la real. No se debe retrofechar. El enunciado indica que commits posteriores no se consideran y que una etiqueta fuera de plazo recibe descuento.

```powershell
git fetch origin --tags
git rev-parse origin/main
git ls-remote --tags origin refs/tags/entrega-final 'refs/tags/entrega-final^{}'
$aprobado = Read-Host 'SHA completo de main aprobado para la entrega'
if ((git rev-parse origin/main) -ne $aprobado) { throw 'El SHA aprobado no coincide con origin/main' }
if (git tag --list entrega-final) { throw 'Ya existe una etiqueta local con ese nombre' }
git tag -a entrega-final $aprobado -m 'Entrega final INF432 GrupoBala'
git push origin refs/tags/entrega-final
git ls-remote --tags origin refs/tags/entrega-final 'refs/tags/entrega-final^{}'
```

Verificar el commit apuntado por la referencia pelada del tag y clonar esa etiqueta en una carpeta nueva. Solo después entregar el enlace en Classroom.
