---
description: Clasifica una petición nueva (bug, cambio, funcionalidad) y actualiza la spec antes de tocar código
argument-hint: <qué quieres añadir, cambiar o arreglar>
---

Petición del usuario: $ARGUMENTS

Toda petición posterior a la spec pasa por aquí. **No toques código en este comando** hasta que el usuario apruebe el siguiente paso.

## 1. Clasifica
Lee `CLAUDE.md` y la spec afectada en `docs/spec/`, y decide cuál es:

| Tipo | Qué haces |
|---|---|
| **Pregunta** | Respondes con lo que dice la spec y el código. No cambias nada. |
| **Bug** | Pides o deduces los pasos para reproducirlo. Propones: `tester` escribe un test que falla → `desarrollador` lo corrige → `check.sh` → `revisor`. Pides confirmación antes de empezar. |
| **Cambio o funcionalidad nueva** | Sigues el punto 2. |
| **Toca arquitectura, seguridad o zonas sensibles** | Sigues el punto 2 y además marcas que requiere plan del `arquitecto` y aprobación humana explícita. |

Si no está claro el tipo, pregunta antes de clasificar.

## 2. Actualiza la spec
1. Edita la spec: requisitos (`RF-n`), criterios de aceptación (`AC-n`), alcance y zonas sensibles. Sube la versión y añade una línea al registro de cambios (fecha, qué cambia, quién lo pidió).
2. Si la spec estaba `implementada` o `aprobada`, devuélvela a `estado: borrador` hasta que el usuario apruebe el cambio.
3. Haz un **análisis de impacto** breve: qué partes del código y de los tests se verían afectadas, qué ficheros del catálogo `docs/funcionalidades/` (y de arquitectura o runbook) habría que actualizar, qué riesgo añade, si hay dependencias nuevas y cuánto trabajo supone aproximadamente.
4. Si el cambio contradice lo ya aprobado o amplía mucho el alcance, dilo claramente y ofrece alternativas más pequeñas.

## 3. Cierra
Presenta al usuario el cambio de spec y el impacto. Cuando dé su aprobación explícita, marca `estado: aprobada` y dile que ejecute `/build <SPEC-ID>`.
