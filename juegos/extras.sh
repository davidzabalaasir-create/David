# shellcheck shell=bash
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
  bien "¡Sesión completada! Racha: $(leer_racha) día(s). Vuelve mañana."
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
  'Notable|70 o más en el examen')

# Deja en CUMPLIDOS un 1 o un 0 por cada logro, en el mismo orden.
calcular_logros() {
  local n p hechas=0 perfectas=0 arreglos=0 firmes=0 pasos=0 red=0
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do
    p=$(leer_punto "mision.$n")
    hechas=$((hechas + (p > 0))) perfectas=$((perfectas + (p == 100)))
    red=$((red + (n >= 23 && n <= 28 && p > 0)))
  done
  for ((n = 1; n <= TOTAL_TALLER; n++)); do arreglos=$((arreglos + ($(leer_punto "taller.$n") > 0))); done
  for ((n = 1; n <= TOTAL_INICIO; n++)); do pasos=$((pasos + ($(leer_punto "inicio.$n") > 0))); done
  for ((n = 0; n < ${#PREGUNTAS[@]} / 6; n++)); do firmes=$((firmes + ($(leer_punto "repaso.$n.caja") >= 3))); done
  CUMPLIDOS=($((hechas > 0)) $((hechas * 2 >= TOTAL_MISIONES)) $((hechas == TOTAL_MISIONES))
    $((perfectas >= 10)) $((arreglos == TOTAL_TALLER)) $((firmes >= 20))
    $(($(leer_punto quiz) == 100)) $(($(leer_punto contrarreloj) >= 700))
    $(($(leer_punto aventura) > 0)) $(($(leer_punto racha.max) >= 7))
    $((pasos == TOTAL_INICIO)) $((red == 6)) $(($(leer_punto examen) >= 70)))
}

ver_logros() {
  local i
  calcular_logros
  printf '\n%sLogros%s\n' "$NEGRITA" "$FIN"
  for i in "${!LOGROS[@]}"; do
    if ((CUMPLIDOS[i])); then
      printf '%s  ★ %s%s: %s\n' "$AMARILLO" "${LOGROS[i]%%|*}" "$FIN" "${LOGROS[i]#*|}"
    else
      printf '  ☆ %s: %s\n' "${LOGROS[i]%%|*}" "${LOGROS[i]#*|}"
    fi
  done
}

# Avisa una sola vez de cada logro nuevo.
anunciar_logros() {
  local i
  calcular_logros
  for i in "${!LOGROS[@]}"; do
    if ((CUMPLIDOS[i])) && (( $(leer_punto "logro.$i") == 0 )); then
      aviso "★ Logro desbloqueado: ${LOGROS[i]%%|*} (${LOGROS[i]#*|})"
      guardar "logro.$i" 1
    fi
  done
}
