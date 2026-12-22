#!/usr/bin/env bash
# BashGames: mini juegos para practicar comandos de Linux.

if [[ -z ${BASH_VERSINFO:-} ]] || (( BASH_VERSINFO[0] < 4 )); then
  echo "BashGames necesita Bash 4 o superior." >&2
  exit 1
fi

GB_RAIZ=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd) || exit 1
GB_DATOS=${XDG_DATA_HOME:-$HOME/.local/share}/bashgames
GB_TMP=''
export GB_RAIZ GB_DATOS

# shellcheck source=lib/comun.sh
source "$GB_RAIZ/lib/comun.sh"
for juego in inicio misiones taller quiz contrarreloj paquete mias duelo extras examen; do
  # shellcheck source=/dev/null
  source "$GB_RAIZ/juegos/$juego.sh"
done

# Antes el juego se llamaba gamebash: se copia su progreso, sin tocar el original.
if [[ ! -e $GB_DATOS && -f ${GB_DATOS%/*}/gamebash/puntos ]]; then
  mkdir -p "$GB_DATOS" && cp "${GB_DATOS%/*}/gamebash/puntos" "$GB_DATOS/puntos" &&
    aviso "He copiado tu progreso de gamebash."
fi

trap terminar_partida EXIT
trap 'echo; exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

ayuda() {
  cat <<FIN_AYUDA
Uso: ./bashgames.sh [--permitir-root] [juego]

Aprender
  inicio [N]      Primeros pasos, para empezar desde cero (N: del 1 al $TOTAL_INICIO)
  misiones [N]    Retos en un Bash real (N: del 1 al $TOTAL_MISIONES)
  permisos [N]    SUID, SGID, sticky bit y umask (N: del 1 al $TOTAL_PERMISOS)
  git [N]         Git en un repositorio de verdad (N: del 1 al $TOTAL_GIT)
  taller [N]      Arregla scripts con errores clásicos (N: del 1 al $TOTAL_TALLER)

Jugar
  quiz            10 preguntas de opción múltiple
  contrarreloj    Escribe el comando antes de que acabe el tiempo
  aventura [1|2]  1: El servidor fantasma · 2: El faro apagado
  duelo           Dos personas, los mismos retos

Tu progreso
  diario          Sesión corta: 5 preguntas y 3 retos
  examen          Simulacro de $MINUTOS_EXAMEN minutos, con nota
  puntos          Tu rango, racha, récords y logros
  chuleta [X]     Apuntes de lo que has resuelto (sobre X)
  comandos [X]    Diccionario de comandos (sobre X)

Crear
  mias            Tus misiones
  mias nueva ID   Crea una a partir de un ejemplo
  mias probar ID  Comprueba que se puede resolver
  mias instalar ARCHIVO   Añade la misión de otra persona
  mias ID         Juega una de tus misiones

Sin juego, abre el menú.
FIN_AYUDA
}

RANGOS=('0 Aprendiz' '300 Explorador' '800 Operador' '1500 Administrador' '2200 Gurú' '3800 Maestro' '5500 Leyenda' '7500 Mito')

ver_rango() {
  local total=0 r nombre='' desde=0 siguiente='' racha
  for r in "mision $TOTAL_MISIONES" "taller $TOTAL_TALLER" "inicio $TOTAL_INICIO" "permisos $TOTAL_PERMISOS" "git $TOTAL_GIT"; do
    contar_hechos "${r% *}" "${r#* }"
    total=$((total + PUNTOS))
  done
  for r in examen quiz contrarreloj aventura aventura2; do
    punto "$r"
    total=$((total + REPLY))
  done
  for r in "${RANGOS[@]}"; do
    if ((total >= ${r%% *})); then nombre=${r#* } desde=${r%% *}; else siguiente=$r; break; fi
  done
  racha=$(leer_racha)
  printf '  %s%s%s · %d puntos · racha: %s\n' "$NEGRITA$AMARILLO" "$nombre" "$FIN" "$total" "$(dias "$racha")"
  if [[ -n $siguiente ]]; then
    printf '  %s %sfaltan %d para %s%s\n' "$(barra $((total - desde)) $((${siguiente%% *} - desde)) 30)" \
      "$GRIS" $((${siguiente%% *} - total)) "${siguiente#* }" "$FIN"
  fi
}

# detalle_niveles CLAVE TOTAL / detalle_record CLAVE MÁXIMO: texto para el menú.
detalle_niveles() { contar_hechos "$1" "$2"; printf '%s %2d/%d' "$(barra "$HECHOS" "$2")" "$HECHOS" "$2"; }
detalle_record() {
  punto "$1"
  if ((REPLY > 0)); then printf '%srécord %d/%d%s' "$GRIS" "$REPLY" "$2" "$FIN"; else printf '%ssin jugar%s' "$GRIS" "$FIN"; fi
}
detalle_quiz() {
  detalle_record quiz 100
  if ((${#PENDIENTES[@]})); then printf ' %s↻ %d para repasar%s' "$AMARILLO" "${#PENDIENTES[@]}" "$FIN"; fi
}

ver_puntos() {
  titulo "Tu progreso"
  ver_rango
  clasificar_preguntas
  seccion NIVELES
  opcion '' 'Primeros pasos' "$(detalle_niveles inicio "$TOTAL_INICIO")"
  opcion '' 'Misiones' "$(detalle_niveles mision "$TOTAL_MISIONES")"
  opcion '' 'Permisos especiales' "$(detalle_niveles permisos "$TOTAL_PERMISOS")"
  opcion '' 'Git' "$(detalle_niveles git "$TOTAL_GIT")"
  opcion '' 'Taller' "$(detalle_niveles taller "$TOTAL_TALLER")"
  seccion RÉCORDS
  opcion '' 'Quiz' "$(detalle_quiz)"
  opcion '' 'Contrarreloj' "$(detalle_record contrarreloj 800)"
  opcion '' 'El servidor fantasma' "$(detalle_record aventura 1000)"
  opcion '' 'El faro apagado' "$(detalle_record aventura2 600)"
  opcion '' 'Examen' "$(detalle_record examen 100)"
  ver_logros
}

# Deja en SIGUIENTE lo más útil ahora (juego, nivel y texto): repasar o avanzar.
recomendar() {
  local n p g t rm rt rp rg i=''
  rm=$(nivel_para_repasar mision "$TOTAL_MISIONES")
  rt=$(nivel_para_repasar taller "$TOTAL_TALLER")
  rp=$(nivel_para_repasar permisos "$TOTAL_PERMISOS")
  rg=$(nivel_para_repasar git "$TOTAL_GIT")
  n=$(nivel_pendiente mision "$TOTAL_MISIONES")
  p=$(nivel_pendiente permisos "$TOTAL_PERMISOS")
  t=$(nivel_pendiente taller "$TOTAL_TALLER")
  g=''
  if command -v git > /dev/null; then g=$(nivel_pendiente git "$TOTAL_GIT"); else rg=''; fi
  # Los primeros pasos solo se proponen a quien ya ha empezado por ahí.
  if (($(leer_punto inicio.1) > 0)); then i=$(nivel_pendiente inicio "$TOTAL_INICIO"); fi
  # La sesión diaria se propone a quien ya ha jugado otro día.
  if (($(leer_punto racha.ultimo) > 0 && $(leer_punto racha.ultimo) < $(hoy))); then
    SIGUIENTE=(diario '' "Sesión diaria: 5 preguntas y 3 retos")
  elif ((${#PENDIENTES[@]} > 0)); then SIGUIENTE=(quiz '' "Quiz: ${#PENDIENTES[@]} para repasar hoy")
  elif [[ -n $rm ]]; then SIGUIENTE=(misiones "$rm" "Repaso de la misión $rm: ${NOMBRES[rm]}")
  elif [[ -n $rt ]]; then SIGUIENTE=(taller "$rt" "Repaso del taller $rt: ${T_NOMBRES[rt]}")
  elif [[ -n $rp ]]; then SIGUIENTE=(permisos "$rp" "Repaso de permisos $rp: ${P_NOMBRES[rp]}")
  elif [[ -n $rg ]]; then SIGUIENTE=(git "$rg" "Repaso de Git $rg: ${G_NOMBRES[rg]}")
  elif [[ -n $i ]]; then SIGUIENTE=(inicio "$i" "Primeros pasos $i: ${I_NOMBRES[i]}")
  elif [[ -n $n ]]; then SIGUIENTE=(misiones "$n" "Misión $n: ${NOMBRES[n]}")
  elif [[ -n $p ]]; then SIGUIENTE=(permisos "$p" "Permisos $p: ${P_NOMBRES[p]}")
  elif [[ -n $t ]]; then SIGUIENTE=(taller "$t" "Taller $t: ${T_NOMBRES[t]}")
  elif [[ -n $g ]]; then SIGUIENTE=(git "$g" "Git $g: ${G_NOMBRES[g]}")
  elif (($(leer_punto aventura) == 0)); then SIGUIENTE=(aventura 1 "Aventura: El servidor fantasma")
  elif (($(leer_punto aventura2) == 0)); then SIGUIENTE=(aventura 2 "Aventura: El faro apagado")
  elif (($(leer_punto examen) < 50)); then SIGUIENTE=(examen '' "Examen: comprueba lo que sabes")
  else SIGUIENTE=(contrarreloj '' "Contrarreloj: mejora tu récord"); fi
}

# Los juegos con comandos reales pasan por aquí.
con_comandos_reales() {
  local c
  if ((EUID == 0 && !PERMITIR_ROOT)); then
    mal "No juegues como root: los comandos son reales. Usa un usuario normal (o --permitir-root si sabes lo que haces)."
    return 1
  fi
  for c in awk base64 find join ps sha256sum tar timeout xargs; do
    if ! command -v "$c" > /dev/null; then
      mal "Falta el comando '$c'."
      return 1
    fi
  done
  aviso "$AVISO_REAL"
  "$@"
}

# Cada archivo redefine los capítulos y lo propio de su aventura.
elegir_aventura() {
  local archivo=aventura
  case ${1:-1} in
    1) ;;
    2) archivo=aventura2 ;;
    *) mal "Elige la aventura 1 o la 2."; return 2 ;;
  esac
  # shellcheck source=/dev/null
  source "$GB_RAIZ/juegos/$archivo.sh"
  jugar_aventura
}

abrir_juego() { # JUEGO [ARGUMENTOS]
  local juego=$1
  shift
  case $juego in
    inicio | misiones | permisos | git | taller | mias) con_comandos_reales "jugar_$juego" "$@" ;;
    contrarreloj | duelo | diario | examen) con_comandos_reales "jugar_$juego" ;;
    aventura) con_comandos_reales elegir_aventura "$@" ;;
    quiz) jugar_quiz ;;
    puntos) ver_puntos ;;
    chuleta) ver_chuleta "$@" ;;
    comandos) ver_comandos "$@" ;;
    -h | --help) ayuda ;;
    *) ayuda >&2; return 2 ;;
  esac
}

# El orden de MENU es el de los números que se ven en pantalla.
MENU=('' inicio misiones permisos git taller quiz contrarreloj 'aventura 1' 'aventura 2' duelo diario examen puntos chuleta comandos mias)

menu() {
  local op juego=()
  while true; do
    limpiar
    medir_pantalla
    logo
    espacio
    ver_rango
    anunciar_logros
    clasificar_preguntas
    recomendar
    seccion APRENDER
    opcion 1 'Primeros pasos' "$(detalle_niveles inicio "$TOTAL_INICIO")"
    opcion 2 'Misiones' "$(detalle_niveles mision "$TOTAL_MISIONES")"
    opcion 3 'Permisos especiales' "$(detalle_niveles permisos "$TOTAL_PERMISOS")"
    opcion 4 'Git' "$(detalle_niveles git "$TOTAL_GIT")"
    opcion 5 'Taller' "$(detalle_niveles taller "$TOTAL_TALLER")"
    seccion JUGAR
    opcion 6 'Quiz' "$(detalle_quiz)"
    opcion 7 'Contrarreloj' "$(detalle_record contrarreloj 800)"
    opcion 8 'El servidor fantasma' "$(detalle_record aventura 1000)"
    opcion 9 'El faro apagado' "$(detalle_record aventura2 600)"
    opcion 10 'Duelo' "${GRIS}2 jugadores$FIN"
    seccion 'TU PROGRESO'
    opcion 11 'Sesión diaria' "${GRIS}unos 10 minutos$FIN"
    opcion 12 'Examen' "$(detalle_record examen 100)"
    opcion 13 'Progreso y logros'
    opcion 14 'Tu chuleta' "${GRIS}lo que ya has resuelto$FIN"
    opcion 15 'Diccionario' "${GRIS}qué hace cada comando$FIN"
    seccion CREAR
    opcion 16 'Tus misiones' "${GRIS}crea, prueba y comparte$FIN"
    espacio
    opcion 0 'Salir'
    espacio
    printf '  %sEnter → %s%s\n' "$NEGRITA$VERDE" "${SIGUIENTE[2]}" "$FIN"
    espacio
    read -r -p 'Elige: ' op || { echo; return 0; }
    PAUSAR=1
    COMPACTO=0
    if [[ -z $op ]]; then
      abrir_juego "${SIGUIENTE[0]}" "${SIGUIENTE[1]}"
    elif [[ $op == 0 ]]; then
      return 0
    elif [[ $op =~ ^[1-9][0-9]?$ ]] && ((op < ${#MENU[@]})); then
      read -r -a juego <<< "${MENU[op]}"
      abrir_juego "${juego[@]}"
    else
      mal "Opción no válida."
    fi
    # Las listas de niveles ya se cierran con "Volver".
    if ((PAUSAR)); then pausa; fi
  done
}

PERMITIR_ROOT=0
if [[ ${1:-} == --permitir-root ]]; then
  PERMITIR_ROOT=1
  shift
fi

if (($#)); then abrir_juego "$@"; else menu; fi
