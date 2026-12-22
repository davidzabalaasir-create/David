# shellcheck shell=bash disable=SC2034
# Reto del día y repaso de fallos.

# --- Reto del día: el mismo para todas las personas con la misma versión ---
# No usa RANDOM: su secuencia cambia entre versiones de Bash.
PRIMER_RETO=20808 # el día anterior al reto número 1 (22 de diciembre de 2026)
PREGUNTAS_DEL_DIA=3 RETOS_DEL_DIA=2

# barajar_fijo SEMILLA ELEMENTOS...: como barajar, pero siempre igual para esa semilla.
barajar_fijo() {
  local s=$((($1 * 7919 + 12345) & 0x7fffffff)) i j t
  shift
  BARAJADO=("$@")
  for ((i = ${#BARAJADO[@]} - 1; i > 0; i--)); do
    s=$(((s * 1103515245 + 12345) & 0x7fffffff))
    j=$(((s >> 12) % (i + 1)))
    t=${BARAJADO[i]} BARAJADO[i]=${BARAJADO[j]} BARAJADO[j]=$t
  done
}
# del_dia DÍA TOTAL CUÁNTOS: deja en ELEGIDOS los índices de ese día. No se repiten
# hasta que han salido todos.
del_dia() {
  local vueltas=$(($2 / $3)) indices=() i
  for ((i = 0; i < $2; i++)); do indices+=("$i"); done
  barajar_fijo "$(($1 / vueltas * 1000 + $2))" "${indices[@]}"
  ELEGIDOS=("${BARAJADO[@]:$1 % vueltas * $3:$3}")
}

detalle_reto() {
  if (($(leer_punto reto.ultimo) == $(hoy))); then detalle_texto "hecho hoy: $(leer_punto reto.puntos)/100"; else printf '%sel de hoy te espera%s' "$AMARILLO" "$FIN"; fi
}

# El resultado se puede copiar: sin marcos, sin colores y sin contar las respuestas.
texto_para_compartir() {
  local serie i linea='' fecha dia
  dia=$(leer_punto reto.ultimo)
  serie=$(leer_punto reto.serie) # un 1 delante para no perder los ceros
  serie=${serie:1}
  TZ=UTC printf -v fecha '%(%Y-%m-%d)T' $((dia * 86400))
  for ((i = 0; i < ${#serie}; i++)); do
    if ((i == PREGUNTAS_DEL_DIA)); then linea+=' '; fi
    if [[ ${serie:i:1} == 1 ]]; then linea+=$BLOQUE_SI; else linea+=$BLOQUE_NO; fi
  done
  printf 'BashGames · Reto %d (%s)\n%s  %d/100\nRacha: %s\n' $((dia - PRIMER_RETO)) "$fecha" "$linea" "$(leer_punto reto.puntos)" "$(dias "$(leer_racha)")"
}

jugar_reto_del_dia() {
  local dia preguntas retos i n=0 puntos=0 historial='' total=$((PREGUNTAS_DEL_DIA + RETOS_DEL_DIA)) anterior
  dia=$(hoy)
  titulo "Reto del día" "Número $((dia - PRIMER_RETO))"
  if (($(leer_punto reto.ultimo) == dia)); then
    echo "Ya has jugado el de hoy. Mañana hay otro. Tu resultado, para compartir:"
    echo
    texto_para_compartir
    return 0
  fi
  del_dia "$dia" $((${#PREGUNTAS[@]} / 6)) "$PREGUNTAS_DEL_DIA"; preguntas=("${ELEGIDOS[@]}")
  del_dia "$dia" $((${#RETOS[@]} / 2)) "$RETOS_DEL_DIA"; retos=("${ELEGIDOS[@]}")
  echo "$PREGUNTAS_DEL_DIA preguntas y $RETOS_DEL_DIA retos de $SEGUNDOS_POR_RETO s, iguales para todos. Un intento al día."
  echo "Vale 20 puntos cada uno. En los retos, cuanto más rápido, más puntos. q para salir."
  echo
  comandos_de_retos "${retos[@]}"
  read -r -p 'Pulsa Enter para empezar... ' || { echo; return 1; }
  clasificar_preguntas
  for i in "${preguntas[@]}"; do
    n=$((n + 1))
    marcador "Reto del día $n/$total" "$puntos" "$historial" "$total"
    preguntar "$i" || { aviso "Reto abandonado: puedes volver a empezarlo hoy."; return 1; }
    if ((!ACIERTO)) || [[ " ${ADELANTADAS[*]} " != *" $i "* ]]; then anotar_respuesta "$i" "$ACIERTO"; fi
    puntos=$((puntos + ACIERTO * 20)) historial+="$ACIERTO"
  done
  crear_partida
  (cd "$GB_DIR" && preparar_contrarreloj)
  for i in "${retos[@]}"; do
    n=$((n + 1))
    marcador "Reto del día $n/$total" "$puntos" "$historial" "$total"
    jugar_reto "$i" || { aviso "Reto abandonado: puedes volver a empezarlo hoy."; terminar_partida; return 1; }
    puntos=$((puntos + GANADO / 5)) historial+=$((GANADO > 0))
    printf '  Una solución: %s\n' "${RETOS[i * 2 + 1]}"
  done
  terminar_partida
  anterior=$(leer_punto reto)
  guardar reto.ultimo "$dia"
  guardar reto.puntos "$puntos"
  guardar reto.serie "1$historial"
  guardar reto.hechos $(($(leer_punto reto.hechos) + 1))
  guardar_max reto "$puntos"
  anotar_racha
  pantalla_final 'Reto del día' "$puntos" 100 "$anterior"
  seccion 'Para compartir'
  texto_para_compartir
  echo
  cerrar_partida
}

# --- Fallos: cuántas veces se ha fallado cada pregunta (q) o reto (r) ---
# Cada acierto posterior quita uno. Con 3 como tope, siempre se puede salir de la lista.
anotar_fallo() { # q.N|r.N ACERTADO(1/0)
  local n
  if [[ -n ${SIN_FALLOS:-} ]]; then return 0; fi
  punto "fallos.$1"
  n=$REPLY
  if (($2 && n == 0)); then return 0; fi
  if ((!$2)); then guardar "fallos.$1" $((n < 3 ? n + 1 : 3)); return 0; fi
  guardar "fallos.$1" $((n - 1))
  if ((n == 1)); then guardar fallos.superados $(($(leer_punto fallos.superados) + 1)); fi
}
# peores q|r TOTAL: deja en PEORES los índices con fallos, de más a menos.
peores() {
  local i lista=()
  for ((i = 0; i < $2; i++)); do
    punto "fallos.$1.$i"
    if ((REPLY > 0)); then lista+=("$REPLY $i"); fi
  done
  PEORES=()
  if ((${#lista[@]})); then mapfile -t PEORES < <(printf '%s\n' "${lista[@]}" | sort -k1,1nr -k2,2n | sed 's/.* //'); fi
}
buscar_fallos() {
  peores q $((${#PREGUNTAS[@]} / 6)); FALLOS_Q=("${PEORES[@]}")
  peores r $((${#RETOS[@]} / 2)); FALLOS_R=("${PEORES[@]}")
}
detalle_fallos() {
  local n
  buscar_fallos
  n=$((${#FALLOS_Q[@]} + ${#FALLOS_R[@]}))
  if ((n)); then printf '%s%d por superar%s' "$AMARILLO" "$n" "$FIN"; else detalle_texto 'lo que más se te resiste'; fi
}

# Los niveles superados con más pistas: "puntos orden número", de menos a más puntos.
niveles_flojos() {
  local fila orden detalle clave total n
  for fila in "${JUEGOS[@]}"; do
    IFS='|' read -r _ orden _ detalle <<< "$fila"
    if [[ $detalle != niveles\ * ]]; then continue; fi
    read -r _ clave total <<< "$detalle"
    for ((n = 1; n <= total; n++)); do
      punto "$clave.$n"
      if ((REPLY > 0 && REPLY < 100)); then echo "$REPLY $orden $n"; fi
    done
  done | sort -s -k1,1n | head -n 8
}

jugar_fallos() {
  local flojos=() i p orden n pendientes
  # shellcheck disable=SC2034
  PAUSAR=0
  while true; do
    limpiar
    buscar_fallos
    pendientes=$((${#FALLOS_Q[@]} + ${#FALLOS_R[@]}))
    mapfile -t flojos < <(niveles_flojos)
    titulo 'Repaso de fallos' "$pendientes por superar"
    if ((pendientes + ${#flojos[@]} == 0)); then
      echo "Nada que repasar. Aquí aparecerá lo que falles en el quiz y los retos, y los"
      echo "niveles que superes con pistas."
      pausa
      return 0
    fi
    echo "Cada acierto borra un fallo. Los niveles salen de la lista al llegar a 100."
    echo
    nuevo_menu
    if ((pendientes)); then
      ANCHO_OPCION=40 agregar r 'Repasar preguntas y retos' "${AMARILLO}preguntas: ${#FALLOS_Q[@]} · retos: ${#FALLOS_R[@]}$FIN"
    fi
    for i in "${!flojos[@]}"; do
      read -r p orden n <<< "${flojos[i]}"
      ANCHO_OPCION=40 agregar $((i + 1)) "$(nombre_paso "$orden:$n")" "$AMARILLO$(estrellas "$p")$FIN $GRIS$orden $n · $p/100$FIN"
    done
    agregar 0 Volver
    elegir "$( ((pendientes)) && echo r || echo 1)" 8 || return 0
    case $ELEGIDA in
      0) return 0 ;;
      '') ;;
      r) serie_de_fallos ;;
      *) read -r p orden n <<< "${flojos[ELEGIDA - 1]}"; abrir_juego "$orden" "$n"; PAUSAR=0 ;;
    esac
    pausa
  done
}

# Hasta 5 preguntas y 3 retos, empezando por los más fallados.
serie_de_fallos() {
  local preguntas=("${FALLOS_Q[@]:0:5}") retos=("${FALLOS_R[@]:0:3}") i n=0 bien_hechos=0 historial='' total
  total=$((${#preguntas[@]} + ${#retos[@]}))
  if ((${#retos[@]})); then
    echo "Los comandos de los retos, para refrescarlos antes de empezar:"
    comandos_de_retos "${retos[@]}"
    read -r -p 'Pulsa Enter para empezar... ' || { echo; return 1; }
  fi
  for i in "${preguntas[@]}"; do
    n=$((n + 1))
    marcador "Repaso $n/$total" $((bien_hechos * 10)) "$historial" "$total"
    preguntar "$i" || { aviso "Repaso abandonado. Lo que has acertado ya cuenta."; return 1; }
    bien_hechos=$((bien_hechos + ACIERTO)) historial+="$ACIERTO"
  done
  if ((${#retos[@]})); then
    crear_partida
    (cd "$GB_DIR" && preparar_contrarreloj)
    for i in "${retos[@]}"; do
      n=$((n + 1))
      marcador "Repaso $n/$total" $((bien_hechos * 10)) "$historial" "$total"
      jugar_reto "$i" || { aviso "Repaso abandonado. Lo que has acertado ya cuenta."; terminar_partida; return 1; }
      bien_hechos=$((bien_hechos + (GANADO > 0))) historial+=$((GANADO > 0))
      printf '  Una solución: %s\n' "${RETOS[i * 2 + 1]}"
    done
    terminar_partida
  fi
  buscar_fallos
  pantalla_final 'Repaso' $((bien_hechos * 10)) $((total * 10)) '' "Quedan ${#FALLOS_Q[@]} preguntas y ${#FALLOS_R[@]} retos por superar."
  anotar_racha
  anunciar_logros
}
