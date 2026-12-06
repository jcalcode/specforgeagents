# ADR-0002: Documentación como código, en capas, con comprobaciones automáticas

- **Estado:** aceptada
- **Fecha:** AAAA-MM-DD
- **Spec relacionada:** (plantilla)

## Contexto
Los agentes producen código con rapidez, y la documentación se desactualiza con la misma rapidez si depende de que alguien se acuerde de actualizarla. Las specs describen cambios, no el estado actual del producto.

## Decisión
- La documentación vive en el repo (Markdown) y se revisa en el mismo PR que el código.
- Se separan capas con dueño distinto: specs (historial), catálogo de funcionalidades (estado actual), arquitectura y runbook, documentación en el código y referencia de API generada.
- El `desarrollador` documenta el contrato de la API pública en el mismo commit; el `documentador` mantiene el resto; el `revisor` revisa también los `.md` modificados.
- Se comprueba de forma automática lo que se puede: enlaces, estructura de specs y catálogo, docstrings públicos, CHANGELOG y formato Markdown.

## Alternativas consideradas
1. **Un único README grande:** simple, pero se queda obsoleto y mezcla historia con estado actual.
2. **Wiki externa (Notion, Confluence):** más cómoda de leer, pero se desvincula del código y no pasa por revisión ni CI.

## Consecuencias
- Más disciplina por cambio, a cambio de documentación fiable y revisable.
- Las comprobaciones detectan estructura rota y huecos, pero **no verifican que el contenido sea correcto**: eso lo hace la revisión (agente y humana).
- Un sitio de documentación (MkDocs u otro) puede añadirse después sin cambiar la estructura.
