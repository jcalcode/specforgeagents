#!/usr/bin/env bash
# Comprobaciones de estructura de la documentación (sin dependencias externas).
#
# Qué comprueba:
#   1. Que los enlaces relativos de todos los .md apuntan a ficheros que existen.
#   2. Que cada spec (docs/spec/SPEC-NNN-*.md) tiene `id` y `estado` válidos y el id coincide con el nombre.
#   3. Que cada funcionalidad (docs/funcionalidades/*.md) tiene `estado` y `specs` válidos y que esas specs existen.
#   4. Que toda spec `implementada` está referenciada por alguna funcionalidad (o declara `catalogo: no-aplica`).
#   5. Que toda spec y funcionalidad está enlazada en docs/README.md.
#
# Qué NO comprueba: que el contenido sea correcto. Eso lo revisan el revisor y una persona.

set -uo pipefail
cd "$(dirname "$0")/.."

fail=0
err() { echo "  ✘ $1"; fail=1; }

# Valor de una clave del encabezado (frontmatter) de un fichero Markdown
fm_value() {
  awk -v k="$2" '
    NR==1 && $0!="---" { exit }
    NR>1 && $0=="---"  { exit }
    NR>1 && index($0, k ":")==1 {
      sub("^" k ":[ \t]*", "", $0); sub("[ \t]*#.*$", "", $0); sub("[ \t]+$", "", $0); print; exit
    }' "$1"
}

# ---------- 1. Enlaces relativos ----------
echo "▶ Enlaces relativos en Markdown"
while IFS= read -r f; do
  dir="$(dirname "$f")"
  # quita bloques de código y código en línea para no dar falsos positivos
  enlaces="$(awk '/^(```|~~~)/{c=!c; next} !c' "$f" | sed 's/`[^`]*`//g' \
             | grep -oE '\]\([^)[:space:]]+\)' | sed 's/^](//; s/)$//')"
  [ -z "$enlaces" ] && continue
  while IFS= read -r link; do
    case "$link" in http*|mailto:*|\#*|/*) continue ;; esac
    ruta="${link%%#*}"
    [ -z "$ruta" ] && continue
    [ -e "$dir/$ruta" ] || err "$f: enlace roto -> $link"
  done <<< "$enlaces"
done < <(find . -type f -name '*.md' \
           -not -path './.git/*' -not -path './node_modules/*' -not -path './vendor/*' \
           -not -path './.venv/*' -not -path './venv/*' -not -name '_plantilla.md' | sort)

# ---------- Índice ----------
if [ ! -f docs/README.md ]; then
  err "falta docs/README.md (índice de la documentación)"
fi
indexado() { [ -f docs/README.md ] && grep -qF "$1" docs/README.md; }

# ---------- 2. Specs ----------
echo "▶ Estructura de las specs"
for f in docs/spec/SPEC-[0-9]*.md; do
  [ -e "$f" ] || continue
  base="$(basename "$f")"
  id="$(fm_value "$f" id)"
  estado="$(fm_value "$f" estado)"
  [ -z "$id" ] && err "$f: falta 'id' en el encabezado"
  case "$estado" in
    borrador|aprobada|implementada|obsoleta) ;;
    *) err "$f: 'estado' no válido ('$estado'). Usa borrador, aprobada, implementada u obsoleta" ;;
  esac
  case "$base" in
    "$id".md|"$id"-*.md) ;;
    *) err "$f: el id '$id' no coincide con el nombre del fichero" ;;
  esac
  indexado "$base" || err "$f: no está enlazada en docs/README.md"
done

# ---------- 3. Funcionalidades ----------
echo "▶ Estructura del catálogo de funcionalidades"
todas_specs_de_catalogo=""
for f in docs/funcionalidades/*.md; do
  [ -e "$f" ] || continue
  base="$(basename "$f")"
  [ "$base" = "_plantilla.md" ] && continue
  estado="$(fm_value "$f" estado)"
  specs="$(fm_value "$f" specs)"
  case "$estado" in
    en-desarrollo|activa|retirada) ;;
    *) err "$f: 'estado' no válido ('$estado'). Usa en-desarrollo, activa o retirada" ;;
  esac
  ids="$(printf '%s' "$specs" | grep -oE 'SPEC-[0-9]+' || true)"
  if [ -z "$ids" ]; then
    err "$f: 'specs' vacío. Indica las specs que definen esta funcionalidad (p. ej. specs: [SPEC-001])"
  else
    for sid in $ids; do
      if ! compgen -G "docs/spec/$sid-*.md" >/dev/null && [ ! -e "docs/spec/$sid.md" ]; then
        err "$f: referencia a $sid, que no existe en docs/spec/"
      fi
    done
    todas_specs_de_catalogo="$todas_specs_de_catalogo $ids"
  fi
  indexado "$base" || err "$f: no está enlazada en docs/README.md"
done

# ---------- 4. Specs implementadas deben estar en el catálogo ----------
echo "▶ Specs implementadas documentadas en el catálogo"
for f in docs/spec/SPEC-[0-9]*.md; do
  [ -e "$f" ] || continue
  [ "$(fm_value "$f" estado)" = "implementada" ] || continue
  [ "$(fm_value "$f" catalogo)" = "no-aplica" ] && continue
  id="$(fm_value "$f" id)"
  if ! printf '%s\n' $todas_specs_de_catalogo | grep -qE "^$id$"; then
    err "$f: está implementada pero ninguna funcionalidad de docs/funcionalidades/ la referencia en 'specs:' (o añade 'catalogo: no-aplica' si no cambia nada visible)"
  fi
done

echo
if [ "$fail" != "0" ]; then
  echo "✘ Documentación: hay problemas de estructura"
  exit 1
fi
echo "✔ Documentación: estructura correcta"
exit 0
