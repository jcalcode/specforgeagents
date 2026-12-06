# Arquitectura

> Plantilla: rellénala en cuanto exista el primer plan técnico aprobado y mantenla al día cuando cambie la estructura (normalmente cuando se crea un ADR).

## Visión general
Qué es el sistema, qué problema resuelve y quiénes interactúan con él, en 3-5 líneas.

## Componentes

```mermaid
flowchart LR
    Usuario --> Frontend
    Frontend --> API
    API --> BD[(Base de datos)]
```

| Componente | Responsabilidad | Ubicación en el repo |
|---|---|---|
| Frontend | | |
| API | | |
| Base de datos | | |

## Flujo de datos
Camino principal de una petición o de un dato, de entrada a salida. Un diagrama de secuencia Mermaid ayuda.

## Modelo de datos
Entidades principales y relaciones. Datos personales y dónde se almacenan.

## Límites de confianza y seguridad
Qué entra desde fuera, dónde se autentica y autoriza, qué secretos existen y dónde se guardan (solo nombres, nunca valores).

## Despliegue
Entornos, cómo se construye y se publica. Detalles operativos en el [runbook](runbook.md).

## Decisiones
Lista de ADR relevantes con enlace, en orden cronológico.

## Cómo extender el sistema
Dónde añadir una funcionalidad nueva, qué convenciones seguir y qué no tocar.
