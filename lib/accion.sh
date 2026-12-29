#!/usr/bin/env bash
# Ejecuta una orden del juego (mision, pista, comprobar...) desde la partida.
# shellcheck source=/dev/null
source "$GB_RAIZ/lib/comun.sh"
# shellcheck source=/dev/null
source "$GB_RAIZ/juegos/$GB_JUEGO.sh"
cd "$GB_DIR" || exit 1
accion=$1
shift
if [[ -n ${GB_LIMITE:-} ]]; then
  resta=$((GB_LIMITE - $(date +%s)))
  if ((resta <= 0)); then
    mal "Se acabó el tiempo del examen."
    exit 10
  fi
  aviso "Examen: quedan $((resta / 60)) min $((resta % 60)) s."
fi
if [[ $accion == comandos && -n ${GB_EXAMEN:-} ]]; then aviso "En el examen no hay lista de comandos."; exit 0; fi
if [[ $accion == comprobar ]]; then efecto_comprobar; fi
"accion_$accion" "$@"
