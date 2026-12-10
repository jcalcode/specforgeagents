# Changelog

Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [Unreleased]

### Added

- Plantilla inicial del flujo de desarrollo con agentes.
- Documentación en capas: catálogo de funcionalidades, arquitectura, runbook e índice (`docs/README.md`).
- Controles automáticos de documentación: `scripts/docs-check.sh`, `scripts/changelog-check.sh`, lint de docstrings en Python y jobs de Markdown y CHANGELOG en el CI.
- Revisión de la documentación por el `revisor` y documentación del código como parte de la tarea del `desarrollador`.
- `scripts/setup-github.sh`: configura en GitHub, con un comando, la protección de `main`, los ajustes de Actions y la seguridad.
- `docs/guia-specforgeagents.md` reescrita como guía paso a paso (preparar, publicar la plantilla, crear apps, trabajar día a día, Dependabot, problemas frecuentes).
- Guía de instalación en Windows con WSL 2 + Ubuntu (herramientas, `gh` desde el repositorio oficial de GitHub, trabajo en `~/proyectos`, VS Code con la extensión WSL) e instalador oficial de Claude Code con la línea del `PATH`.
- `.gitattributes` con `*.sh text eol=lf` para que los scripts funcionen aunque el repo se clone en Windows.
- Permisos de `gh` en `.claude/settings.json`: lectura de PR y ejecuciones permitida; `gh pr merge`, `gh pr comment`, `gh pr edit` y `gh api` con confirmación; `gh repo delete`, `gh auth token` y `gh secret` denegados.
- Bloqueos nuevos en el hook `guard.sh`: merge con `--admin` y los comandos de `gh` que borran el repo o exponen credenciales.

### Changed

- El `README.md` de la raíz pasa a ser el de la app; la guía del marco está en `docs/guia-specforgeagents.md`.
- Acciones del CI fijadas por SHA de commit y Dependabot con cooldown y agrupación de actualizaciones.
- La revisión de dependencias solo se ejecuta en repos públicos (o con la variable `ENABLE_DEPENDENCY_REVIEW`).
- `setup-github.sh` ya no confunde un error del listado de rulesets con un identificador.
- El job de Gitleaks recibe el permiso `pull-requests: read` para poder analizar pull requests (sin él falla con un 403).
- El marco pasa a llamarse **SpecForgeAgents**.
- El `documentador` pasa a usar el modelo `sonnet`.
- Los planes técnicos se guardan en `docs/spec/planes/`.
- Los agentes pueden abrir el PR cuando el usuario lo pida; el merge solo se ejecuta con su confirmación explícita, con los checks en verde y nunca con `--admin` (`SECURITY.md`, `/build` y la Parte 4.3 de la guía).
- La guía crea las apps en `~/proyectos`, comprueba los subagentes preguntándole a Claude (el asistente `/agents` ya no existe) y usa la variable `N` para el número del PR de Dependabot.

### Fixed

- Aviso `Deny rule Write(...) never matches`: se retiran las reglas `Write(...)` de `.claude/settings.json` y los controles se protegen solo con reglas `Edit`.
- Nuevas entradas en problemas frecuentes para `claude: command not found` y `\r: command not found`.
