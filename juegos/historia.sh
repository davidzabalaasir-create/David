# shellcheck shell=bash
# Modo historia: una campaña que une todos los juegos. Un paso está hecho
# si ya completaste ese nivel, lo jugaras desde donde lo jugaras.

H_TITULOS=('' 'El primer día' 'La primera guardia' 'Casa en orden' 'La auditoría' 'En equipo'
  'Que se haga solo' 'Todo conectado' 'La noche del fantasma')

H_TEXTOS=(''
'Empiezas en Punta Negra, una empresa pequeña con un único servidor. Nadie recuerda
quién lo montó. Tu jefa, Elvira, te da una silla, un café y una terminal:
"Primero, aprende a moverte. Y no borres nada".'
'Tu primera guardia. La web va lenta y los registros crecen sin parar. No hay nadie
más en el edificio: toca leer, contar y descubrir qué está pasando.'
'El susto pasó, pero has visto el desorden: archivos temporales por todas partes,
permisos puestos a ojo y ninguna copia de seguridad. Elvira firma: "Arréglalo".'
'Una carta del auditor: vienen el lunes. Quieren saber quién puede entrar, qué
programas tienen permisos especiales y por qué hay cuentas sin contraseña.'
'Contratan a dos personas más y todos tocáis los mismos scripts. A la tercera vez
que alguien pisa el trabajo de otro, decides poner orden: Git.'
'Llevas una semana haciendo copias a mano, de madrugada. Se acabó: si una tarea se
repite, que la haga la máquina, y que avise cuando falle.'
'La empresa crece: ahora hay una API, contenedores y servicios que hablan entre sí.
Cuando algo falla, el problema puede estar en cualquier punto del camino.'
'3:07 de la madrugada. Suena el teléfono. El servidor responde solo, y no hay nadie
conectado. Todo lo que has aprendido era para esta noche.')

# Pasos de cada capítulo: JUEGO:NIVEL (o solo JUEGO).
H_PASOS=(''
  'inicio:1 inicio:2 inicio:3 inicio:4 inicio:5 inicio:6 inicio:7'
  'inicio:8 inicio:9 inicio:10 misiones:1 misiones:5'
  'misiones:4 misiones:6 misiones:9 permisos:1 permisos:2 permisos:3'
  'sistemas:1 sistemas:2 permisos:4 permisos:5 permisos:6 permisos:8 sistemas:6'
  'git:1 git:2 git:3 git:4 taller:1 taller:5'
  'misiones:10 sistemas:3 sistemas:4 sistemas:7 misiones:22 taller:8'
  'misiones:24 misiones:26 sistemas:5 docker:1 docker:2 docker:4 aventura:2'
  'seguridad:5 seguridad:6 seguridad:8 aventura:1 examen')

H_FINAL='Amanece. El canal ha callado, el faro da vueltas y los registros vuelven a ser
aburridos, que es como deben ser. Elvira deja un café en tu mesa y una placa con tu
nombre. Debajo pone: "Administración de sistemas". Te la has ganado.'

# Los pasos que este equipo no puede jugar se saltan.
paso_disponible() { # JUEGO:NIVEL
  case $1 in
    git:*) command -v git > /dev/null ;;
    docker:*) disponible_docker ;;
    misiones:*) disponible_mision "${1#*:}" ;;
    aventura:2) disponible_red ;;
  esac
}
paso_hecho() {
  case $1 in
    misiones:*) punto "mision.${1#*:}" ;;
    aventura:1) punto aventura ;;
    aventura:2) punto aventura2 ;;
    examen) punto examen; ((REPLY >= 50)); return ;;
    *) punto "${1/:/.}" ;;
  esac
  ((REPLY > 0))
}
nombre_paso() {
  local n=${1#*:}
  case $1 in
    inicio:*) echo "${I_NOMBRES[n]}" ;;
    misiones:*) echo "${NOMBRES[n]}" ;;
    taller:*) echo "Taller: ${T_NOMBRES[n]}" ;;
    git:*) echo "${G_NOMBRES[n]}" ;;
    permisos:*) echo "${P_NOMBRES[n]}" ;;
    sistemas:*) echo "${S_NOMBRES[n]}" ;;
    seguridad:*) echo "${SG_NOMBRES[n]}" ;;
    docker:*) echo "${D_NOMBRES[n]}" ;;
    aventura:1) echo 'Aventura: El servidor fantasma' ;;
    aventura:2) echo 'Aventura: El faro apagado' ;;
    examen) echo 'Examen: aprueba con 50 o más' ;;
  esac
}

# Deja en H_HECHOS y H_TOTAL los pasos de un capítulo, y en H_PROXIMO el que toca.
contar_capitulo() {
  local paso
  H_HECHOS=0 H_TOTAL=0 H_PROXIMO=''
  for paso in ${H_PASOS[$1]}; do
    if paso_hecho "$paso"; then
      H_HECHOS=$((H_HECHOS + 1))
    elif paso_disponible "$paso"; then
      H_PROXIMO=${H_PROXIMO:-$paso}
    else
      continue
    fi
    H_TOTAL=$((H_TOTAL + 1))
  done
}
# Deja en H_CAPITULO el primer capítulo con algo pendiente (vacío si no queda ninguno).
capitulo_actual() {
  local c
  for ((c = 1; c < ${#H_TITULOS[@]}; c++)); do
    contar_capitulo "$c"
    if [[ -n $H_PROXIMO ]]; then H_CAPITULO=$c; return; fi
  done
  H_CAPITULO=''
}

ver_capitulo() {
  local paso marca
  contar_capitulo "$1"
  titulo "Capítulo $1 · ${H_TITULOS[$1]}" "$H_HECHOS/$H_TOTAL"
  if (($(leer_punto "historia.leido.$1"))); then
    printf '%s\n\n' "${H_TEXTOS[$1]}"
  else
    escribir_lento "${H_TEXTOS[$1]}"
    echo
    guardar "historia.leido.$1" 1
  fi
  for paso in ${H_PASOS[$1]}; do
    if paso_hecho "$paso"; then marca="$VERDE $SI "
    elif [[ $paso == "$H_PROXIMO" ]]; then marca="$NEGRITA$AMARILLO $SIGUE "
    elif paso_disponible "$paso"; then marca="$GRIS $HUECO $FIN"
    else marca="$GRIS - "; fi
    printf '  %s%s%s\n' "$marca" "$(nombre_paso "$paso")" "$FIN"
  done
}

jugar_historia() {
  local c actual total=$((${#H_TITULOS[@]} - 1))
  # shellcheck disable=SC2034
  PAUSAR=0
  guardar historia.abierta 1
  while true; do
    capitulo_actual
    actual=$H_CAPITULO
    limpiar
    titulo 'Modo historia' "${actual:+Capítulo $actual de $total}"
    if [[ -z $actual ]]; then
      printf '%s\n' "$H_FINAL"
      if (($(leer_punto historia) == 0)); then
        guardar historia 1
        anotar_racha
      fi
      printf '\nConsigue tu diploma con: %s certificado\n\n' "${GB_ORDEN:-bash bashgames.sh}"
    else
      avisar_real
    fi
    nuevo_menu
    for ((c = 1; c <= total; c++)); do
      if [[ -z $actual || $c -le $actual ]]; then
        contar_capitulo "$c"
        agregar "$c" "${H_TITULOS[c]}" "$(barra "$H_HECHOS" "$H_TOTAL") $H_HECHOS/$H_TOTAL"
      else
        # Sin clave: se ve, pero no se puede elegir.
        agregar '' "${GRIS}Capítulo $c, bloqueado$FIN" "${GRIS}termina antes el $((c - 1))$FIN"
      fi
    done
    agregar 0 Volver
    elegir "${actual:-0}" 8 || return 0
    if [[ $ELEGIDA == 0 ]]; then return 0; fi
    if [[ -n $ELEGIDA ]]; then jugar_capitulo "$ELEGIDA"; fi
  done
}

# Enseña un capítulo y sigue por su próximo paso hasta terminarlo o salir.
jugar_capitulo() {
  local nivel
  while true; do
    limpiar
    ver_capitulo "$1"
    echo
    if [[ -z $H_PROXIMO ]]; then
      bien "Capítulo completado."
      pausa
      return
    fi
    nuevo_menu
    agregar 1 "Jugar $SIGUE $(nombre_paso "$H_PROXIMO")"
    agregar 0 Volver
    elegir 1 || return
    if [[ $ELEGIDA != 1 ]]; then return; fi
    nivel=${H_PROXIMO#"${H_PROXIMO%%:*}"}
    abrir_juego "${H_PROXIMO%%:*}" "${nivel#:}"
    # shellcheck disable=SC2034
    PAUSAR=0
    pausa
  done
}
