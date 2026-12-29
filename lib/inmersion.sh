# shellcheck shell=bash disable=SC2034
# Ambientación: temas de color, pantalla completa, animaciones y la escena de la portada.
# Todo es opcional: sin terminal, o con las animaciones quitadas, el juego funciona igual.

TEMAS=('Terminal|los colores de tu terminal' 'Fósforo|monitor verde de los 80'
  'Ámbar|monitor ámbar de los 80' 'Neón|cian y magenta')

# Los temas 1 a 3 usan 256 colores y están pensados para fondo oscuro.
aplicar_tema() { # NÚMERO
  local t=${1:-0}
  colores_base
  if [[ -z $FIN ]]; then return 0; fi
  case $t in
    1) VERDE=$'\e[38;5;118m' AMARILLO=$'\e[38;5;190m' AZUL=$'\e[38;5;35m' MAGENTA=$'\e[38;5;72m' CIAN=$'\e[38;5;46m'
      GRIS=$'\e[38;5;71m' FIN=$'\e[0m\e[38;5;40m' ;;
    2) VERDE=$'\e[38;5;190m' AMARILLO=$'\e[38;5;226m' AZUL=$'\e[38;5;172m' MAGENTA=$'\e[38;5;208m' CIAN=$'\e[38;5;220m'
      GRIS=$'\e[38;5;136m' FIN=$'\e[0m\e[38;5;214m' ;;
    3) VERDE=$'\e[38;5;48m' AMARILLO=$'\e[38;5;227m' AZUL=$'\e[38;5;75m' MAGENTA=$'\e[38;5;201m' CIAN=$'\e[38;5;51m'
      GRIS=$'\e[38;5;103m' ;;
  esac
}
punto ajuste.tema
aplicar_tema "$REPLY"

animado() {
  local REPLY
  if [[ ! -t 0 || ! -t 1 || ${TERM:-dumb} == dumb || -n ${GB_SIN_ANIMACIONES:-} ]]; then return 1; fi
  punto ajuste.quieto
  ((REPLY == 0))
}

# Pantalla aparte para los menús: al salir, tu terminal queda como estaba.
# Las partidas usan la normal, para poder subir por el historial.
EN_PANTALLA=0
pantalla_completa() { # si|no
  if [[ $1 == si ]]; then
    if ((EN_PANTALLA)) || ! es_interactivo; then return 0; fi
    EN_PANTALLA=1
    printf '\e[?1049h'
  elif ((EN_PANTALLA)); then
    EN_PANTALLA=0
    printf '\e[?1049l'
  fi
}

# escribir_lento TEXTO: letra a letra. Cualquier tecla lo muestra entero.
escribir_lento() {
  local i texto=$1
  if ! animado; then printf '%s\n' "$texto"; return; fi
  for ((i = 0; i < ${#texto}; i++)); do
    printf '%s' "${texto:i:1}"
    if IFS= read -r -s -n 1 -t 0.012 _; then printf '%s' "${texto:i+1}"; break; fi
  done
  echo
}

# Una barra que se llena mientras se valida la misión.
efecto_comprobar() {
  local i
  if ! animado; then return 0; fi
  for ((i = 1; i <= 8; i++)); do
    printf '\r%sComprobando%s %s' "$GRIS" "$FIN" "$(barra "$i" 8 16)"
    sleep 0.04
  done
  printf '\r\e[K'
}

# Un destello que cruza la pantalla al superar algo.
destello() {
  local i ancho REPLY # quien llama conserva el suyo
  if ! animado; then return 0; fi
  medir_pantalla
  ancho=$((COLUMNAS - 1 < 72 ? COLUMNAS - 1 : 72))
  for ((i = 6; i <= ancho; i += 6)); do
    repetir "$M_HOR" "$i"
    printf '\r%s%s%s%s' "$NEGRITA" "$AMARILLO" "$REPLY" "$FIN"
    sleep 0.02
  done
  printf '\r\e[K'
}

# formatear_tiempo SEGUNDOS: deja en REPLY m:ss, o h:mm:ss.
formatear_tiempo() {
  if (($1 >= 3600)); then printf -v REPLY '%d:%02d:%02d' $(($1 / 3600)) $(($1 % 3600 / 60)) $(($1 % 60))
  else printf -v REPLY '%d:%02d' $(($1 / 60)) $(($1 % 60)); fi
}

# --- La escena de la portada: Punta Negra de noche ---
# Las ventanas encendidas son tu progreso. El faro se enciende al terminar "El faro apagado".
E_LOGO=('   ___          _     ___'
  '  | _ ) __ _ __| |_  / __|__ _ _ __  ___ ___'
  '  | _ \/ _` (_-< '"'"' \| (_ / _` | '"'"'  \/ -_|_-<'
  '  |___/\__,_/__/_||_|\___\__,_|_|_|_\___/__/')
E_FARO=('   ___   ' '  [ o ]  ' '   |#|   ' '   | |   ' '   |#|   ' '   | |   ' '  /___\  ')
E_EDIFICIOS=(4 3 4 3 3) # ventanas de cada uno: 17 en total

# preparar_escena HECHOS TOTAL: lo que no cambia entre fotogramas.
preparar_escena() {
  local n=$(($2 > 0 ? $1 * 17 / $2 : 0)) e i v=0
  # La primera luz se enciende con el primer nivel.
  if (($1 > 0 && n == 0)); then n=1; fi
  E_VENTANAS='' E_TEJADOS=''
  for e in "${E_EDIFICIOS[@]}"; do
    repetir "$TEJADO" $((e * 2 + 1))
    E_TEJADOS+="$REPLY "
    E_VENTANAS+=$GRIS$MURO$FIN
    for ((i = 0; i < e; i++)); do
      if ((v < n)); then E_VENTANAS+=$AMARILLO$VENTANA$FIN; else E_VENTANAS+=$GRIS$VENTANA$FIN; fi
      if ((i < e - 1)); then E_VENTANAS+=' '; fi
      v=$((v + 1))
    done
    E_VENTANAS+="$GRIS$MURO$FIN "
  done
  E_TEJADOS=$GRIS$E_TEJADOS$FIN
  punto aventura2
  E_FARO_OK=$((REPLY > 0))
  E_TEXTO="Punta Negra, $(date +%H:%M). El faro está apagado."
  if ((E_FARO_OK)); then E_TEXTO="Punta Negra, $(date +%H:%M). El faro da luz."; fi
}

# cielo FILA ANCHO: deja en REPLY estrellas que parpadean según FOTOGRAMA.
cielo() {
  local i s=''
  for ((i = 0; i < $2; i++)); do
    if (((i * 7 + $1 * 13) % 11 == 0)); then
      case $(((i + $1 + FOTOGRAMA) % 5)) in
        0) s+='*' ;;
        1 | 2) s+=$HUECO ;;
        *) s+='.' ;;
      esac
    else
      s+=' '
    fi
  done
  REPLY=$GRIS$s$FIN
}

# pintar_escena: 9 líneas con el logotipo, o 5 en terminales bajas (ESCENA_ALTA=0).
pintar_escena() {
  local i filas izq torre luz='' rayo_i='       ' rayo_d='' s='' mar='~~ ~  ~~~ ~ ' base
  if ((ESCENA_ALTA)); then filas=(0 1 2 3 4 5 6); else filas=(0 1 2 6); fi
  base=${#filas[@]}
  if ((E_FARO_OK)); then
    luz=$NEGRITA$AMARILLO
    case $((FOTOGRAMA % 4)) in
      0) rayo_i=$RAYO_IZQ ;;
      2) rayo_d=$RAYO_DER ;;
      3) luz=$AMARILLO ;;
    esac
  fi
  for ((i = 0; i < base; i++)); do
    torre=${E_FARO[filas[i]]}
    if ((i == base - 1)); then izq=$E_VENTANAS
    elif ((i == base - 2)); then izq=$E_TEJADOS
    elif ((ESCENA_ALTA && i > 0)); then printf -v izq '%-44s' "${E_LOGO[i - 1]}"; izq=$NEGRITA$CIAN$izq$FIN
    elif ((!ESCENA_ALTA && i == 1)); then
      medir "$E_TEXTO"
      printf -v izq '  %s%*s' "$NEGRITA$CIAN$E_TEXTO$FIN" $((42 - REPLY)) ''
    else cielo "$i" 44; izq=$REPLY; fi
    if ((i == 1)); then
      torre="  [ ${luz:-$GRIS}$LAMPARA$FIN ]  "
      s+="$izq$AMARILLO$rayo_i$FIN$torre$AMARILLO$rayo_d$FIN"
    else
      cielo $((i + 9)) 10
      s+="$izq       $torre$REPLY"
    fi
    s+=$'\e[K\n'
  done
  i=$((FOTOGRAMA % ${#mar}))
  mar=$mar$mar$mar$mar$mar$mar$mar
  s+="$AZUL${mar:i:70}$FIN"$'\e[K\n'
  if ((ESCENA_ALTA)); then s+="  $GRIS$E_TEXTO$FIN"$'\e[K\n'; fi
  printf '%s' "$s"
}

# Mientras el menú espera una tecla. Si cambia el tamaño, pide volver a pintarlo todo.
animar_escena() {
  local f=$FILAS c=$COLUMNAS
  medir_pantalla
  if ((f != FILAS || c != COLUMNAS)); then return 1; fi
  FOTOGRAMA=$((FOTOGRAMA + 1))
  printf '\e7\e[H%s\e8' "$(pintar_escena)"$'\n'
}

# La primera vez cuenta dónde estás; después, solo una línea al día.
intro() {
  local dia
  if ! es_interactivo; then return 0; fi
  dia=$(hoy)
  punto intro.dia
  if ((REPLY == dia)); then return 0; fi
  if ((REPLY == 0)); then
    limpiar
    printf '\n\n%s' "$GRIS"
    escribir_lento '  $ ssh punta-negra'
    escribir_lento '  Conectando...'
    printf '%s\n' "$FIN"
    escribir_lento '  Punta Negra. Un puerto pequeño, un faro y un único servidor.'
    escribir_lento '  Nadie recuerda quién lo montó. Desde hoy, es cosa tuya.'
    echo
    escribir_lento '  Cada nivel que superes encenderá una luz del puerto.'
    pausa
  elif animado; then
    limpiar
    printf '\n\n%s' "$GRIS"
    escribir_lento '  $ ssh punta-negra'
    escribir_lento "  Último acceso: hace $(dias $((dia - REPLY)))."
    printf '%s' "$FIN"
    IFS= read -r -s -n 1 -t 0.6 _
  fi
  guardar intro.dia "$dia"
}

# --- Ajustes ---
ver_ajustes() {
  local i tema quieto marcada=''
  PAUSAR=0
  while true; do
    punto ajuste.tema; tema=$REPLY
    punto ajuste.quieto; quieto=$REPLY
    limpiar
    titulo Ajustes
    nuevo_menu
    for i in "${!TEMAS[@]}"; do
      if ((i == tema)); then agregar $((i + 1)) "$VERDE$SI Tema ${TEMAS[i]%%|*}$FIN" "${TEMAS[i]#*|}"
      else agregar $((i + 1)) "  Tema ${TEMAS[i]%%|*}" "$GRIS${TEMAS[i]#*|}$FIN"; fi
    done
    agregar '' ''
    if ((quieto)); then agregar 5 '  Animaciones' "${GRIS}no$FIN"; else agregar 5 "$VERDE$SI Animaciones$FIN" sí; fi
    agregar 0 Volver
    elegir "${marcada:-$((tema + 1))}" 6 || return 0
    case $ELEGIDA in
      0) return 0 ;;
      [1-4]) guardar ajuste.tema $((ELEGIDA - 1)); aplicar_tema $((ELEGIDA - 1)) ;;
      5) guardar ajuste.quieto $((!quieto)) ;;
    esac
    marcada=$ELEGIDA
  done
}
