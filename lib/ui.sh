# shellcheck shell=bash disable=SC2034
# Aspecto del juego: colores, marcos, marcadores y pantallas de resultado.

# Los adornos necesitan UTF-8. Si el sistema no lo usa, se intenta activar.
CODIFICACION=$(locale charmap 2> /dev/null)
if [[ -z ${LC_ALL:-} && $CODIFICACION != UTF-8 ]] && locale -a 2> /dev/null | grep -qi '^C\.utf'; then
  export LC_CTYPE=C.UTF-8
  CODIFICACION=UTF-8
fi

# Los tonos son los del tema de la terminal: así se leen con fondo claro u oscuro.
if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
  ROJO=$'\e[31m' VERDE=$'\e[32m' AMARILLO=$'\e[33m' AZUL=$'\e[34m' MAGENTA=$'\e[35m' CIAN=$'\e[36m'
  GRIS=$'\e[90m' NEGRITA=$'\e[1m' FIN=$'\e[0m'
else
  ROJO='' VERDE='' AMARILLO='' AZUL='' MAGENTA='' CIAN='' GRIS='' NEGRITA='' FIN=''
fi

usar_adornos() { # si|no
  if [[ $1 == si ]]; then
    M_ESQ=(╔ ╗ ╚ ╝) M_HOR=═ M_VER=║ LLENO=█ VACIO=░ SI=✔ NO=✘ HUECO=· ESTRELLA=★ SIN_ESTRELLA=☆ BLOQUE_SI=🟩 BLOQUE_NO=🟥
    INSIGNIA=('▓▒░ ' ' ░▒▓') FLECHAS='↑↓' SIGUE=→ TOCA=↻
  else
    M_ESQ=(+ + + +) M_HOR='-' M_VER='|' LLENO='#' VACIO='.' SI='+' NO='x' HUECO='.' ESTRELLA='*' SIN_ESTRELLA='-' BLOQUE_SI='#' BLOQUE_NO='.'
    INSIGNIA=('== ' ' ==') FLECHAS='Flechas:' SIGUE='->' TOCA='(!)'
  fi
}
if [[ $CODIFICACION == UTF-8 ]]; then usar_adornos si; else usar_adornos no; fi

# Deja en FILAS y COLUMNAS el tamaño de la terminal (80x24 si no hay).
medir_pantalla() {
  FILAS=0 COLUMNAS=0
  if [[ -t 1 ]]; then read -r FILAS COLUMNAS < <(stty size 2> /dev/null < /dev/tty); fi
  if ((${FILAS:-0} <= 0)); then FILAS=24; fi
  if ((${COLUMNAS:-0} <= 0)); then COLUMNAS=80; fi
}

# visible TEXTO: deja en REPLY el texto sin colores.
visible() {
  local re=$'\e''\[[0-9;]*m'
  REPLY=$1
  while [[ $REPLY =~ $re ]]; do REPLY=${REPLY//"${BASH_REMATCH[0]}"/}; done
}
# medir TEXTO: deja en REPLY las columnas que ocupa.
medir() {
  visible "$1"
  # Sin UTF-8, Bash cuenta bytes: los de continuación no ocupan sitio.
  if [[ $CODIFICACION != UTF-8 ]]; then REPLY=${REPLY//[$'\x80'-$'\xbf']/}; fi
  REPLY=${#REPLY}
}
# repetir CARÁCTER VECES: deja en REPLY la repetición.
repetir() {
  local relleno
  printf -v relleno '%*s' "$2" ''
  REPLY=${relleno// /"$1"}
}

# parrafo SANGRÍA TEXTO [YA_ESCRITO]: parte el texto entre palabras, no a media palabra.
# YA_ESCRITO son las columnas ocupadas de la primera línea. No usar con comandos que se copian.
parrafo() {
  local ancho usado=${3:-0} palabra palabras
  medir_pantalla
  ancho=$((COLUMNAS - 1))
  if ((!usado)); then printf '%*s' "$1" ''; usado=$1; fi
  if [[ ! -t 1 ]] || ((usado + ${#2} <= ancho)); then printf '%s\n' "$2"; return; fi
  read -r -a palabras <<< "$2"
  for palabra in "${palabras[@]}"; do
    if ((usado > $1 && usado + ${#palabra} > ancho)); then printf '\n%*s' "$1" ''; usado=$1; fi
    printf '%s ' "$palabra"
    usado=$((usado + ${#palabra} + 1))
  done
  echo
}

# marco LÍNEA...: un recuadro doble. Un tabulador en la línea manda el resto a la derecha.
# Si algo no cabe, o la terminal es estrecha, el recuadro se queda sin lados.
marco() {
  local linea izq der hueco ancho dentro lados=1 lineas=() huecos=() color=${COLOR_MARCO:-$CIAN} borde
  medir_pantalla
  ancho=$((COLUMNAS - 1 < 72 ? COLUMNAS - 1 : 72))
  dentro=$((ancho - 6))
  if ((COLUMNAS < 60)); then lados=0; fi
  for linea in "$@"; do
    izq=${linea%%$'\t'*} der=''
    if [[ $linea == *$'\t'* ]]; then der=${linea#*$'\t'}; fi
    medir "$izq$der"
    hueco=$((dentro - REPLY))
    if ((hueco < 0 || (hueco == 0 && ${#der} > 0))); then lados=0; fi
    lineas+=("$linea") huecos+=("$hueco")
  done
  repetir "$M_HOR" $((ancho - 2)); borde=$REPLY
  if ((!lados)); then borde=$M_HOR$M_HOR$borde; else borde=${M_ESQ[0]}$borde${M_ESQ[1]}; fi
  printf '%s%s%s\n' "$color" "$borde" "$FIN"
  for linea in "${!lineas[@]}"; do
    izq=${lineas[linea]%%$'\t'*} der=''
    if [[ ${lineas[linea]} == *$'\t'* ]]; then der=${lineas[linea]#*$'\t'}; fi
    hueco=${huecos[linea]}
    if ((lados)); then
      printf '%s%s%s  %s%*s%s  %s%s%s\n' "$color" "$M_VER" "$FIN" "$izq" "$hueco" '' "$der" "$color" "$M_VER" "$FIN"
    else
      printf ' %s%s\n' "$izq" "${der:+  $der}"
    fi
  done
  if ((lados)); then borde=${M_ESQ[2]}${borde:1:ancho-2}${M_ESQ[3]}; fi
  printf '%s%s%s\n' "$color" "$borde" "$FIN"
}

# titulo TEXTO [A_LA_DERECHA]
titulo() {
  echo
  marco "$NEGRITA$1$FIN${2:+$'\t'$AMARILLO$2$FIN}"
  echo
}
insignia() { printf '%s%s%s%s%s%s\n' "$MAGENTA" "${INSIGNIA[0]}" "$NEGRITA" "$1" "$FIN$MAGENTA" "${INSIGNIA[1]}$FIN"; }
seccion() { echo; insignia "$1"; }
bien()    { printf '%s%s %s%s\n' "$VERDE" "$SI" "$1" "$FIN"; }
mal()     { printf '%s%s %s%s\n' "$ROJO" "$NO" "$1" "$FIN"; }
aviso()   { printf '%s%s%s\n' "$AMARILLO" "$1" "$FIN"; }

# ordenes ORDEN...: las que se pueden escribir en una partida. En el examen no hay ayudas.
ordenes() {
  local o usado=0
  medir_pantalla
  for o in "$@"; do
    if [[ -n ${GB_EXAMEN:-} && $o =~ ^(pista|comandos) ]]; then continue; fi
    if ((usado > 0 && usado + ${#o} + 3 > COLUMNAS)); then echo; usado=0; fi
    usado=$((usado + ${#o} + 3))
    printf '%s[%s%s%s%s]%s ' "$CIAN" "$NEGRITA" "$o" "$FIN" "$CIAN" "$FIN"
  done
  echo
}

logo() {
  printf '%s%s' "$NEGRITA" "$CIAN"
  cat <<'FIN_LOGO'
   ___          _     ___
  | _ ) __ _ __| |_  / __|__ _ _ __  ___ ___
  | _ \/ _` (_-< ' \| (_ / _` | '  \/ -_|_-<
  |___/\__,_/__/_||_|\___\__,_|_|_|_\___/__/
FIN_LOGO
  printf '%s  %sAprende Linux jugando en una terminal de verdad%s\n\n' "$FIN" "$GRIS" "$FIN"
}

# barra HECHO TOTAL [ANCHO]
barra() {
  local ancho=${3:-12} lleno a b
  lleno=$(($2 > 0 ? $1 * ancho / $2 : 0))
  if ((lleno > ancho)); then lleno=$ancho; fi
  repetir "$LLENO" "$lleno"; a=$REPLY
  repetir "$VACIO" $((ancho - lleno)); b=$REPLY
  printf '%s%s%s%s%s' "$VERDE" "$a" "$GRIS" "$b" "$FIN"
}

# Una a tres estrellas según los puntos de un nivel (100 es sin pistas).
estrellas() {
  local n=1
  if (($1 >= 100)); then n=3; elif (($1 >= 80)); then n=2; fi
  pintar_estrellas "$n"
}
pintar_estrellas() {
  local todas=$ESTRELLA$ESTRELLA$ESTRELLA ninguna=$SIN_ESTRELLA$SIN_ESTRELLA$SIN_ESTRELLA
  echo "${todas:0:$1}${ninguna:$1}"
}

# formar_opcion CLAVE TEXTO DETALLE: deja la línea en REPLY, con el detalle alineado.
formar_opcion() {
  local hueco
  medir "$2"
  hueco=$((${ANCHO_OPCION:-27} - REPLY))
  # El relleno se calcula aparte: %2s cuenta bytes, no letras.
  printf -v REPLY '%*s%s%s%s  %s%*s%s' $((2 - ${#1})) '' "$NEGRITA" "$1" "$FIN" "$2" "$((hueco > 1 ? hueco : 1))" '' "${3:-}"
}
opcion() { formar_opcion "$@"; printf '  %s\n' "$REPLY"; }

# marcador TEXTO PUNTOS HISTORIAL TOTAL: la línea que encabeza cada pregunta o reto.
# HISTORIAL es una cadena de 1 y 0, con los aciertos y fallos hasta ahora.
marcador() {
  local i s=''
  for ((i = 0; i < $4; i++)); do
    case ${3:i:1} in
      1) s+=$VERDE$SI$FIN ;;
      0) s+=$ROJO$NO$FIN ;;
      *) s+=$GRIS$HUECO$FIN ;;
    esac
  done
  printf '\n%s%s%s%s%s  %sPUNTOS %04d%s  %s\n' "$MAGENTA" "${INSIGNIA[0]}" "$NEGRITA$1$FIN" "$MAGENTA" "${INSIGNIA[1]}$FIN" \
    "$AMARILLO" "$2" "$FIN" "$s"
}

# pantalla_nivel TÍTULO PUNTOS ANTERIOR NOMBRE SOLUCIÓN LECCIÓN: al superar un nivel.
pantalla_nivel() {
  local nota=''
  if (($3 > 0 && $2 > $3)); then nota="¡Nuevo récord! Antes: $3"; elif (($3 > 0)); then nota="Tu récord: $3"; fi
  echo
  COLOR_MARCO=$VERDE marco "$NEGRITA$VERDE$1 +$2$FIN"$'\t'"$AMARILLO$(estrellas "$2")$FIN" "$4"$'\t'"$GRIS$nota$FIN"
  seccion 'Una solución'
  printf '%s\n' "$5" | sed 's/^/    /'
  seccion 'Idea clave'
  parrafo 2 "$6"
}

# pantalla_final TÍTULO PUNTOS MÁXIMO [RÉCORD_ANTERIOR] [MENSAJE]: al terminar una partida.
pantalla_final() {
  local n=0 nota='' porcentaje=$(($2 * 100 / $3))
  if ((porcentaje >= 90)); then n=3; elif ((porcentaje >= 70)); then n=2; elif ((porcentaje >= 50)); then n=1; fi
  if [[ -n ${4:-} ]]; then
    if (($2 > $4)); then nota="$NEGRITA$VERDE¡Nuevo récord!$FIN"; else nota="${GRIS}Récord: $4$FIN"; fi
  fi
  echo
  COLOR_MARCO=$AMARILLO marco "$NEGRITA$1: $2/$3$FIN"$'\t'"$AMARILLO$(pintar_estrellas "$n")$FIN" \
    "$(barra "$2" "$3" 30)"$'\t'"$nota" ${5:+"$5"}
}

dias() { if (($1 == 1)); then echo '1 día'; else echo "$1 días"; fi; }

# Solo con una persona delante: en las pruebas y tuberías no hacen nada.
limpiar() { if [[ -t 1 ]]; then printf '\e[H\e[2J'; fi; }
limpiar_todo() { if [[ -t 1 ]]; then printf '\e[H\e[2J\e[3J'; fi; } # también el historial
pausa() {
  if [[ -t 0 && -t 1 ]]; then
    echo
    read -r -p "${GRIS}Pulsa Enter para continuar...${FIN} " _ || echo
  fi
}
