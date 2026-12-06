# Documentación del proyecto

Toda la documentación vive en el repositorio y se revisa en el mismo PR que el código.

## Cómo está organizada

| Capa | Qué responde | Dónde | Quién la mantiene |
|---|---|---|---|
| **Specs** | Qué se decidió construir y por qué (historial de cambios) | `spec/` | `/idea` y `/cambio`; las aprueba una persona |
| **Catálogo de funcionalidades** | Qué hace la app **ahora** | `funcionalidades/` | `documentador` |
| **Arquitectura** | Cómo está construida y por qué | [arquitectura.md](arquitectura.md) y `adr/` | `arquitecto` propone, `documentador` mantiene |
| **Operación** | Cómo se despliega, configura y recupera | [runbook.md](runbook.md) | `documentador` |
| **Código** | Contrato de cada API pública y el porqué de lo no obvio | Docstrings y comentarios en el código | `desarrollador`, en el mismo commit |
| **Referencia de API** | Lista completa de clases, funciones y endpoints | Generada en el CI desde el código | Nadie a mano |
| **Guía del marco** | Cómo se trabaja en este repo (flujo con agentes, controles, configuración de GitHub) | [guia-specforgeagents.md](guia-specforgeagents.md) | La plantilla SpecForgeAgents |

## Reglas

- La spec describe un cambio; el catálogo describe el estado actual. Cuando algo cambia, se actualizan los dos.
- Una spec `implementada` debe aparecer en el campo `specs:` de alguna funcionalidad del catálogo (o declarar `catalogo: no-aplica`).
- Todo fichero de `funcionalidades/` y de `spec/` debe estar enlazado en este índice. `scripts/docs-check.sh` lo comprueba.
- Se documenta el porqué y el contrato, no lo que el código ya dice. No se escribe a mano lo que se puede generar.
- Los diagramas son código (Mermaid dentro del Markdown) para que se versionen y se revisen.

## Índice de funcionalidades

| Funcionalidad | Estado | Specs |
|---|---|---|
| _(ninguna todavía)_ | | |

## Índice de specs

| Spec | Estado |
|---|---|
| _(ninguna todavía)_ | |

Los planes técnicos de cada spec se guardan en `spec/planes/`. Las decisiones de arquitectura están en `adr/` (plantilla en [_plantilla.md](adr/_plantilla.md)).
