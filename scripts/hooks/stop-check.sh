#!/usr/bin/env bash
# Hook Stop de Claude Code.
# Cuando Claude va a dar por terminada una respuesta:
#   - si hay cambios de código sin verificar, ejecuta scripts/check.sh (calidad + documentación);
#   - si solo hay cambios de documentación, ejecuta scripts/docs-check.sh.
# Si falla (salida 2), Claude no puede terminar y recibe el error para corregirlo.
#
# Límites conocidos:
# - Reintenta una sola vez por parada (evita bucles infinitos). El CI es la puerta definitiva.
# - Para saltarlo en una sesión concreta: export CLAUDE_SKIP_STOP_CHECK=1

input="$(cat)"

[ "${CLAUDE_SKIP_STOP_CHECK:-0}" = "1" ] && exit 0

# Evitar bucles: si ya estamos en una continuación provocada por este hook, no insistir
if printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-$(dirname "$0")/../..}" 2>/dev/null || exit 0

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0
todos="$(git status --porcelain 2>/dev/null | sed 's/^...//' || true)"
[ -z "$todos" ] && exit 0

codigo="$(printf '%s\n' "$todos" | grep -Ev '^(docs/|.*\.md$)' || true)"

if [ -n "$codigo" ]; then
  comando="scripts/check.sh"
  titulo="Las comprobaciones de calidad (scripts/check.sh) han fallado."
else
  comando="scripts/docs-check.sh"
  titulo="Las comprobaciones de documentación (scripts/docs-check.sh) han fallado."
fi

if salida="$(bash "$comando" 2>&1)"; then
  exit 0
fi

{
  echo "$titulo Corrígelo antes de terminar:"
  echo
  printf '%s\n' "$salida" | tail -n 60
} >&2
exit 2
