#!/usr/bin/env bash
# Comprueba que la rama actual no supera BRANCH_MAX_COMMITS commits (5 por defecto) respecto a su rama base.
# Es el límite de tamaño de rama del flujo: si el trabajo es más grande, se divide en subramas.
#
# Uso:
#   bash scripts/branch-check.sh                                   # base: origin/develop (o origin/main si no existe)
#   BASE=origin/feat/spec-001-login bash scripts/branch-check.sh   # subrama: su base es la rama de la funcionalidad
#   BRANCH_MAX_COMMITS=8 bash scripts/branch-check.sh              # otro límite
# En el CI la base es la del PR y lo comprueba el job "Tamaño de la rama"; dentro de check.sh se omite allí.

set -u
cd "$(git rev-parse --show-toplevel 2>/dev/null)" || { echo "✘ No es un repositorio git." >&2; exit 1; }

max="${BRANCH_MAX_COMMITS:-5}"
case "$max" in ''|*[!0-9]*) echo "✘ BRANCH_MAX_COMMITS debe ser un número." >&2; exit 2 ;; esac

if [ -n "${GITHUB_ACTIONS:-}" ] && [ -z "${BASE:-}" ]; then
  echo "✔ (CI) el tamaño de la rama lo comprueba el job dedicado."
  exit 0
fi

rama="$(git symbolic-ref --short -q HEAD || true)"
case "$rama" in
  main|master|develop) echo "✔ '$rama' es una rama de integración: no aplica el límite."; exit 0 ;;
esac

base="${BASE:-}"
if [ -z "$base" ]; then
  for c in origin/develop origin/main origin/master develop main master; do
    if git rev-parse --verify --quiet "$c" >/dev/null; then base="$c"; break; fi
  done
fi
if [ -z "$base" ] || ! git rev-parse --verify --quiet "$base" >/dev/null; then
  echo "⚠ No se encontró la rama base (${base:-ninguna}); se omite el límite de commits."
  exit 0
fi

n="$(git rev-list --count --no-merges "$base..HEAD")"
if [ "$n" -gt "$max" ]; then
  echo "✘ La rama tiene $n commits respecto a $base (máximo $max)." >&2
  echo "  Divide el trabajo en subramas (feat/<spec>-<slug>-<bloque>) o agrupa los commits antes del PR." >&2
  exit 1
fi
echo "✔ La rama tiene $n commit(s) respecto a $base (máximo $max)."
