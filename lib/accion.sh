#!/usr/bin/env bash
# Ejecuta una orden del juego (mision, pista, comprobar...) desde la partida.
# shellcheck source=/dev/null
source "$GB_RAIZ/lib/comun.sh"
# shellcheck source=/dev/null
source "$GB_RAIZ/juegos/$GB_JUEGO.sh"
cd "$GB_DIR" || exit 1
accion=$1
shift
"accion_$accion" "$@"
