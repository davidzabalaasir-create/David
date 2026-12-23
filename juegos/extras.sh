# shellcheck shell=bash disable=SC2034
# Sesión diaria, chuleta y logros. Todo sale del progreso guardado.

# --- Sesión diaria: 5 preguntas y 3 retos, sin récords ---
jugar_diario() {
  # Bash usa ámbito dinámico: los juegos llamados desde aquí ven estos valores.
  # shellcheck disable=SC2034
  local PREGUNTAS_POR_PARTIDA=5 RETOS_POR_PARTIDA=3 SIN_RECORD=1
  titulo "Sesión diaria"
  if (( $(leer_punto diario.ultimo) == $(hoy) )); then echo "Ya la hiciste hoy, pero puedes repetirla."; fi
  jugar_quiz || return 1
  jugar_contrarreloj || return 1
  guardar diario.ultimo "$(hoy)"
  anotar_racha
  COLOR_MARCO=$VERDE titulo '¡Sesión completada! Vuelve mañana.' "Racha: $(dias "$(leer_racha)")"
  SIN_RECORD=''
  cerrar_partida
}

# --- Chuleta: solo contiene lo que ya has resuelto ---
apuntes() {
  local n
  for ((n = 1; n <= TOTAL_INICIO; n++)); do
    if (( $(leer_punto "inicio.$n") == 0 )); then continue; fi
    printf '%s\0' "$(mostrar_apunte "${I_NOMBRES[n]}" "${I_SOLUCIONES[n]}" "${I_LECCIONES[n]}")"
  done
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do
    if (( $(leer_punto "mision.$n") == 0 )); then continue; fi
    printf '%s\0' "$(mostrar_apunte "${NOMBRES[n]}" "${SOLUCIONES[n]}" "${LECCIONES[n]}")"
  done
  for ((n = 1; n <= TOTAL_TALLER; n++)); do
    if (( $(leer_punto "taller.$n") == 0 )); then continue; fi
    printf '%s\0' "$(mostrar_apunte "Taller: ${T_NOMBRES[n]}" "${T_SOLUCIONES[n]}" "${T_LECCIONES[n]}")"
  done
  for ((n = 1; n <= TOTAL_PERMISOS; n++)); do
    if (( $(leer_punto "permisos.$n") == 0 )); then continue; fi
    printf '%s\0' "$(apunte_archivo "${P_ARCHIVOS[n]}" Permisos)"
  done
  for ((n = 1; n <= TOTAL_GIT; n++)); do
    if (( $(leer_punto "git.$n") == 0 )); then continue; fi
    printf '%s\0' "$(apunte_archivo "${G_ARCHIVOS[n]}" Git)"
  done
  for ((n = 1; n <= TOTAL_SISTEMAS; n++)); do
    if (( $(leer_punto "sistemas.$n") == 0 )); then continue; fi
    printf '%s\0' "$(apunte_archivo "${S_ARCHIVOS[n]}" Sistemas)"
  done
  for ((n = 1; n <= TOTAL_SEGURIDAD; n++)); do
    if (( $(leer_punto "seguridad.$n") == 0 )); then continue; fi
    printf '%s\0' "$(apunte_archivo "${SG_ARCHIVOS[n]}" Seguridad)"
  done
  for ((n = 1; n <= TOTAL_DOCKER; n++)); do
    if (( $(leer_punto "docker.$n") == 0 )); then continue; fi
    printf '%s\0' "$(apunte_archivo "${D_ARCHIVOS[n]}" Docker)"
  done
}

ver_chuleta() { # [PALABRA]
  local bloque busca=${1:-} n=0
  titulo "Tu chuleta${busca:+ · $busca}"
  while IFS= read -r -d '' bloque; do
    if [[ ${bloque,,} != *"${busca,,}"* ]]; then continue; fi
    printf '%s\n\n' "$bloque"
    n=$((n + 1))
  done < <(apuntes)
  if ((n == 0)); then
    if [[ -n $busca ]]; then echo "No hay apuntes sobre \"$busca\"."; else echo "Está vacía: se llena al completar misiones y arreglos del taller."; fi
  fi
}

# --- Logros ---
LOGROS=(
  'Primer paso|completa una misión'
  'A medio camino|completa la mitad de las misiones'
  'Maestría|completa todas las misiones'
  'Sin ayuda|10 misiones sin pistas'
  'Mecánica fina|arregla todos los scripts del taller'
  'Memoria de elefante|20 preguntas acertadas en 3 repasos seguidos'
  'Pleno|100 puntos en un quiz'
  'A toda velocidad|700 puntos en el contrarreloj'
  'Cazafantasmas|termina la aventura'
  'Constancia|7 días de racha'
  'Buenos cimientos|completa los primeros pasos'
  'Conectado|completa las 6 misiones de red'
  'Notable|70 o más en el examen'
  'Guardián|completa los permisos especiales'
  'Viajero del tiempo|completa las misiones de Git'
  'Farero|termina la segunda aventura'
  'Cara a cara|juega un duelo'
  'Autor|crea y prueba una misión propia'
  'Al mando|completa la administración de sistemas'
  'Estibador|completa las misiones de Docker'
  'Fin de la historia|termina el modo historia'
  'Con diploma|consigue tu certificado'
  'Puerta blindada|completa las misiones de SSH y cortafuegos'
  'Cazador de intrusos|termina la tercera aventura'
  'Cita diaria|completa 7 retos del día'
  'A la segunda|supera 10 fallos en el repaso'
  'Primera guardia|resuelve un simulacro de avería'
  'Bombero|resuelve las 9 averías distintas')

# Deja en CUMPLIDOS un 1 o un 0 por cada logro, en el mismo orden.
calcular_logros() {
  local n hechas=0 perfectas=0 arreglos pasos permisos git sistemas docker seguridad averias firmes=0 red=0
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do
    punto "mision.$n"
    hechas=$((hechas + (REPLY > 0))) perfectas=$((perfectas + (REPLY == 100)))
    red=$((red + (n >= 23 && n <= 28 && REPLY > 0)))
  done
  for ((n = 0; n < ${#PREGUNTAS[@]} / 6; n++)); do punto "repaso.$n.caja"; firmes=$((firmes + (REPLY >= 3))); done
  contar_hechos taller "$TOTAL_TALLER"; arreglos=$HECHOS
  contar_hechos inicio "$TOTAL_INICIO"; pasos=$HECHOS
  contar_hechos permisos "$TOTAL_PERMISOS"; permisos=$HECHOS
  contar_hechos git "$TOTAL_GIT"; git=$HECHOS
  contar_hechos sistemas "$TOTAL_SISTEMAS"; sistemas=$HECHOS
  contar_hechos docker "$TOTAL_DOCKER"; docker=$HECHOS
  contar_hechos seguridad "$TOTAL_SEGURIDAD"; seguridad=$HECHOS
  contar_averias; averias=$REPLY
  CUMPLIDOS=($((hechas > 0)) $((hechas * 2 >= TOTAL_MISIONES)) $((hechas == TOTAL_MISIONES))
    $((perfectas >= 10)) $((arreglos == TOTAL_TALLER)) $((firmes >= 20))
    $(($(leer_punto quiz) == 100)) $(($(leer_punto contrarreloj) >= 700))
    $(($(leer_punto aventura) > 0)) $(($(leer_punto racha.max) >= 7))
    $((pasos == TOTAL_INICIO)) $((red == 6)) $(($(leer_punto examen) >= 70))
    $((permisos == TOTAL_PERMISOS)) $((git == TOTAL_GIT)) $(($(leer_punto aventura2) > 0))
    $(($(leer_punto duelo) > 0)) $(($(leer_punto autor) > 0))
    $((sistemas == TOTAL_SISTEMAS)) $((docker == TOTAL_DOCKER)) $(($(leer_punto historia) > 0))
    $(($(leer_punto certificado) > 0)) $((seguridad == TOTAL_SEGURIDAD))
    $(($(leer_punto aventura3) > 0)) $(($(leer_punto reto.hechos) >= 7)) $(($(leer_punto fallos.superados) >= 10))
    $(($(leer_punto averia) > 0)) $((averias == TOTAL_AVERIAS)))
  # Un logro conseguido no se pierde aunque después se añadan niveles.
  for n in "${!CUMPLIDOS[@]}"; do
    if (($(leer_punto "logro.$n") > 0)); then CUMPLIDOS[n]=1; fi
  done
}

# Deja en REPLY cuántos hay cumplidos (después de calcular_logros).
contar_logros() {
  local c
  REPLY=0
  for c in "${CUMPLIDOS[@]}"; do REPLY=$((REPLY + c)); done
}

ver_logros() {
  local i
  calcular_logros
  contar_logros
  seccion "Logros · $REPLY/${#LOGROS[@]}"
  for i in "${!LOGROS[@]}"; do
    if ((CUMPLIDOS[i])); then
      opcion "$ESTRELLA" "$AMARILLO${LOGROS[i]%%|*}$FIN" "${LOGROS[i]#*|}"
    else
      opcion "$SIN_ESTRELLA" "$GRIS${LOGROS[i]%%|*}$FIN" "$GRIS${LOGROS[i]#*|}$FIN"
    fi
  done
}

# Avisa una sola vez de cada logro nuevo.
anunciar_logros() {
  local i
  calcular_logros
  for i in "${!LOGROS[@]}"; do
    if ((CUMPLIDOS[i])) && (( $(leer_punto "logro.$i") == 0 )); then
      aviso "$ESTRELLA Logro desbloqueado: ${LOGROS[i]%%|*} (${LOGROS[i]#*|})"
      guardar "logro.$i" 1
    fi
  done
}
