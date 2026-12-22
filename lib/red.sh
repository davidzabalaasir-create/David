# shellcheck shell=bash disable=SC2034
# Servidores locales de las misiones de red y de la segunda aventura.

disponible_red() {
  command -v python3 > /dev/null && command -v curl > /dev/null &&
    { command -v ss > /dev/null || command -v lsof > /dev/null; }
}

# arrancar_servidor NOMBRE [PUERTO]: necesita red.NOMBRE.json; deja el puerto en PUERTO.
arrancar_servidor() {
  local base=$GB_ESTADO/red.$1 i
  rm -f "$base.puerto"
  lanzar_orden python3 -I "$GB_RAIZ/lib/servidor.py" "$1" "$base" "${2:-0}"
  for ((i = 0; i < 100; i++)); do
    if [[ -s $base.puerto ]]; then
      PUERTO=$(< "$base.puerto")
      return 0
    fi
    sleep 0.1
  done
  mal "El servidor $1 no ha arrancado."
  return 1
}

# servir NOMBRE [RUTAS_JSON] [PÁGINAS_JSON]: lo configura y lo arranca.
servir() {
  RED_CLAVE=k$RANDOM$RANDOM RED_FICHA=$RANDOM$RANDOM RED_CODIGO=C$RANDOM
  printf '{"clave": "%s", "ficha": "%s", "codigo": "%s", "rutas": {%s}, "paginas": {%s}}\n' \
    "$RED_CLAVE" "$RED_FICHA" "$RED_CODIGO" "${2:-}" "${3:-}" > "$GB_ESTADO/red.$1.json"
  arrancar_servidor "$1"
}
