# shellcheck shell=bash disable=SC2034
# Duelo: dos personas, un teclado y los mismos retos del contrarreloj.

RONDAS_DUELO=4

jugar_duelo() {
  local nombres=() puntos=(0 0) indices=() ronda i j t quien SIN_FALLOS=1 # juegan dos: no dice qué se te resiste a ti
  titulo "Duelo"
  echo "$RONDAS_DUELO rondas. Resolvéis el mismo reto por turnos: cuanto más rápido, más puntos."
  echo "Quien no juega no puede mirar. Escribe q para abandonar."
  echo
  for j in 1 2; do
    read -r -p "Nombre del jugador $j: " t || { echo; return 1; }
    nombres+=("${t:-Jugador $j}")
  done
  for ((i = 0; i < ${#RETOS[@]} / 2; i++)); do indices+=("$i"); done
  barajar "${indices[@]}"
  indices=("${BARAJADO[@]:0:RONDAS_DUELO}")
  echo
  comandos_de_retos "${indices[@]}"
  pausa
  crear_partida
  (cd "$GB_DIR" && preparar_contrarreloj)

  for ((ronda = 0; ronda < RONDAS_DUELO; ronda++)); do
    i=${indices[ronda]}
    for j in 0 1; do
      quien=$(((ronda + j) % 2)) # en cada ronda empieza una persona distinta
      limpiar_todo
      titulo "Turno de ${nombres[quien]}" "Ronda $((ronda + 1)) de $RONDAS_DUELO"
      read -r -p "${nombres[quien]}, pulsa Enter cuando nadie más mire... " _ || { echo; terminar_partida; return 1; }
      jugar_reto "$i" || { aviso "Duelo abandonado."; terminar_partida; return 1; }
      puntos[quien]=$((puntos[quien] + GANADO))
      pausa
    done
    limpiar_todo
    titulo Marcador "Ronda $((ronda + 1)) de $RONDAS_DUELO"
    for j in 0 1; do opcion '' "${nombres[j]}" "$(barra "${puntos[j]}" $((RONDAS_DUELO * 100)) 20) ${puntos[j]}"; done
    printf '\n  %s\n  Una solución: %s\n' "${RETOS[i * 2]}" "${RETOS[i * 2 + 1]}"
    pausa
  done
  terminar_partida
  if ((puntos[0] == puntos[1])); then
    COLOR_MARCO=$AMARILLO titulo "¡Empate a ${puntos[0]}!" "$ESTRELLA$ESTRELLA$ESTRELLA"
  else
    quien=$((puntos[1] > puntos[0]))
    COLOR_MARCO=$AMARILLO titulo "¡Gana ${nombres[quien]}! ${puntos[quien]} a ${puntos[1 - quien]}" "$ESTRELLA$ESTRELLA$ESTRELLA"
  fi
  guardar duelo 1
  anotar_racha
  cerrar_partida
}
