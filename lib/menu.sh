# shellcheck shell=bash disable=SC2034
# El selector de todos los menús: flechas, números o letras, y Enter.
#   nuevo_menu
#   agregar CLAVE TEXTO [DETALLE]     sin CLAVE, la línea se ve pero no se puede elegir
#   elegir [CLAVE_INICIAL] [LÍNEAS_YA_OCUPADAS]   deja la clave elegida en ELEGIDA
# elegir devuelve 1 si se acaba la entrada. ELEGIDA queda vacía si la opción no existe.

nuevo_menu() { M_CLAVES=() M_FILAS=(); }
agregar() {
  if [[ -n $1$2 ]]; then formar_opcion "$1" "$2" "${3:-}"; else REPLY=''; fi
  M_CLAVES+=("$1") M_FILAS+=("$REPLY")
}

es_interactivo() { [[ -t 0 && -t 1 && -n ${TERM:-} && $TERM != dumb ]]; }

# Mientras se elige, la terminal no repite las teclas ni muestra el cursor.
preparar_terminal() {
  TERMINAL_PREVIA=$(stty -g 2> /dev/null) || TERMINAL_PREVIA=''
  stty -echo -icanon 2> /dev/null
  printf '\e[?25l'
}
restaurar_terminal() {
  if [[ -z ${TERMINAL_PREVIA:-} ]]; then return 0; fi
  { stty "$TERMINAL_PREVIA" < /dev/tty; printf '\e[?25h' > /dev/tty; } 2> /dev/null
  TERMINAL_PREVIA=''
}

# Con M_ANIMAR (una función), se la llama cada medio segundo mientras no se pulsa nada.
# leer_tecla: deja en TECLA un carácter, tiempo, o arriba, abajo, pagina+, pagina-, inicio, fin, enter, esc.
leer_tecla() {
  local resto c espera=()
  if [[ -n ${M_ANIMAR:-} ]]; then espera=(-t 0.5); fi
  IFS= read -r -s -n 1 "${espera[@]}" TECLA || {
    if (($? > 128)) && [[ -n ${M_ANIMAR:-} ]]; then TECLA=tiempo; return 0; fi
    return 1
  }
  case $TECLA in
    '') TECLA=enter ;;
    $'\x04') return 1 ;;
    $'\e')
      TECLA=esc
      IFS= read -r -s -n 1 -t 0.2 c || return 0
      if [[ $c != '[' && $c != O ]]; then return 0; fi
      resto=''
      # La secuencia termina en una letra o en ~.
      while IFS= read -r -s -n 1 -t 0.2 c; do
        resto+=$c
        if [[ $c == [A-Za-z~] ]]; then break; fi
      done
      case $resto in
        A) TECLA=arriba ;;
        B) TECLA=abajo ;;
        H | '1~') TECLA=inicio ;;
        F | '4~') TECLA=fin ;;
        '5~') TECLA=pagina- ;;
        '6~') TECLA=pagina+ ;;
        *) TECLA=otra ;;
      esac
      ;;
  esac
}

# Deja en M_POS la fila de una clave, o -1.
buscar_clave() {
  local i
  M_POS=-1
  if [[ -z $1 ]]; then return 1; fi
  for i in "${!M_CLAVES[@]}"; do if [[ ${M_CLAVES[i]} == "$1" ]]; then M_POS=$i; return 0; fi; done
  return 1
}

# mover PASO: salta las filas que no se pueden elegir y se queda quieto en los extremos.
mover() {
  local i=$((M_POS + $1))
  if ((M_POS < 0)); then i=$(($1 > 0 ? 0 : ${#M_CLAVES[@]} - 1)); fi
  while ((i >= 0 && i < ${#M_CLAVES[@]})); do
    if [[ -n ${M_CLAVES[i]} ]]; then M_POS=$i; return; fi
    i=$((i + ($1 > 0 ? 1 : -1)))
  done
}

# Pinta las filas que caben en un solo envío, para que no parpadee.
pintar_menu() {
  local i s='' fila ayuda
  if ((M_POS >= 0 && M_POS < M_DESDE)); then M_DESDE=$M_POS; fi
  if ((M_POS >= M_DESDE + M_ALTO)); then M_DESDE=$((M_POS - M_ALTO + 1)); fi
  for ((i = M_DESDE; i < M_DESDE + M_ALTO; i++)); do
    fila=${M_FILAS[i]}
    visible "$fila"
    if ((${#REPLY} > COLUMNAS - 6)); then fila=${REPLY:0:COLUMNAS-7}…; fi
    if ((i == M_POS)); then
      # Cada fin de color vuelve al de la fila marcada.
      fila="$NEGRITA$AMARILLO>> ${fila//"$FIN"/"$FIN$NEGRITA$AMARILLO"}$FIN"
    else
      fila="   $fila"
    fi
    s+=$'\r\e[K'" $fila"$'\n'
  done
  ayuda="$FLECHAS mover · número · Enter elegir"
  if buscar_en_claves a; then ayuda="$FLECHAS mover · letra · Enter responder"; fi
  if buscar_en_claves 0; then ayuda+=' · q salir'; fi
  if ((M_ALTO < ${#M_FILAS[@]})); then ayuda+=" · $((M_DESDE + 1))-$((M_DESDE + M_ALTO)) de ${#M_FILAS[@]}"; fi
  if [[ -n $M_AVISO ]]; then ayuda=$M_AVISO; fi
  s+=$'\r\e[K\n\r\e[K'" $GRIS${ayuda:0:COLUMNAS-2}$FIN"
  printf '%s%s' "${1:-}" "$s"
}
buscar_en_claves() { [[ " ${M_CLAVES[*]} " == *" $1 "* ]]; }

elegir() {
  local escrito='' i n=${#M_CLAVES[@]}
  ELEGIDA=''
  if ! es_interactivo; then elegir_linea "${1:-}"; return; fi
  medir_pantalla
  M_ALTO=$((FILAS - ${2:-0} - 3))
  if ((M_ALTO < 3)); then M_ALTO=3; fi
  if ((M_ALTO > n)); then M_ALTO=$n; fi
  M_DESDE=0 M_AVISO=''
  buscar_clave "${1:-}"
  preparar_terminal
  pintar_menu
  while true; do
    if ! leer_tecla; then restaurar_terminal; echo; return 1; fi
    if [[ $TECLA == tiempo ]]; then
      if "$M_ANIMAR"; then continue; fi
      ELEGIDA=redibujar
      break
    fi
    M_AVISO=''
    case $TECLA in
      arriba | abajo | pagina- | pagina+ | inicio | fin) escrito='' ;;&
      arriba) mover -1 ;;
      abajo) mover 1 ;;
      pagina-) for ((i = 0; i < M_ALTO - 1; i++)); do mover -1; done ;;
      pagina+) for ((i = 0; i < M_ALTO - 1; i++)); do mover 1; done ;;
      inicio) M_POS=-1; mover 1 ;;
      fin) M_POS=-1; mover -1 ;;
      enter) if ((M_POS >= 0)); then ELEGIDA=${M_CLAVES[M_POS]}; break; fi ;;
      q) if buscar_en_claves q; then buscar_clave q; elif buscar_en_claves 0; then ELEGIDA=0; break; fi ;;
      esc) if buscar_en_claves 0; then ELEGIDA=0; break; fi ;;
      [0-9a-z])
        # Dos cifras seguidas forman un número: 1 y 2 llevan a la opción 12.
        if buscar_clave "$escrito$TECLA"; then escrito+=$TECLA
        elif buscar_clave "$TECLA"; then escrito=$TECLA
        else
          # Sin nada marcado, Enter no abre por error otra opción.
          M_AVISO="No existe la opción $escrito$TECLA."
          escrito=''
        fi
        ;;
    esac
    pintar_menu $'\r\e['$((M_ALTO + 1))A
  done
  restaurar_terminal
  printf '\n\n'
}

# Sin terminal (o con una muy básica): se enseña la lista y se lee una línea.
elegir_linea() {
  local fila op
  for fila in "${M_FILAS[@]}"; do printf '  %s\n' "$fila"; done
  echo
  read -r -p "Elige${1:+ [Enter = $1]}: " op || { echo; return 1; }
  op=${op:-${1:-0}}
  if buscar_clave "$op"; then ELEGIDA=$op; else mal "Opción no válida."; fi
}
