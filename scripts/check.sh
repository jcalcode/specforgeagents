#!/usr/bin/env bash
# Puerta de calidad única del proyecto.
# La usan los agentes, el hook Stop de Claude Code y el CI de GitHub: así todos miden lo mismo.
#
# Autodetecta el stack (Node, Python, PHP) y ejecuta lint, tipos, tests, documentación y auditoría
# de dependencias. Para añadir o cambiar comprobaciones, crea scripts/check.local.sh
# (se ejecuta al final si existe).
#
# Documentación:
#   - Siempre: scripts/docs-check.sh (enlaces, specs, catálogo de funcionalidades).
#   - Python: docstrings públicos con ruff (D101-D103); `mkdocs build --strict` si hay mkdocs.yml;
#             `sphinx-build -W` si hay docs/conf.py.
#   - Node / PHP: ejecuta los scripts `docs:check` y `docs:build` si los defines (p. ej. TypeDoc,
#                 eslint-plugin-jsdoc, phpDocumentor).
#
# Variables:
#   CHECK_STRICT=1   si falta una herramienta necesaria, falla en vez de avisar (lo activa el CI)
#   CHECK_OFFLINE=1  omite las auditorías de dependencias que necesitan red

set -uo pipefail
cd "$(dirname "$0")/.."

fail=0
stack=0

has() { command -v "$1" >/dev/null 2>&1; }

step() {
  local name="$1"; shift
  echo "▶ $name"
  if "$@"; then
    echo "  ✔ $name"
  else
    echo "  ✘ $name FALLÓ"
    fail=1
  fi
}

need() {
  if has "$1"; then return 0; fi
  if [ "${CHECK_STRICT:-0}" = "1" ]; then
    echo "  ✘ Falta la herramienta '$1' (modo estricto)"
    fail=1
  else
    echo "  ⚠ Falta '$1': comprobación omitida"
  fi
  return 1
}

# ---------- Documentación (siempre) ----------
step "documentación: enlaces y estructura" bash scripts/docs-check.sh
step "tamaño de la rama (máx. 5 commits)" bash scripts/branch-check.sh

# ---------- Node ----------
if [ -f package.json ]; then
  stack=1
  echo "== Stack detectado: Node =="
  if need npm; then
    if [ ! -d node_modules ]; then
      if [ -f package-lock.json ]; then step "npm ci" npm ci; else step "npm install" npm install; fi
    fi
    for s in lint typecheck test docs:check docs:build; do
      if grep -Eq "\"$s\"[[:space:]]*:" package.json; then
        step "npm run $s" npm run "$s" --silent
      fi
    done
    if [ "${CHECK_OFFLINE:-0}" != "1" ]; then
      step "npm audit (nivel alto)" npm audit --audit-level=high --omit=dev
    fi
  fi
fi

# ---------- Python ----------
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  stack=1
  echo "== Stack detectado: Python =="
  if need ruff; then
    step "ruff check" ruff check .
    step "docstrings públicos (ruff D101-D103)" ruff check --select D101,D102,D103 \
      --extend-exclude tests --extend-exclude test --extend-exclude '**/test_*.py' --extend-exclude '**/conftest.py' .
  fi
  if [ -f mypy.ini ] || grep -qs "^\[tool\.mypy\]" pyproject.toml; then
    if need mypy; then step "mypy" mypy .; fi
  fi
  if [ -d tests ] || [ -d test ] || [ -n "$(find . -name 'test_*.py' -not -path './node_modules/*' -not -path './.venv/*' -print -quit 2>/dev/null)" ]; then
    if need pytest; then step "pytest" pytest -q; fi
  fi
  if [ -f mkdocs.yml ]; then
    if need mkdocs; then step "mkdocs build --strict" mkdocs build --strict --quiet; fi
  fi
  if [ -f docs/conf.py ]; then
    if need sphinx-build; then step "sphinx-build -W" sphinx-build -W -b html -q docs /tmp/sphinx-out; fi
  fi
  if [ "${CHECK_OFFLINE:-0}" != "1" ] && [ -f requirements.txt ]; then
    if need pip-audit; then step "pip-audit" pip-audit -r requirements.txt; fi
  fi
fi

# ---------- PHP ----------
if [ -f composer.json ]; then
  stack=1
  echo "== Stack detectado: PHP =="
  if need composer; then
    step "composer validate" composer validate --no-check-publish --no-interaction
    for s in lint analyse test docs:check docs:build; do
      if grep -Eq "\"$s\"[[:space:]]*:" composer.json; then
        step "composer run $s" composer run-script "$s" --no-interaction
      fi
    done
    if [ "${CHECK_OFFLINE:-0}" != "1" ]; then
      step "composer audit" composer audit --no-interaction
    fi
  fi
fi

# ---------- Secretos (si gitleaks está instalado) ----------
if has gitleaks; then
  step "gitleaks (secretos)" gitleaks detect --no-git --source . --redact --no-banner
fi

# ---------- Comprobaciones propias del proyecto ----------
if [ -f scripts/check.local.sh ]; then
  step "check.local.sh" bash scripts/check.local.sh
fi

echo
if [ "$stack" = "0" ]; then
  echo "⚠ No se detectó ningún stack: solo se han ejecutado las comprobaciones de documentación."
fi
if [ "$fail" != "0" ]; then
  echo "✘ RESULTADO: hay comprobaciones fallidas"
  exit 1
fi
echo "✔ RESULTADO: todo correcto"
exit 0
