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
for juego in misiones taller quiz contrarreloj aventura extras; do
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
  taller [N]     Arregla scripts con errores clásicos (N: del 1 al $TOTAL_TALLER)
  quiz           10 preguntas de opción múltiple
  contrarreloj   Escribe el comando antes de que acabe el tiempo
  aventura       El servidor fantasma, una investigación en 10 capítulos
  diario         Sesión corta: 5 preguntas y 3 retos
  chuleta [X]    Apuntes de lo que has resuelto (sobre X)
  puntos         Tu rango, racha, récords y logros
  --help         Esta ayuda

Sin juego, abre el menú.
FIN_AYUDA
}

RANGOS=('0 Aprendiz' '300 Explorador' '800 Operador' '1500 Administrador' '2200 Gurú' '4200 Leyenda')

puntos_niveles() { # CLAVE TOTAL
  local n total=0
  for ((n = 1; n <= $2; n++)); do total=$((total + $(leer_punto "$1.$n"))); done
  echo "$total"
}

resumen_niveles() { # TÍTULO CLAVE TOTAL
  local n hechas=0
  for ((n = 1; n <= $3; n++)); do hechas=$((hechas + ($(leer_punto "$2.$n") > 0))); done
  printf '%-14s %d/%d completadas, %d/%d puntos\n' "$1" "$hechas" "$3" "$(puntos_niveles "$2" "$3")" $(($3 * 100))
}

ver_rango() {
  local total r nombre='' siguiente=''
  total=$(($(puntos_niveles mision "$TOTAL_MISIONES") + $(puntos_niveles taller "$TOTAL_TALLER") + $(leer_punto quiz) + $(leer_punto contrarreloj) + $(leer_punto aventura)))
  for r in "${RANGOS[@]}"; do
    if (( total >= ${r%% *} )); then nombre=${r#* }; else siguiente=$r; break; fi
  done
  printf '%s%s%s · %d puntos · racha: %d día(s)\n' "$NEGRITA" "$nombre" "$FIN" "$total" "$(leer_racha)"
  if [[ -n $siguiente ]]; then echo "Te faltan $((${siguiente%% *} - total)) puntos para ser ${siguiente#* }."; fi
}

ver_puntos() {
  titulo "Tu progreso"
  ver_rango
  clasificar_preguntas
  echo
  resumen_niveles Misiones: mision "$TOTAL_MISIONES"
  resumen_niveles Taller: taller "$TOTAL_TALLER"
  printf 'Quiz:          %d/100 · %d para repasar hoy, %d nuevas\n' "$(leer_punto quiz)" "${#PENDIENTES[@]}" "${#NUEVAS[@]}"
  printf 'Contrarreloj:  %d/800\n' "$(leer_punto contrarreloj)"
  printf 'Aventura:      %d/1000\n' "$(leer_punto aventura)"
  ver_logros
}

# Deja en SIGUIENTE lo más útil ahora: repasar, avanzar o jugar algo nuevo.
recomendar() {
  local n t
  clasificar_preguntas
  n=$(nivel_pendiente mision "$TOTAL_MISIONES")
  t=$(nivel_pendiente taller "$TOTAL_TALLER")
  # La sesión diaria se propone a quien ya ha jugado otro día.
  if (( $(leer_punto racha.ultimo) > 0 && $(leer_punto racha.ultimo) < $(hoy) )); then
    SIGUIENTE=(6 "Sesión diaria: 5 preguntas y 3 retos")
  elif (( ${#PENDIENTES[@]} > 0 )); then SIGUIENTE=(2 "Quiz: ${#PENDIENTES[@]} para repasar hoy")
  elif [[ -n $n ]]; then SIGUIENTE=("m$n" "Misión $n: ${NOMBRES[n]}")
  elif [[ -n $t ]]; then SIGUIENTE=("t$t" "Taller $t: ${T_NOMBRES[t]}")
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
    anunciar_logros
    recomendar
    printf '\n%sEnter) Continuar → %s%s\n' "$VERDE" "${SIGUIENTE[1]}" "$FIN"
    printf '1) Misiones\n2) Quiz de comandos\n3) Contrarreloj\n4) Aventura: El servidor fantasma\n5) Taller: arregla el script\n6) Sesión diaria\n7) Tu progreso y logros\n8) Tu chuleta\n0) Salir\n\n'
    read -r -p 'Elige: ' op || { echo; return 0; }
    case ${op:-${SIGUIENTE[0]}} in
      m* | t*)
        if [[ -n $op ]]; then mal "Opción no válida."
        elif [[ ${SIGUIENTE[0]} == m* ]]; then con_comandos_reales jugar_misiones "${SIGUIENTE[0]#m}"
        else con_comandos_reales jugar_taller "${SIGUIENTE[0]#t}"; fi
        ;;
      1) con_comandos_reales jugar_misiones ;;
      2) jugar_quiz ;;
      3) con_comandos_reales jugar_contrarreloj ;;
      4) con_comandos_reales jugar_aventura ;;
      5) con_comandos_reales jugar_taller ;;
      6) con_comandos_reales jugar_diario ;;
      7) ver_puntos ;;
      8) ver_chuleta ;;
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
  taller) con_comandos_reales jugar_taller "${2:-}" ;;
  diario) con_comandos_reales jugar_diario ;;
  chuleta) ver_chuleta "${2:-}" ;;
  quiz) jugar_quiz ;;
  contrarreloj) con_comandos_reales jugar_contrarreloj ;;
  aventura) con_comandos_reales jugar_aventura ;;
  puntos) ver_puntos ;;
  -h | --help) ayuda ;;
  *) ayuda >&2; exit 2 ;;
esac
