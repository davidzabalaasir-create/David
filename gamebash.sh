#!/usr/bin/env bash
# gamebash: mini juegos para practicar comandos de Linux.

if [[ -z ${BASH_VERSINFO:-} ]] || (( BASH_VERSINFO[0] < 4 )); then
  echo "gamebash necesita Bash 4 o superior." >&2
  exit 1
fi

GB_RAIZ=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd) || exit 1
GB_DATOS=${XDG_DATA_HOME:-$HOME/.local/share}/gamebash
GB_TMP=''
export GB_RAIZ GB_DATOS

# shellcheck source=lib/comun.sh
source "$GB_RAIZ/lib/comun.sh"
for juego in misiones quiz contrarreloj aventura; do
  # shellcheck source=/dev/null
  source "$GB_RAIZ/juegos/$juego.sh"
done

trap terminar_partida EXIT
trap 'echo; exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

ayuda() {
  cat <<FIN_AYUDA
Uso: ./gamebash.sh [--permitir-root] [juego]

  misiones [N]   Retos en un Bash real (N: del 1 al $TOTAL_MISIONES)
  quiz           10 preguntas de opción múltiple
  contrarreloj   Escribe el comando antes de que acabe el tiempo
  aventura       El servidor fantasma, una investigación en 5 capítulos
  puntos         Tus récords
  --help         Esta ayuda

Sin juego, abre el menú.
FIN_AYUDA
}

ver_puntos() {
  local n p hechas=0 total=0
  titulo "Tus récords"
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do
    p=$(leer_punto "mision.$n")
    if (( p > 0 )); then hechas=$((hechas + 1)); fi
    total=$((total + p))
  done
  printf 'Misiones:      %d/%d completadas, %d puntos\n' "$hechas" "$TOTAL_MISIONES" "$total"
  printf 'Quiz:          %d/100\n' "$(leer_punto quiz)"
  printf 'Contrarreloj:  %d/800\n' "$(leer_punto contrarreloj)"
  printf 'Aventura:      %d/500\n' "$(leer_punto aventura)"
}

# Los juegos con comandos reales pasan por aquí.
con_comandos_reales() {
  local c
  if (( EUID == 0 && ! PERMITIR_ROOT )); then
    mal "No juegues como root: los comandos son reales. Usa un usuario normal (o --permitir-root si sabes lo que haces)."
    return 1
  fi
  for c in awk base64 find ps tar timeout xargs; do
    if ! command -v "$c" > /dev/null; then
      mal "Falta el comando '$c'."
      return 1
    fi
  done
  aviso "Ojo: los comandos se ejecutan de verdad, con tus permisos. No salgas de la carpeta del juego."
  "$@"
}

menu() {
  local op
  while true; do
    titulo "GAMEBASH"
    printf '1) Misiones\n2) Quiz de comandos\n3) Contrarreloj\n4) Aventura: El servidor fantasma\n5) Récords\n0) Salir\n\n'
    read -r -p 'Elige: ' op || { echo; return 0; }
    case $op in
      1) con_comandos_reales jugar_misiones ;;
      2) jugar_quiz ;;
      3) con_comandos_reales jugar_contrarreloj ;;
      4) con_comandos_reales jugar_aventura ;;
      5) ver_puntos ;;
      0) return 0 ;;
      *) mal "Opción no válida." ;;
    esac
  done
}

PERMITIR_ROOT=0
if [[ ${1:-} == --permitir-root ]]; then
  PERMITIR_ROOT=1
  shift
fi

case ${1:-} in
  '') menu ;;
  misiones) con_comandos_reales jugar_misiones "${2:-}" ;;
  quiz) jugar_quiz ;;
  contrarreloj) con_comandos_reales jugar_contrarreloj ;;
  aventura) con_comandos_reales jugar_aventura ;;
  puntos) ver_puntos ;;
  -h | --help) ayuda ;;
  *) ayuda >&2; exit 2 ;;
esac
