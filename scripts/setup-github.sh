#!/usr/bin/env bash
# Configura en GitHub lo que NO viaja en los archivos del repositorio:
# etiqueta, ajustes de Actions, alertas de seguridad y protección de la rama main.
#
# Uso (desde la carpeta del repo, con `gh` instalado y sesión iniciada):
#   bash scripts/setup-github.sh                 # repo de una app (crea develop y protege main y develop)
#   bash scripts/setup-github.sh --sin-develop   # flujo con solo main
#   bash scripts/setup-github.sh --template      # además, marca el repo como plantilla
#   bash scripts/setup-github.sh --aprobaciones 1  # exige 1 aprobación en los PR (equipos; solo, déjalo en 0)
#   bash scripts/setup-github.sh usuario/repo    # otro repo distinto al de la carpeta actual
#
# Es idempotente: puedes ejecutarlo varias veces. Si tu plan de GitHub no permite alguno de los
# pasos, lo indica con la ruta exacta del ajuste en la web y sigue con los demás.

set -uo pipefail

TEMPLATE=0
DEVELOP=1
APROBACIONES=0
REPO=""

while [ $# -gt 0 ]; do
  case "$1" in
    --template) TEMPLATE=1; DEVELOP=0 ;;
    --sin-develop) DEVELOP=0 ;;
    --aprobaciones)
      shift
      APROBACIONES="${1:-}"
      case "$APROBACIONES" in
        ''|*[!0-9]*) echo "✘ --aprobaciones necesita un número (0, 1, 2…)." >&2; exit 2 ;;
      esac
      ;;
    -h|--help) sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    -*) echo "✘ Opción desconocida: $1 (usa --help)" >&2; exit 2 ;;
    *) REPO="$1" ;;
  esac
  shift
done

if ! command -v gh >/dev/null 2>&1; then
  echo "✘ No se encuentra 'gh'. En macOS: brew install gh   (después: gh auth login)" >&2
  exit 2
fi
if ! gh auth status >/dev/null 2>&1; then
  echo "✘ 'gh' no tiene sesión iniciada. Ejecuta: gh auth login" >&2
  exit 2
fi

if [ -z "$REPO" ]; then
  REPO="$(gh repo view --json nameWithOwner --jq .nameWithOwner 2>/dev/null || true)"
fi
if [ -z "$REPO" ]; then
  echo "✘ No se pudo determinar el repositorio. Ejecútalo dentro de la carpeta del repo o pasa usuario/repo." >&2
  exit 2
fi

VIS="$(gh repo view "$REPO" --json visibility --jq .visibility 2>/dev/null || echo "DESCONOCIDA")"
echo "Configurando $REPO ($VIS)"
echo

PENDIENTES=""

# paso "descripción" "dónde hacerlo a mano" comando...
paso() {
  local desc="$1" manual="$2" salida
  shift 2
  if salida="$("$@" 2>&1)"; then
    echo "  ✔ $desc"
  else
    echo "  ✘ $desc"
    echo "      $(printf '%s' "$salida" | tr '\n' ' ' | cut -c1-220)"
    case "$salida" in
      *403*|*422*|*"Upgrade"*|*"Advanced Security"*|*"not available"*)
        echo "      → Probablemente tu plan o el tipo de repo (privado) no lo permite." ;;
    esac
    PENDIENTES="${PENDIENTES}  - ${desc}: ${manual}"$'\n'
  fi
}

# --- 1. Etiqueta para PR que no necesitan CHANGELOG ---
echo "1. Etiqueta"
paso "Etiqueta 'sin-changelog'" "Issues → Labels → New label → nombre: sin-changelog" \
  gh label create sin-changelog --repo "$REPO" --color BFD4F2 --force \
    --description "PR sin cambios visibles: omite el check de CHANGELOG"

# --- 2. GitHub Actions ---
echo "2. GitHub Actions"
paso "Token del workflow en solo lectura y sin aprobar PR" \
  "Settings → Actions → General → Workflow permissions: 'Read repository contents and packages permissions' y desmarcar 'Allow GitHub Actions to create and approve pull requests'" \
  gh api -X PUT "repos/$REPO/actions/permissions/workflow" \
    -f default_workflow_permissions=read -F can_approve_pull_request_reviews=false

ALLOWED="$(gh api "repos/$REPO/actions/permissions" --jq .allowed_actions 2>/dev/null || true)"
[ -n "$ALLOWED" ] || ALLOWED="all"
paso "Exigir acciones fijadas por SHA de commit" \
  "Settings → Actions → General → marcar 'Require actions to be pinned to a full-length commit SHA'" \
  gh api -X PUT "repos/$REPO/actions/permissions" \
    -F enabled=true -f allowed_actions="$ALLOWED" -F sha_pinning_required=true

if [ "$VIS" = "PRIVATE" ]; then
  paso "Sin acceso a las acciones desde otros repos" \
    "Settings → Actions → General → Access: 'Not accessible'" \
    gh api -X PUT "repos/$REPO/actions/permissions/access" -f access_level=none
fi

# --- 3. Seguridad ---
echo "3. Seguridad"
paso "Dependabot alerts (y dependency graph)" \
  "Settings → Advanced Security → Dependabot alerts → Enable" \
  gh api -X PUT "repos/$REPO/vulnerability-alerts"
paso "Dependabot security updates" \
  "Settings → Advanced Security → Dependabot security updates → Enable" \
  gh api -X PUT "repos/$REPO/automated-security-fixes"
paso "Secret scanning y push protection" \
  "Settings → Advanced Security → Secret Protection → Enable (en repos privados exige plan de pago; Gitleaks del CI cubre parte)" \
  gh api -X PATCH "repos/$REPO" \
    -f 'security_and_analysis[secret_scanning][status]=enabled' \
    -f 'security_and_analysis[secret_scanning_push_protection][status]=enabled'

# --- 4. Ramas (develop) y protección (ruleset) ---
echo "4. Ramas y protección"
PRINCIPAL="$(gh repo view "$REPO" --json defaultBranchRef --jq .defaultBranchRef.name 2>/dev/null || echo main)"
[ "$PRINCIPAL" = "develop" ] && PRINCIPAL="main"

# shellcheck disable=SC2329  # se invoca a través de paso()
crear_develop() {
  gh api "repos/$REPO/branches/develop" >/dev/null 2>&1 && return 0
  local sha
  sha="$(gh api "repos/$REPO/git/ref/heads/$PRINCIPAL" --jq .object.sha)" || return 1
  gh api -X POST "repos/$REPO/git/refs" -f ref=refs/heads/develop -f sha="$sha"
}

if [ "$DEVELOP" -eq 1 ]; then
  paso "Rama 'develop' creada" "git push origin $PRINCIPAL:develop" crear_develop
  paso "'develop' como rama por defecto" "Settings → General → Default branch → develop" \
    gh repo edit "$REPO" --default-branch develop
  REFS="\"~DEFAULT_BRANCH\", \"refs/heads/$PRINCIPAL\""
else
  REFS="\"~DEFAULT_BRANCH\""
fi
if [ "$APROBACIONES" -gt 0 ]; then CODE_OWNERS=true; else CODE_OWNERS=false; fi

# shellcheck disable=SC2329  # se invoca a través de aplicar_ruleset
ruleset_json() {
  cat <<EOF
{
  "name": "proteger-main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": [$REFS], "exclude": [] } },
  "bypass_actors": [],
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": $APROBACIONES,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": $CODE_OWNERS,
        "require_last_push_approval": false,
        "required_review_thread_resolution": false } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [
          { "context": "Calidad (lint, tipos, tests)" },
          { "context": "Documentación (formato Markdown)" },
          { "context": "CHANGELOG actualizado" },
          { "context": "Seguridad (Semgrep)" },
          { "context": "Secretos (Gitleaks)" },
          { "context": "Tamaño de la rama (máx. 5 commits)" } ] } }
  ]
}
EOF
}

# shellcheck disable=SC2329  # se invoca a través de paso()
aplicar_ruleset() {
  local id
  id="$(gh api "repos/$REPO/rulesets" --jq '.[] | select(.name=="proteger-main") | .id' 2>/dev/null | head -n 1)"
  # Si el listado falló (p. ej. plan sin rulesets), gh imprime el error como texto: solo vale un id numérico.
  case "$id" in ''|*[!0-9]*) id="" ;; esac
  if [ -n "$id" ]; then
    ruleset_json | gh api -X PUT "repos/$REPO/rulesets/$id" --input -
  else
    ruleset_json | gh api -X POST "repos/$REPO/rulesets" --input -
  fi
}

paso "Ruleset 'proteger-main' (PR obligatorio, checks del CI, sin force-push ni borrado)" \
  "Settings → Rules → Rulesets → New branch ruleset: nombre proteger-main, Target: Default branch, marcar 'Restrict deletions', 'Block force pushes', 'Require a pull request before merging' y 'Require status checks to pass' (añade: Calidad (lint, tipos, tests), Documentación (formato Markdown), CHANGELOG actualizado, Seguridad (Semgrep), Secretos (Gitleaks), Tamaño de la rama (máx. 5 commits))" \
  aplicar_ruleset

# --- 5. Plantilla (opcional) ---
if [ "$TEMPLATE" -eq 1 ]; then
  echo "5. Plantilla"
  paso "Marcar el repo como plantilla" \
    "Settings → General → marcar 'Template repository'" \
    gh repo edit "$REPO" --template
fi

# --- Resumen ---
echo
if [ -z "$PENDIENTES" ]; then
  echo "✔ Todo configurado en $REPO."
  if [ "$DEVELOP" -eq 1 ]; then
    echo "  Rama de trabajo: git fetch origin && git switch develop   (las ramas feat/... salen de develop)."
  fi
  echo "  Comprueba: git push origin main  (con commits nuevos, debe ser rechazado; tus cambios entran por pull request)."
  exit 0
fi

echo "⚠ Quedaron pasos sin aplicar. Hazlos a mano en https://github.com/$REPO/settings :"
printf '%s' "$PENDIENTES"
echo
echo "  Si el motivo es el plan (repo privado en cuenta gratuita), tienes dos salidas:"
echo "    a) hacer público el repo (si no contiene nada confidencial), o"
echo "    b) seguir sin esa protección y revisar tú cada PR antes de fusionar."
exit 1
