#!/usr/bin/env bash
# Hook PreToolUse (Bash) de Claude Code.
# Bloquea comandos peligrosos antes de ejecutarlos. Código de salida 2 = bloquear y avisar a Claude.
# Es una red de seguridad: no sustituye a la revisión humana ni a las protecciones de GitHub.

input="$(cat)"

if command -v jq >/dev/null 2>&1; then
  cmd="$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)"
else
  cmd="$input"
fi
[ -z "$cmd" ] && exit 0

block() {
  echo "BLOQUEADO por scripts/hooks/guard.sh: $1" >&2
  echo "No intentes saltarte este control. Si de verdad es necesario, explícaselo al usuario para que lo decida y lo ejecute él." >&2
  exit 2
}

m() { printf '%s' "$cmd" | grep -Eq -e "$1"; }

# Los .env de ejemplo sí se pueden leer
cmd_sin_ejemplos="$(printf '%s' "$cmd" | sed 's/\.env\.example//g; s/\.env\.sample//g')"
me() { printf '%s' "$cmd_sin_ejemplos" | grep -Eq -e "$1"; }

m '(^|[;&|"[:space:]])sudo[[:space:]]'                                   && block "uso de sudo"
m 'rm[[:space:]]+(-[a-zA-Z]+[[:space:]]+)*(/|~|\$HOME|\.{1,2}|\*)([[:space:]"]|$)' && block "borrado recursivo de una ruta peligrosa"
m '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z|da)?sh'       && block "descarga y ejecución directa de un script remoto"
m 'chmod[[:space:]]+(-R[[:space:]]+)?777'                               && block "permisos 777"
m '--no-verify'                                                         && block "saltarse hooks de git (--no-verify)"
m 'git[[:space:]]+(reset[[:space:]]+--hard|clean[[:space:]]+-[a-zA-Z]*f)' && block "operación git destructiva (reset --hard / clean -f)"
m 'git[[:space:]]+push.*(--force|--force-with-lease|[[:space:]]-f([[:space:]]|$))' && block "push forzado"
m 'gh[[:space:]]+pr[[:space:]]+merge[^|;&]*--admin'                       && block "merge con --admin (se salta las protecciones de la rama)"
m 'gh[[:space:]]+(repo[[:space:]]+delete|auth[[:space:]]+token|secret)([[:space:]]|$)' && block "comando de gh que borra el repo o expone credenciales"
me '(^|[[:space:]/"'"'"'])\.env([[:space:]"'"'"';|&]|$|\.)'             && block "acceso a ficheros .env (pueden contener secretos)"
m '(^|[;&|"[:space:]])(printenv|env)[[:space:]]*($|[;&|"])'               && block "volcado de variables de entorno (pueden contener secretos)"

# Ramas protegidas: nada de commit, merge, rebase ni push directo sobre main/master
rama="$(git symbolic-ref --short -q HEAD 2>/dev/null || git rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
if m 'git[[:space:]]+(commit|merge|rebase|cherry-pick)'; then
  case "$rama" in
    main|master|develop) block "operación de escritura de git sobre la rama protegida '$rama'. Crea una rama feat/<spec>-<slug> primero" ;;
  esac
fi
if m 'git[[:space:]]+push'; then
  case "$rama" in
    main|master|develop) block "push desde la rama protegida '$rama'" ;;
  esac
  m 'git[[:space:]]+push[^|;&]*[[:space:]:](main|master|develop)([[:space:]]|$)' && block "push directo a main/master/develop"
fi

exit 0
