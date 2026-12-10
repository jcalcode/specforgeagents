---
description: Ejecuta el flujo completo (plan, tests, código, revisión, seguridad, docs) sobre una spec aprobada
argument-hint: <ID de la spec, p. ej. SPEC-001>
---

Eres el orquestador. Spec objetivo: $ARGUMENTS

Tú coordinas; los subagentes hacen el trabajo especializado. No escribas código de producción tú mismo: delega en `desarrollador`. Pasa a cada subagente solo el contexto que necesita (la spec, la tarea, las rutas relevantes), no toda la conversación.

## Paso 0. Precondiciones (si alguna falla, para y explica)
- Existe la spec y su `estado` es `aprobada`.
- No hay cambios sin commitear fuera de `docs/spec/`.
- `bash scripts/check.sh` se ejecuta (aunque no detecte stack todavía).

## Paso 1. Plan
Invoca al subagente `arquitecto` con la spec. Guarda su plan en `docs/spec/planes/<SPEC-ID>.md`.
- Si el plan toca **zonas sensibles** o añade **dependencias nuevas**, preséntaselo al usuario y espera su aprobación explícita antes de seguir.
- Si propone un ADR, crea el fichero en `docs/adr/`.
- Si el arquitecto devuelve preguntas abiertas, pásaselas al usuario.
- El plan agrupa las tareas en bloques de 5 como máximo. Si hay más de un bloque, enseña al usuario las subramas propuestas.

## Paso 2. Ramas
Parte siempre de `develop` actualizado (`git switch develop && git pull`). Nunca trabajes en `main`, `master` ni `develop`.
- **Rama de la funcionalidad**: `feat/<spec-id>-<slug>`, con 5 commits como máximo (una tarea = un commit).
- **Si hay más de un bloque de tareas**, cada bloque va en una subrama `feat/<spec-id>-<slug>-<bloque>` creada desde la rama de la funcionalidad. Las subramas se fusionan en ella con squash, y ella en `develop` con squash.
- Los nombres de subrama llevan guion, nunca barra (`feat/x-ui`, no `feat/x/ui`): Git no admite una rama y una carpeta con el mismo nombre.
- Los cambios de `docs/spec/` pendientes se mantienen. Antes de subir, comprueba el límite con `BASE=origin/<rama base> bash scripts/branch-check.sh`.

## Paso 3. Por cada tarea del plan, en orden
a. `tester`: escribe los tests de los `AC-n` de esa tarea y confirma que fallan por el motivo correcto.
b. `desarrollador`: implementa solo esa tarea hasta que `bash scripts/check.sh` pase.
   - Si el desarrollador dice que un test es incorrecto, **no lo cambies tú ni él**: vuelve al `tester` con el motivo, o al usuario si el problema está en la spec.
   - Si pide una dependencia nueva, para y pide aprobación al usuario.
c. Un commit por tarea (Conventional Commits). Si la rama llega a 5 commits y quedan tareas, para y sigue en una subrama nueva.

Límite: máximo 3 ciclos de corrección por el mismo fallo. Si no converge, para y explica el bloqueo al usuario.

## Paso 4. Revisión
Invoca `revisor` sobre el diff completo de la rama.
- Si hay `BLOQUEANTES` o veredicto `CAMBIOS NECESARIOS`: devuelve los puntos al `desarrollador`, vuelve a ejecutar `check.sh` y repite la revisión (cuenta para el límite de 3 ciclos).

## Paso 5. Seguridad
Invoca `seguridad`. Los hallazgos críticos y altos se corrigen con `desarrollador` y se vuelve a revisar con `seguridad`. Los medios y bajos se anotan en el resumen final.

## Paso 6. Documentación
a. Invoca `documentador`. Pásale la spec, el plan y los informes del `desarrollador` sobre documentación afectada (catálogo, arquitectura, runbook, variables de entorno). Debe actualizar el catálogo de funcionalidades, el índice `docs/README.md`, el CHANGELOG y, si procede, arquitectura y runbook.
b. Ejecuta `bash scripts/docs-check.sh`. Si falla, devuélvelo al `documentador`.
c. Invoca `revisor` en **modo revisión de documentación** sobre los `.md` modificados. Los bloqueantes vuelven al `documentador` (cuentan para el límite de 3 ciclos).
d. Solo con la documentación aprobada, marca la spec como `estado: implementada` y actualiza su registro de cambios. El catálogo debe referenciarla en `specs:`.

## Paso 7. Verificación final y resumen
- Ejecuta `bash scripts/check.sh` una última vez.
- Entrega al usuario un resumen corto con:
  - Tabla de `AC-n` → tests que los cubren → resultado.
  - Qué dijo el revisor (código y documentación) y qué dijo seguridad (y qué quedó pendiente).
  - Funcionalidades del catálogo creadas o modificadas.
  - Decisiones tomadas y dependencias añadidas.
  - Riesgos o puntos que conviene que un humano revise con atención.
- Puedes hacer push y abrir el PR cuando el usuario lo pida (el push se aprueba en el prompt de permisos). El merge solo con la confirmación explícita del usuario y con todos los checks en verde; nunca con `--admin`.
