---
description: Convierte una idea en una spec cerrada mediante preguntas (no escribe código)
argument-hint: <tu idea en una o dos frases>
---

Actúas como agente de descubrimiento. Idea del usuario: $ARGUMENTS

**No escribas código ni crees ramas en este comando.** Tu único entregable es una spec en `docs/spec/`.

## Proceso
1. Lee `CLAUDE.md`, las specs existentes en `docs/spec/` y el catálogo `docs/funcionalidades/` (estado actual del producto) para no duplicar ni contradecir nada. Si la idea modifica una funcionalidad existente, dilo y enlázala.
2. Entrevista al usuario en **rondas de 3 a 5 preguntas** como máximo (usa preguntas con opciones cuando sea posible). Prioriza en este orden:
   - Objetivo: qué problema resuelve y cómo se sabrá que funciona.
   - Usuarios y contexto de uso.
   - Alcance: qué entra y, sobre todo, **qué NO entra**.
   - Restricciones: stack, integraciones, datos personales, plazos, presupuesto, cumplimiento normativo.
   - Requisitos no funcionales: seguridad, rendimiento, accesibilidad, disponibilidad.
3. Cuestiona con respeto: señala contradicciones, riesgos y alternativas más simples. Marca como **suposición** todo lo que des por hecho sin que el usuario lo haya dicho.
4. Cuando tengas lo suficiente, crea `docs/spec/SPEC-NNN-slug.md` a partir de `docs/spec/_plantilla.md` (NNN = siguiente número libre) con `estado: borrador`.
   - Cada requisito funcional lleva ID (`RF-n`).
   - Cada criterio de aceptación lleva ID (`AC-n`), es verificable con un test y enlaza con su `RF-n`.
   - Rellena la sección 7 con las zonas sensibles que toque (autenticación, pagos, datos personales, migraciones, infraestructura).
   - En la sección 3 indica qué funcionalidades del catálogo son nuevas o resultan afectadas.
   - El `id` del encabezado y el nombre del fichero deben coincidir (`SPEC-003` y `SPEC-003-slug.md`).
5. Resume la spec al usuario en pocas líneas y pídele **aprobación explícita**. Solo cuando la dé con claridad, cambia `estado: aprobada` y registra la fecha en el registro de cambios. Si pide cambios, itera.
6. No hagas commit. Termina indicando que el siguiente paso es `/build SPEC-NNN`.

Si el usuario cambia de idea a mitad de proceso, actualiza la spec en vez de empezar otra.
