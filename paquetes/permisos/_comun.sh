# shellcheck shell=bash
# Funciones comunes de las misiones de permisos especiales.

# foto_modos CARPETA: permisos en octal y ruta de todo lo que contiene.
foto_modos() {
  local f
  find "$1" | LC_ALL=C sort | while IFS= read -r f; do printf '%s %s\n' "$(modo "$f")" "$f"; done
}
# con_modo MODO ARCHIVO...: crea los archivos con esos permisos.
con_modo() {
  local m=$1
  shift
  touch "$@" && chmod "$m" "$@"
}
tiene_modo() { # RUTA MODO
  [[ -e $1 ]] || { mal "No encuentro $1. Usa \"reiniciar\"."; return 1; }
  [[ $(modo "$1") == "$2" ]] || { mal "$1 tiene $(modo "$1") y debería tener $2."; return 1; }
}
