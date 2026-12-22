# shellcheck shell=bash disable=SC2034
# Aspecto del juego: colores, títulos, barras y pantallas.

# Los adornos necesitan UTF-8. Si el sistema no lo usa, se intenta activar.
if [[ -z ${LC_ALL:-} && $(locale charmap 2> /dev/null) != UTF-8 ]] && locale -a 2> /dev/null | grep -qi '^C\.utf'; then
  export LC_CTYPE=C.UTF-8
fi

if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
  ROJO=$'\e[31m' VERDE=$'\e[32m' AMARILLO=$'\e[33m' CIAN=$'\e[36m' MAGENTA=$'\e[35m'
  GRIS=$'\e[90m' NEGRITA=$'\e[1m' FIN=$'\e[0m'
else
  ROJO='' VERDE='' AMARILLO='' CIAN='' MAGENTA='' GRIS='' NEGRITA='' FIN=''
fi
LINEA='━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━'

titulo()  { printf '\n%s%s▌ %s%s\n%s%s%s\n\n' "$NEGRITA" "$CIAN" "$1" "$FIN" "$GRIS" "$LINEA" "$FIN"; }
seccion() { espacio; printf '%s%s%s%s\n' "$NEGRITA" "$MAGENTA" "$1" "$FIN"; }
bien()    { printf '%s✔ %s%s\n' "$VERDE" "$1" "$FIN"; }
mal()     { printf '%s✘ %s%s\n' "$ROJO" "$1" "$FIN"; }
aviso()   { printf '%s%s%s\n' "$AMARILLO" "$1" "$FIN"; }

# En una terminal baja, el menú prescinde del logo y de las líneas en blanco.
medir_pantalla() {
  local filas=0
  COMPACTO=0
  if [[ -t 1 ]]; then read -r filas _ < <(stty size 2> /dev/null < /dev/tty); fi
  if ((filas > 0 && filas < 52)); then COMPACTO=1; fi
}
espacio() { if ((!${COMPACTO:-0})); then echo; fi; }

logo() {
  if ((${COMPACTO:-0})); then printf '%sBASHGAMES%s\n' "$NEGRITA$CIAN" "$FIN"; return; fi
  printf '%s%s' "$NEGRITA" "$CIAN"
  cat <<'FIN_LOGO'
   ___          _     ___
  | _ ) __ _ __| |_  / __|__ _ _ __  ___ ___
  | _ \/ _` (_-< ' \| (_ / _` | '  \/ -_|_-<
  |___/\__,_/__/_||_|\___\__,_|_|_|_\___/__/
FIN_LOGO
  printf '%s  %sAprende Linux jugando en una terminal de verdad%s\n' "$FIN" "$GRIS" "$FIN"
}

# barra HECHO TOTAL [ANCHO]
barra() {
  local ancho=${3:-12} lleno i s=''
  lleno=$(($2 > 0 ? $1 * ancho / $2 : 0))
  if ((lleno > ancho)); then lleno=$ancho; fi
  for ((i = 0; i < ancho; i++)); do
    if ((i == lleno)); then s+=$GRIS; fi
    if ((i < lleno)); then s+='█'; else s+='░'; fi
  done
  printf '%s%s%s' "$VERDE" "$s" "$FIN"
}

# Una a tres estrellas según los puntos (100 es sin pistas).
estrellas() {
  if (($1 >= 100)); then echo '★★★'; elif (($1 >= 80)); then echo '★★☆'; else echo '★☆☆'; fi
}

# opcion NÚMERO TEXTO DETALLE: una línea del menú, con el detalle alineado.
opcion() {
  local visible=$2 c hueco
  for c in "$GRIS" "$AMARILLO" "$FIN"; do if [[ -n $c ]]; then visible=${visible//"$c"/}; fi; done
  hueco=$((${ANCHO_OPCION:-27} - ${#visible}))
  # El relleno se calcula aparte: %2s cuenta bytes, no letras.
  printf '  %*s%s%s%s  %s%*s%s\n' $((2 - ${#1})) '' "$NEGRITA" "$1" "$FIN" "$2" "$((hueco > 1 ? hueco : 1))" '' "${3:-}"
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
