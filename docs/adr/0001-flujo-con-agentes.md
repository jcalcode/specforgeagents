# ADR-0001: Desarrollo con agentes de IA controlado por spec y puertas de calidad

- **Estado:** aceptada
- **Fecha:** AAAA-MM-DD
- **Spec relacionada:** (plantilla)

## Contexto
Se quiere desarrollar aplicaciones con ayuda de agentes de IA manteniendo código estable, seguro, mantenible y escalable. Los agentes pueden producir código plausible pero incorrecto, inventar dependencias o validar su propio trabajo sin rigor.

## Decisión
Este marco de trabajo se denomina **SpecForgeAgents**. Sus principios:

- La **spec aprobada** es la fuente de verdad. Ningún agente escribe código sin ella.
- Cada agente tiene **un rol, permisos mínimos y contexto propio**. Quien escribe el código no lo revisa.
- El control lo ejercen **puertas deterministas** (`scripts/check.sh`, hooks, CI de GitHub) y **revisión humana**, no los propios agentes.
- Todo cambio posterior a la spec pasa por `/cambio` y vuelve a la spec.
- El orquestador es la sesión principal de Claude Code. Los modelos se asignan por agente (campo `model`).

## Alternativas consideradas
1. **Un único agente que lo hace todo:** más simple, pero sin separación de roles ni revisión independiente.
2. **Orquestador externo multi-proveedor desde el inicio:** más flexible, pero más complejidad y más superficie de exposición de datos antes de saber qué compensa.

## Consecuencias
- Más disciplina inicial (escribir y aprobar la spec) a cambio de menos retrabajo.
- Dependencia de Claude Code como entorno de ejecución. Escalar a un orquestador externo es posible: la spec, los tests y las puertas de calidad no cambian.
