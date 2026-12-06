#!/usr/bin/env bash
# Falla si el PR cambia código pero no toca CHANGELOG.md.
# Uso: bash scripts/changelog-check.sh [rama-base]    (por defecto: origin/main)
#
# Se ignoran los cambios que solo afectan a documentación, tooling y configuración
# (docs/, .github/, .claude/, scripts/, *.md, .gitignore, .env.example).
# En el CI se puede saltar con la etiqueta `sin-changelog` del PR.

set -uo pipefail
cd "$(dirname "$0")/.."

base="${1:-origin/main}"

if ! git rev-parse --verify -q "$base" >/dev/null; then
  echo "No se encuentra la rama base '$base'. Comprueba el nombre o haz fetch." >&2
  exit 2
fi

cambiados="$(git diff --name-only "$base"...HEAD)"
codigo="$(printf '%s\n' "$cambiados" | grep -Ev '^(docs/|\.github/|\.claude/|scripts/|.*\.md$|\.gitignore$|\.env\.example$|LICENSE.*)' | grep -v '^$' || true)"

if [ -z "$codigo" ]; then
  echo "✔ Sin cambios de código: no se exige CHANGELOG."
  exit 0
fi

if printf '%s\n' "$cambiados" | grep -qx 'CHANGELOG.md'; then
  echo "✔ CHANGELOG.md actualizado."
  exit 0
fi

echo "✘ Hay cambios de código pero CHANGELOG.md no se ha modificado. Ficheros de código cambiados:" >&2
printf '%s\n' "$codigo" | head -n 20 | sed 's/^/    /' >&2
echo "  Añade una entrada en la sección Unreleased (o usa la etiqueta 'sin-changelog' si no afecta a nadie)." >&2
exit 1
