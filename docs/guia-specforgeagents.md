# SpecForgeAgents: guía paso a paso

**Desarrollo con agentes de IA guiado por especificaciones, con control de calidad y seguridad integrados.**

Esta guía es una receta: cada paso dice qué ejecutar y qué deberías ver. No hay decisiones que tomar, todo está ya decidido. Funciona con Claude Code y GitHub. Los comandos son para macOS o Linux; en Windows usa WSL o Git Bash.

El `README.md` de la raíz es el de **tu app**. Esta guía explica **cómo se trabaja**, y viaja con la plantilla a cada app creada a partir de ella.

## Resumen en 30 segundos

| Cuándo | Qué haces | Dónde |
|---|---|---|
| Una vez en tu ordenador | Instalar `git`, `gh` y Claude Code | [Parte 1](#parte-1-preparar-tu-ordenador-una-sola-vez) |
| Una vez en total | Publicar esta plantilla en tu GitHub | [Parte 2](#parte-2-publicar-la-plantilla-una-sola-vez) |
| Cada app nueva | Crear el repo desde la plantilla y ejecutar un script | [Parte 3](#parte-3-crear-una-app-nueva-cada-vez) |
| Cada cambio | Rama, pull request, CI en verde, fusionar | [Parte 4](#parte-4-trabajar-día-a-día) |
| Cada semana | Revisar el PR agrupado de Dependabot | [Parte 5](#parte-5-pull-requests-de-dependabot) |
| Si algo falla | Buscar el mensaje en la tabla | [Parte 6](#parte-6-problemas-frecuentes) |

## Parte 1: preparar tu ordenador (una sola vez)

### 1.1 Instalar las herramientas

En macOS:

```bash
brew install git gh
```

Si falla `brew`, instálalo desde <https://brew.sh>. En Linux o Windows, mira la sección [Windows](#windows-wsl-2--ubuntu) para instalar `git` y `gh` en Ubuntu.

Instala Claude Code con el instalador oficial (macOS, Linux y WSL):

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Añade su carpeta al `PATH` para que el terminal encuentre el comando `claude`. En macOS (zsh):

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
```

En Linux y WSL (bash):

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc
```

Comprueba que funciona:

```bash
git --version && gh --version && claude --version
```

Debe imprimir las tres versiones. Más detalles en las [instrucciones oficiales](https://docs.claude.com/en/docs/claude-code/overview).

### Windows (WSL 2 + Ubuntu)

En Windows se trabaja dentro de Ubuntu con WSL 2. Abre PowerShell **como administrador** y ejecuta:

```powershell
wsl --install
```

Reinicia si te lo pide, abre **Ubuntu** desde el menú Inicio y crea tu usuario. Desde ese momento, todos los comandos de esta guía se escriben en el terminal de Ubuntu.

Instala las herramientas básicas:

```bash
sudo apt update && sudo apt install -y git curl unzip perl
```

Instala `gh` desde el repositorio oficial de GitHub (no uses el paquete de Ubuntu, que suele estar desactualizado):

```bash
sudo mkdir -p -m 755 /etc/apt/keyrings
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
  | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null
sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
  | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update && sudo apt install -y gh
```

Después instala Claude Code con el instalador de arriba (con la línea del `PATH` para `~/.bashrc`).

Reglas para que todo funcione bien en WSL:

- **Trabaja siempre en `~/proyectos`** (dentro de Ubuntu), **nunca en `/mnt/c`**: el disco de Windows es mucho más lento desde WSL y provoca problemas de permisos y de saltos de línea.
- **Editor:** instala VS Code en Windows con la extensión **WSL** y ábrelo desde Ubuntu, dentro de la carpeta del proyecto, con `code .`.
- **Si ves `\r: command not found`** al ejecutar un script, el repo se clonó con saltos de línea de Windows. Ejecuta `git config --global core.autocrlf input` y vuelve a clonar el repo.

### 1.2 Decirle a git quién eres (solo si nunca lo hiciste)

Comprueba si ya está configurado:

```bash
git config --global user.name && git config --global user.email
```

Si no imprime nada, ejecútalos con tus datos:

```bash
git config --global user.name "Tu Nombre"
git config --global user.email "tu-correo@ejemplo.com"
```

### 1.3 Iniciar sesión en GitHub

```bash
gh auth login
```

Elige, por este orden: **GitHub.com**, **HTTPS**, **Yes** (autenticar git) y **Login with a web browser**. Copia el código que muestra, pégalo en el navegador y acepta. Comprueba:

```bash
gh auth status
```

Debe decir `Logged in to github.com`. **No pegues tokens en ningún chat ni archivo.**

## Parte 2: publicar la plantilla (una sola vez)

Descomprime el zip de la plantilla y entra en la carpeta:

```bash
unzip SpecForgeAgents-v2.2.zip
cd specforgeagents
```

Pon tu usuario de GitHub como propietario del código (no cambia nada si ya es el tuyo):

```bash
perl -pi -e "s/\@jcalcode/\@$(gh api user --jq .login)/g" .github/CODEOWNERS
```

Crea el repositorio local y súbelo a GitHub como repo privado:

```bash
git init -b main
git add .
git commit -m "chore: plantilla inicial SpecForgeAgents"
gh repo create specforgeagents --private --source=. --push \
  --description "Plantilla para desarrollar apps con agentes de IA en Claude Code, con calidad y seguridad integradas"
```

Configura GitHub (protección de `main`, seguridad, Actions) y márcalo como plantilla, todo con un solo comando:

```bash
bash scripts/setup-github.sh --template
```

Debe terminar con `✔ Todo configurado`. Si algún paso sale con `✘`, el propio script te dice el ajuste exacto que debes hacer a mano en la web. Mira [qué hace el script](#qué-configura-el-script-de-github).

Comprueba que el CI pasa:

```bash
gh run list --branch main --limit 3
```

La fila de `CI` debe tener `✓`. Tarda menos de un minuto. La plantilla ya está lista.

## Parte 3: crear una app nueva (cada vez)

Ve a tu carpeta de proyectos, para no crear la app dentro de otro repo:

```bash
mkdir -p ~/proyectos && cd ~/proyectos
```

Sustituye `MI-APP` por el nombre de tu app (sin espacios):

```bash
gh repo create MI-APP --template "$(gh api user --jq .login)/specforgeagents" --private --clone
cd MI-APP
bash scripts/setup-github.sh
```

El script debe terminar con `✔ Todo configurado`. Después crea una rama de trabajo y abre Claude Code:

```bash
git checkout -b chore/inicio
claude
```

La primera vez, Claude Code pregunta si confías en la carpeta: acepta. También pide confirmar los hooks del proyecto: acéptalos (están en `scripts/hooks/` y puedes leerlos antes).

Comprueba que está todo cargado, escribiendo esto en Claude Code:

| Escribe | Debes ver |
|---|---|
| `lista los subagentes disponibles en este proyecto` (pregúntaselo a Claude) | arquitecto, desarrollador, documentador, revisor, seguridad y tester |
| `/hooks` | un hook en `PreToolUse` (Bash) y otro en `Stop` |
| `/` | los comandos `/idea`, `/build` y `/cambio` |

Al escribir `/` puede que la lista no muestre todos los comandos: no pasa nada, escribe `/idea` directamente y funcionará.

Dile a Claude tu stack, con una frase como esta (cámbiala por la tuya):

```text
Rellena la sección Stack de CLAUDE.md: usaremos Python 3.12 con FastAPI y pytest.
```

Y pon el nombre de tu app en `README.md`:

```text
Cambia en README.md el título "Nombre de la aplicación" por "MI-APP".
```

Ahora ya puedes empezar con tu idea:

```text
/idea Quiero una app que ...
```

Claude te hará preguntas hasta cerrar la spec. Cuando la apruebes, lanza la construcción con `/build SPEC-001`.

## Parte 4: trabajar día a día

**Regla de oro:** nada entra en `main` directamente. Todo va en una rama, en un pull request (PR) y pasa por el CI. Las protecciones de GitHub ya lo impiden, y los hooks de Claude también.

### 4.1 Cada cambio nuevo

Desde `main` actualizado, crea una rama y trabaja en Claude Code:

```bash
git checkout main && git pull
git checkout -b feat/nombre-corto
claude
```

Usa `/idea` para algo nuevo, `/cambio` para modificar algo existente y `/build SPEC-00X` para construir una spec aprobada.

### 4.2 Subir los cambios y abrir el PR

```bash
git push -u origin HEAD
gh pr create --fill
gh pr checks --watch
```

`gh pr checks --watch` va mostrando los checks hasta que terminan. Deben quedar así:

| Check | Resultado esperado |
|---|---|
| Calidad (lint, tipos, tests) | ✓ |
| Documentación (formato Markdown) | ✓ |
| CHANGELOG actualizado | ✓, o saltado si el PR lleva la etiqueta `sin-changelog` |
| Seguridad (Semgrep) | ✓ |
| Secretos (Gitleaks) | ✓ |
| Revisión de dependencias | Saltado en repos privados (es normal) |

### 4.3 Revisar y fusionar (lo decides tú)

Claude puede abrir el PR por ti y también lanzar `gh pr merge`, pero Claude Code te pedirá confirmación **cada vez** antes de fusionar. La decisión es siempre tuya. Dos reglas que no se saltan nunca:

- **Nunca se usa `--admin`** (se salta las protecciones de `main`; el hook lo bloquea).
- **Nunca se fusiona con checks en rojo.**

Mira qué cambia de verdad antes de fusionar:

```bash
gh pr diff
```

Si todo está bien y los checks están en verde:

```bash
gh pr merge --squash --delete-branch
git checkout main && git pull
```

Si el PR no cambia nada visible para los usuarios (por ejemplo, solo documentación), puedes evitar la exigencia del CHANGELOG con la etiqueta:

```bash
gh pr edit --add-label sin-changelog
```

## Parte 5: pull requests de Dependabot

Cada semana Dependabot abre **un solo PR** con las actualizaciones de las acciones de GitHub. Para revisarlo:

```bash
gh pr list --author "app/dependabot"
N=$(gh pr list --author "app/dependabot" --json number --jq '.[0].number')
gh pr view $N
gh pr checks $N
```

La variable `N` guarda el número del PR de Dependabot más reciente, así no tienes que copiarlo a mano. Reglas:

- **Todos los checks en verde:** lee las notas de versión del PR (sobre todo si hay saltos de versión mayor) y fusiona con `gh pr merge $N --squash --delete-branch`.
- **Algún check en rojo:** no fusiones. Pide que lo rehaga sobre `main` con `gh pr comment $N --body "@dependabot rebase"`. Si sigue en rojo, lee el motivo con `gh run view --log-failed` y pídele ayuda a Claude Code.
- **Nunca cambies a mano una acción a una etiqueta** (`@v4`): el CI las fija por SHA de commit, con la versión en un comentario. Solo Dependabot las actualiza.

## Parte 6: problemas frecuentes

| Qué ves | Qué significa y qué hacer |
|---|---|
| `command not found: gh` | Instala: `brew install gh` y luego `gh auth login` |
| `Upgrade to GitHub Pro or make this repository public` o `Secret scanning is not available` | Tu plan gratuito no permite esa función en repos privados. Si el repo no tiene nada confidencial (la plantilla no lo tiene), hazlo público y vuelve a ejecutar el script: `gh repo edit --visibility public --accept-visibility-change-consequences` y después `bash scripts/setup-github.sh`. Si debe seguir privado, la alternativa es un plan de pago de GitHub; sin él, el control recae en que revises tú cada PR antes de fusionar |
| `git push origin main` rechazado | Es lo esperado: `main` está protegida. Usa una rama y un PR (Parte 4) |
| El hook dice que no se puede hacer commit en `main` | Igual: crea antes una rama con `git checkout -b feat/lo-que-sea` |
| «Hay cambios de código pero CHANGELOG.md no se ha modificado» | Pide a Claude que añada la entrada en `## [Unreleased]`, o usa la etiqueta `sin-changelog` si no afecta a nadie |
| No puedes aprobar tu propio PR | El script deja 0 aprobaciones obligatorias para que trabajes solo. Si lo ejecutaste con `--aprobaciones 1`, vuelve a ejecutarlo sin esa opción |
| Semgrep falla | `gh run view --log-failed`: cada hallazgo indica archivo y línea. No se desactiva la regla: se corrige el código |
| Claude no puede editar `.github/workflows/` ni `settings.json` | Es intencionado: los controles no los toca el agente. Si hay que cambiarlos, los editas tú |
| Aviso «Node.js 20 is deprecated» en el CI | Solo es un aviso. Se resuelve cuando Dependabot actualice esas acciones |
| El hook Stop reintenta una y otra vez | Aplica el arreglo que pide `check.sh`. En una emergencia: `export CLAUDE_SKIP_STOP_CHECK=1` y vuelve a abrir `claude` |
| «Revisión de dependencias» siempre en gris | Normal en repos privados: exige GitHub Advanced Security. Si lo tienes, crea la variable de repo `ENABLE_DEPENDENCY_REVIEW` con el valor `true` (*Settings → Secrets and variables → Actions → Variables*) |
| `Deny rule Write(...) never matches` | Aviso de versiones anteriores de la plantilla. Ya corregido en v2.3: los ficheros de control se protegen solo con reglas `Edit`, que cubren también la escritura |
| `claude: command not found` | Falta la línea del `PATH`: `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc && source ~/.bashrc` (en macOS, `~/.zshrc`) |
| `\r: command not found` | El repo tiene saltos de línea de Windows: `git config --global core.autocrlf input` y vuelve a clonar el repo |
| Gitleaks pide licencia | Solo ocurre si el repo está en una organización. Ver el comentario en `.github/workflows/ci.yml` |

## Qué configura el script de GitHub

`bash scripts/setup-github.sh` se puede ejecutar todas las veces que quieras (es idempotente). Aplica esto en el repo en el que estés:

| Qué | Cómo queda | Dónde se ve en GitHub |
|---|---|---|
| Etiqueta `sin-changelog` | Creada | *Issues → Labels* |
| Permisos del token del workflow | Solo lectura, y las Actions no pueden aprobar PRs | *Settings → Actions → General → Workflow permissions* |
| Acciones fijadas por SHA | Obligatorio | *Settings → Actions → General* («Require actions to be pinned to a full-length commit SHA») |
| Acceso desde otros repos (solo privados) | *Not accessible* | *Settings → Actions → General → Access* |
| Dependabot alerts y security updates | Activados | *Settings → Advanced Security* |
| Secret scanning con push protection | Activado | *Settings → Advanced Security* (en repos privados exige un plan de pago) |
| Ruleset `proteger-main` | PR obligatorio, 5 checks obligatorios, sin force-push ni borrado de `main` | *Settings → Rules → Rulesets* |

Los 5 checks obligatorios son: `Calidad (lint, tipos, tests)`, `Documentación (formato Markdown)`, `CHANGELOG actualizado`, `Seguridad (Semgrep)` y `Secretos (Gitleaks)`. El de CHANGELOG cuenta como superado cuando se omite (etiqueta `sin-changelog` o PR de Dependabot).

Si algún paso falla por el plan de tu cuenta, el script lo avisa con la ruta exacta del ajuste en la web y continúa con el resto. Los nombres de menú de GitHub cambian de vez en cuando; si no encuentras uno, busca el ajuste por su nombre en *Settings*.

Opciones:

- `--template`: además marca el repo como plantilla (solo en el repo de la plantilla).
- `--aprobaciones N`: exige N aprobaciones y revisión de Code Owners en los PR. Útil en equipo. **Si trabajas solo, no la uses**: GitHub no deja aprobar tu propio PR y te bloquearías.

Una cosa más, que no se puede automatizar: **CodeQL**. Actívalo en cada app cuando ya tenga código (*Settings → Advanced Security → CodeQL analysis → Set up → Default*). En la plantilla no tiene nada que analizar.

## Cómo funciona

```text
/idea  ──►  Spec aprobada (docs/spec/)  ──►  /build
                  ▲                              │
                  │                              ▼
              /cambio            plan → tests → código → revisión → seguridad → docs
                                                 │
                                   scripts/check.sh en cada paso  ──►  CI de GitHub  ──►  tú haces el merge
```

| Pieza | Dónde | Qué hace |
|---|---|---|
| Reglas | `CLAUDE.md` | Flujo, reglas obligatorias, zonas sensibles, Definition of Done |
| Agentes | `.claude/agents/` | arquitecto, tester, desarrollador, revisor, seguridad, documentador |
| Comandos | `.claude/commands/` | `/idea`, `/build`, `/cambio` |
| Permisos y hooks | `.claude/settings.json`, `scripts/hooks/` | Bloquean comandos peligrosos y exigen que `check.sh` pase antes de terminar |
| Puerta de calidad | `scripts/check.sh` | Lint, tipos, tests y auditoría. Autodetecta Node, Python y PHP |
| CI | `.github/workflows/ci.yml` | `check.sh` + Semgrep (SAST) + Gitleaks (secretos) + revisión de dependencias |
| Configuración de GitHub | `scripts/setup-github.sh` | Protección de `main`, Actions y seguridad en un comando |
| Documentación | `docs/` (ver [el índice](README.md)) | Specs, catálogo de funcionalidades, arquitectura, runbook y ADR |
| Controles de documentación | `scripts/docs-check.sh`, `scripts/changelog-check.sh` | Enlaces, estructura de specs y catálogo, CHANGELOG obligatorio si cambia código |

## Documentación

Dos preguntas distintas, dos capas distintas:

| Pregunta | Capa | Dónde | Quién |
|---|---|---|---|
| ¿Qué hace la app **ahora**? | Catálogo de funcionalidades | `docs/funcionalidades/` | `documentador` |
| ¿Qué se decidió construir y por qué? | Specs (historial) | `docs/spec/` | `/idea`, `/cambio`; las aprueba una persona |
| ¿Cómo está construida? | Arquitectura y ADR | `docs/arquitectura.md`, `docs/adr/` | `arquitecto` propone, `documentador` mantiene |
| ¿Cómo se despliega y se recupera? | Runbook | `docs/runbook.md` | `documentador` |
| ¿Qué contrato tiene esta función o endpoint? | Docstrings en el código | El propio código | `desarrollador`, en el mismo commit |
| ¿Qué clases, funciones y endpoints existen? | Referencia de API **generada** | CI (TypeDoc, Sphinx/mkdocs, phpDocumentor…) | Nadie a mano |

Qué se comprueba solo y qué no:

- **Automático:** enlaces rotos, estructura de specs y catálogo, que toda spec `implementada` esté en el catálogo, docstrings públicos en Python (ruff), formato Markdown, CHANGELOG si cambia código, y la generación de la referencia si defines `docs:build`.
- **Lo hacen el revisor y tú:** que el contenido sea **correcto**. Ninguna herramienta lo verifica. El `revisor` compara los `.md` con el código y tú lo confirmas en el PR.
- **Referencia de API:** configura en tu proyecto un script `docs:check` / `docs:build` (Node o PHP) o `mkdocs.yml` / `docs/conf.py` (Python), y `check.sh` y el CI lo ejecutarán. Para docstrings en JS/TS o PHP añade `eslint-plugin-jsdoc` o `phpcs` y enlázalos desde `docs:check`.

## Qué controla cada capa

| Riesgo | Control |
|---|---|
| Código sin requisitos claros | No hay `/build` sin spec `aprobada` |
| El agente valida su propio trabajo | Roles separados; el revisor y seguridad no escriben código |
| Tests que se "arreglan" para pasar | Prohibido modificar tests sin pasar por el tester o la spec |
| Comandos destructivos | `permissions.deny` + `guard.sh` |
| Secretos | Lectura de `.env` bloqueada, Gitleaks y Semgrep en CI |
| Paquetes inventados o maliciosos | Instalar dependencias pide confirmación; se verifican antes; revisión de dependencias en CI |
| Cadena de suministro del CI | Acciones de GitHub fijadas por SHA de commit y Dependabot con periodo de espera (cooldown) |
| El agente desactiva sus propios controles | Edición de `settings.json`, hooks, scripts de comprobación, `setup-github.sh` y workflows denegada (solo `check.local.sh` es editable) |
| Cambios a `main` sin revisar | Ruleset `proteger-main` (PR y checks obligatorios) + merge solo por humano |
| Documentación desactualizada o rota | `docs-check.sh`, CHANGELOG obligatorio en el CI, revisión de la doc por el `revisor`, docstrings exigidos |

## Personalización

- **Modelo por agente:** campo `model` en cada fichero de `.claude/agents/` (`opus`, `sonnet`, `haiku`). Por defecto: opus para arquitecto, revisor y seguridad; sonnet para tester, desarrollador y documentador. El documentador mantiene el catálogo y la arquitectura, que son la fuente de verdad del producto, por eso no usa el modelo más barato; puedes bajarlo a haiku si tras probarlo la revisión no detecta errores. Ajusta según resultados y coste.
- **Más comprobaciones:** crea `scripts/check.local.sh` (se ejecuta al final de `check.sh`).
- **Otro stack:** añade un bloque en `scripts/check.sh` y el job correspondiente en `ci.yml`.
- **Saltar el hook Stop** en una sesión: `export CLAUDE_SKIP_STOP_CHECK=1`.

## Límites que conviene conocer

- Esta plantilla funciona con Claude Code (modelos de Claude). Mezclar proveedores requiere un gateway u orquestador externo; el diseño (spec, tests, `check.sh`, CI) está pensado para que ese salto no obligue a reescribirlo.
- Los subagentes no pueden lanzar otros subagentes: el orquestador es siempre la sesión principal.
- El hook Stop reintenta una vez por parada para evitar bucles. **La puerta definitiva es el CI.**
- `guard.sh` es una red de seguridad basada en patrones, no un sandbox. Para trabajo delicado, ejecuta Claude Code en un entorno aislado y con credenciales de corto alcance.
- Los hooks son scripts bash: en Windows necesitas Git Bash o WSL.
- Los agentes reducen el trabajo, no la responsabilidad: las zonas sensibles y el merge los decide una persona.
- En repos privados con cuenta gratuita, GitHub limita la protección de ramas y algunas funciones de seguridad. El script te lo indica; sin ellas, el control recae en tu revisión de cada PR.
