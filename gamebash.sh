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
  aventura       El servidor fantasma, una investigación en 10 capítulos
  puntos         Tu rango, racha y récords
  --help         Esta ayuda

Sin juego, abre el menú.
FIN_AYUDA
}

RANGOS=('0 Aprendiz' '300 Explorador' '800 Operador' '1500 Administrador' '2200 Gurú' '3000 Leyenda')

puntos_misiones() {
  local n total=0
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do total=$((total + $(leer_punto "mision.$n"))); done
  echo "$total"
}

ver_rango() {
  local total r nombre='' siguiente=''
  total=$(($(puntos_misiones) + $(leer_punto quiz) + $(leer_punto contrarreloj) + $(leer_punto aventura)))
  for r in "${RANGOS[@]}"; do
    if (( total >= ${r%% *} )); then nombre=${r#* }; else siguiente=$r; break; fi
  done
  printf '%s%s%s · %d puntos · racha: %d día(s)\n' "$NEGRITA" "$nombre" "$FIN" "$total" "$(leer_racha)"
  if [[ -n $siguiente ]]; then echo "Te faltan $((${siguiente%% *} - total)) puntos para ser ${siguiente#* }."; fi
}

ver_puntos() {
  local n hechas=0
  titulo "Tu progreso"
  ver_rango
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do
    if (( $(leer_punto "mision.$n") > 0 )); then hechas=$((hechas + 1)); fi
  done
  clasificar_preguntas
  printf '\nMisiones:      %d/%d completadas, %d/%d puntos\n' "$hechas" "$TOTAL_MISIONES" "$(puntos_misiones)" $((TOTAL_MISIONES * 100))
  printf 'Quiz:          %d/100 · %d para repasar hoy, %d nuevas\n' "$(leer_punto quiz)" "${#PENDIENTES[@]}" "${#NUEVAS[@]}"
  printf 'Contrarreloj:  %d/800\n' "$(leer_punto contrarreloj)"
  printf 'Aventura:      %d/1000\n' "$(leer_punto aventura)"
}

# Deja en SIGUIENTE lo más útil ahora: repasar, avanzar o jugar algo nuevo.
recomendar() {
  local n
  clasificar_preguntas
  n=$(mision_pendiente)
  if (( ${#PENDIENTES[@]} > 0 )); then SIGUIENTE=(2 "Quiz: ${#PENDIENTES[@]} para repasar hoy")
  elif [[ -n $n ]]; then SIGUIENTE=("m$n" "Misión $n: ${NOMBRES[n]}")
  elif (( $(leer_punto aventura) == 0 )); then SIGUIENTE=(4 "Aventura: El servidor fantasma")
  else SIGUIENTE=(3 "Contrarreloj: mejora tu récord"); fi
}

# Los juegos con comandos reales pasan por aquí.
con_comandos_reales() {
  local c
  if (( EUID == 0 && ! PERMITIR_ROOT )); then
    mal "No juegues como root: los comandos son reales. Usa un usuario normal (o --permitir-root si sabes lo que haces)."
    return 1
  fi
  for c in awk base64 find join ps sha256sum tar timeout xargs; do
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
    ver_rango
    recomendar
    printf '\n%sEnter) Continuar → %s%s\n' "$VERDE" "${SIGUIENTE[1]}" "$FIN"
    printf '1) Misiones\n2) Quiz de comandos\n3) Contrarreloj\n4) Aventura: El servidor fantasma\n5) Tu progreso\n0) Salir\n\n'
    read -r -p 'Elige: ' op || { echo; return 0; }
    case ${op:-${SIGUIENTE[0]}} in
      m*) if [[ -z $op ]]; then con_comandos_reales jugar_misiones "${SIGUIENTE[0]#m}"; else mal "Opción no válida."; fi ;;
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
