# shellcheck shell=bash
# Examen: 10 preguntas (30 puntos), 4 retos (20), 2 misiones (30) y 1 taller (20).

MINUTOS_EXAMEN=30

tiempo_agotado() { (($(date +%s) >= GB_LIMITE)); }

jugar_examen() {
  local i n=0 nota=0 total op repasar=() indices=() historial='' mensaje
  titulo "Examen" "$MINUTOS_EXAMEN minutos"
  echo "10 preguntas, 4 retos, 2 misiones y 1 script roto, en $MINUTOS_EXAMEN minutos y sin pistas."
  echo "Se aprueba con 50 de 100. Si sales de las preguntas o los retos, el examen no cuenta."
  read -r -p 'Pulsa Enter para empezar (q para volver)... ' op || { echo; return 1; }
  if [[ $op == q ]]; then return 1; fi
  # Los procesos de la partida también ven estas dos variables.
  local -x GB_EXAMEN=1 GB_LIMITE=$(($(date +%s) + MINUTOS_EXAMEN * 60))

  # 1. Preguntas
  total=$((${#PREGUNTAS[@]} / 6))
  for ((i = 0; i < total; i++)); do indices+=("$i"); done
  barajar "${indices[@]}"
  indices=("${BARAJADO[@]:0:10}")
  for i in "${indices[@]}"; do
    if tiempo_agotado; then break; fi
    n=$((n + 1))
    marcador "Pregunta $n/10" "$nota" "$historial" 10
    preguntar "$i" || { aviso "Examen abandonado."; return 1; }
    historial+="$ACIERTO"
    if ((ACIERTO)); then
      nota=$((nota + 3))
    else
      anotar_respuesta "$i" 0
      repasar+=("Quiz: ${PREGUNTAS[i * 6]}")
    fi
  done

  # 2. Retos
  if ! tiempo_agotado; then
    # shellcheck disable=SC2034
    local RETOS_POR_PARTIDA=4 SIN_RECORD=1
    jugar_contrarreloj || { aviso "Examen abandonado."; return 1; }
    nota=$((nota + 5 * (4 - ${#RETOS_FALLADOS[@]})))
    for i in "${RETOS_FALLADOS[@]}"; do repasar+=("Reto: ${RETOS[i * 2]}"); done
  fi

  # 3. Misiones y taller
  indices=()
  for ((i = 1; i <= TOTAL_MISIONES; i++)); do
    if disponible_mision "$i"; then indices+=("$i"); fi
  done
  barajar "${indices[@]}"
  for i in "${BARAJADO[@]:0:2}"; do
    if ! tiempo_agotado && jugar_mision "$i"; then
      nota=$((nota + 15))
    else
      repasar+=("Misión $i: ${NOMBRES[i]}")
    fi
  done
  i=$((RANDOM % TOTAL_TALLER + 1))
  if ! tiempo_agotado && jugar_arreglo "$i"; then
    nota=$((nota + 20))
  else
    repasar+=("Taller $i: ${T_NOMBRES[i]}")
  fi

  mensaje="$NEGRITA$VERDE¡Aprobado!$FIN"
  if ((nota < 50)); then mensaje="Todavía no. Repasa y vuelve a intentarlo."; fi
  pantalla_final Nota "$nota" 100 "$(leer_punto examen)" "$mensaje"
  if tiempo_agotado; then aviso "Se acabó el tiempo: lo que faltaba cuenta como fallado."; fi
  guardar_max examen "$nota"
  anotar_racha
  if ((${#repasar[@]})); then
    seccion 'Para repasar'
    printf '  - %s\n' "${repasar[@]}"
  fi
  GB_EXAMEN=''
  cerrar_partida
}
