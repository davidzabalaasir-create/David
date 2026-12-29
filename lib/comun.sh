# shellcheck shell=bash
# Funciones compartidas por todos los juegos.

# shellcheck source=lib/ui.sh
source "$GB_RAIZ/lib/ui.sh"
# shellcheck source=lib/menu.sh
source "$GB_RAIZ/lib/menu.sh"
# shellcheck source=lib/comandos.sh
source "$GB_RAIZ/lib/comandos.sh"

# --- Puntuación: líneas "clave valor", leídas siempre como texto ---

# punto CLAVE: deja el valor en REPLY (0 si no existe), sin abrir otro proceso.
punto() {
  local datos='' valor
  REPLY=0
  # Se busca en el texto completo: es mucho más rápido que ir línea a línea.
  if [[ -f $GB_DATOS/puntos ]]; then datos=$'\n'$(< "$GB_DATOS/puntos")$'\n'; fi
  if [[ $datos == *$'\n'"$1 "* ]]; then
    valor=${datos#*$'\n'"$1 "}
    valor=${valor%%$'\n'*}
    if [[ $valor =~ ^[0-9]{1,6}$ ]]; then REPLY=$((10#$valor)); fi
  fi
}
leer_punto() { local REPLY; punto "$1"; echo "$REPLY"; }

guardar() {
  local clave=$1 valor=$2 k v nuevo
  mkdir -p "$GB_DATOS" || return 0
  nuevo=$(
    if [[ -f $GB_DATOS/puntos ]]; then
      while read -r k v; do
        [[ -z $k || $k == "$clave" ]] || printf '%s %s\n' "$k" "$v"
      done < "$GB_DATOS/puntos"
    fi
    printf '%s %s\n' "$clave" "$valor"
  )
  printf '%s\n' "$nuevo" > "$GB_DATOS/puntos"
}

# Guarda el valor solo si mejora el anterior.
guardar_max() {
  if (( $2 > $(leer_punto "$1") )); then guardar "$1" "$2"; fi
}

# Número de día en hora local (GB_HOY permite fijarlo en las pruebas).
hoy() {
  local z s
  if [[ -n ${GB_HOY:-} ]]; then echo "$GB_HOY"; return; fi
  read -r s z < <(date '+%s %z')
  echo $(((s + ${z:0:1}1 * (10#${z:1:2} * 3600 + 10#${z:3:2} * 60)) / 86400))
}

# shellcheck source=lib/inmersion.sh
source "$GB_RAIZ/lib/inmersion.sh"

# Racha: días seguidos completando algo.
anotar_racha() {
  local dia ultimo
  dia=$(hoy)
  ultimo=$(leer_punto racha.ultimo)
  if (( ultimo == dia )); then return 0; fi
  if (( ultimo == dia - 1 )); then
    guardar racha.dias $(($(leer_punto racha.dias) + 1))
  else
    guardar racha.dias 1
  fi
  guardar racha.ultimo "$dia"
  guardar_max racha.max "$(leer_punto racha.dias)"
}
leer_racha() {
  if (( $(leer_punto racha.ultimo) >= $(hoy) - 1 )); then leer_punto racha.dias; else echo 0; fi
}

# --- Carpeta temporal y procesos de la partida ---

crear_partida() {
  terminar_partida
  INICIO_PARTIDA=$SECONDS NOTA_TIEMPO=''
  GB_TMP=$(mktemp -d "${TMPDIR:-/tmp}/bashgames.XXXXXX") || exit 1
  GB_DIR=$GB_TMP/juego
  GB_ESTADO=$GB_TMP/estado
  mkdir "$GB_DIR" "$GB_ESTADO"
  export GB_TMP GB_DIR GB_ESTADO
}

# Lanza un script de fondo y anota su PID para poder limpiarlo.
lanzar() { lanzar_orden bash "$@"; }
lanzar_orden() {
  "$@" > /dev/null 2>&1 < /dev/null &
  echo "$!" >> "$GB_ESTADO/procesos"
}

vivo() {
  local estado
  estado=$(ps -o stat= -p "$1" 2> /dev/null) || return 1
  [[ -n $estado && $estado != Z* ]]
}

# Solo toca procesos anotados cuya línea de comando sigue siendo la del juego:
# así no afecta a otro programa si el sistema reutilizó el PID.
matar_procesos() {
  local pid
  [[ -f $GB_ESTADO/procesos ]] || return 0
  while read -r pid; do
    if [[ $pid =~ ^[0-9]+$ && $(ps -ww -o args= -p "$pid" 2> /dev/null) == *"$GB_TMP/"* ]]; then
      kill -9 "$pid" 2> /dev/null
    fi
  done < "$GB_ESTADO/procesos"
  rm -f "$GB_ESTADO/procesos"
}

# Borra lo que crean las misiones de Docker: solo lo que se llama bashgames-ALGO.
limpiar_docker() {
  local lista
  mapfile -t lista < <(docker ps -a --format '{{.Names}}' 2> /dev/null | grep '^bashgames-')
  if ((${#lista[@]})); then docker rm -f "${lista[@]}" > /dev/null 2>&1; fi
  mapfile -t lista < <(docker images --format '{{.Repository}}:{{.Tag}}' 2> /dev/null | grep '^bashgames-')
  if ((${#lista[@]})); then docker rmi -f "${lista[@]}" > /dev/null 2>&1; fi
  mapfile -t lista < <(docker network ls --format '{{.Name}}' 2> /dev/null | grep '^bashgames-')
  if ((${#lista[@]})); then docker network rm "${lista[@]}" > /dev/null 2>&1; fi
  mapfile -t lista < <(docker volume ls --format '{{.Name}}' 2> /dev/null | grep '^bashgames-')
  if ((${#lista[@]})); then docker volume rm "${lista[@]}" > /dev/null 2>&1; fi
  return 0
}

terminar_partida() {
  [[ -n ${GB_TMP:-} && $GB_TMP == */bashgames.* && -d $GB_TMP ]] || return 0
  matar_procesos
  if [[ -f $GB_ESTADO/docker ]]; then limpiar_docker; fi
  chmod -R u+rwx "$GB_TMP" 2> /dev/null
  rm -rf -- "$GB_TMP"
  GB_TMP=''
}

# Lo que necesita el prompt de la partida: qué juegas, los colores y los símbolos.
preparar_marcador() {
  case $GB_JUEGO in
    inicio) GB_ETIQUETA="Primeros pasos $GB_MISION" ;;
    misiones) GB_ETIQUETA="Misión $GB_MISION" ;;
    taller) GB_ETIQUETA="Taller $GB_MISION" ;;
    averia) GB_ETIQUETA='Simulacro de avería' ;;
    paquete) etiqueta_archivo "$GB_ARCHIVO"; GB_ETIQUETA=$REPLY ;;
    *) GB_ETIQUETA=Aventura ;;
  esac
  GB_COLORES="$CIAN|$AZUL|$AMARILLO|$ROJO|$GRIS|$NEGRITA|$FIN"
  if [[ $SI == + ]]; then GB_SIMBOLOS='.-|`-|*|-|x|-'; else GB_SIMBOLOS="╭─|╰─|$ESTRELLA|$SIN_ESTRELLA|$NO|$HUECO"; fi
  export GB_ETIQUETA GB_COLORES GB_SIMBOLOS
}

# Abre un Bash real en la carpeta de la partida.
# HOME apunta a esa carpeta para que "cd" y "~" no lleven a tus archivos.
abrir_shell() {
  export GB_JUEGO=$1
  # Las misiones de red hablan con 127.0.0.1: ningún proxy debe intervenir.
  export no_proxy="127.0.0.1,localhost${no_proxy:+,$no_proxy}"
  export NO_PROXY=$no_proxy
  preparar_marcador
  HOME=$GB_DIR bash --rcfile "$GB_RAIZ/lib/shell.rc" -i
}

leer_estado() { cat "$GB_ESTADO/$1" 2> /dev/null || echo "${2:-0}"; }

# dar_pista PISTA1 PISTA2: muestra la siguiente y la cuenta.
dar_pista() {
  local n
  if [[ -n ${GB_EXAMEN:-} ]]; then aviso "En el examen no hay pistas."; return; fi
  n=$(leer_estado pistas)
  if (( n >= $# )); then
    aviso "No quedan más pistas. Repito la última:"
    printf '%s\n' "${!#}"
    return
  fi
  n=$((n + 1))
  echo "$n" > "$GB_ESTADO/pistas"
  aviso "Pista $n de $# (-20 puntos):"
  printf '%s\n' "${!n}"
}

puntos_con_pistas() { echo $((100 - 20 * $(leer_estado pistas))); }

# Último paso de una partida: logros nuevos y qué hacer después.
cerrar_partida() {
  if [[ -n ${GB_EXAMEN:-}${SIN_RECORD:-} ]] || ! declare -F recomendar > /dev/null; then return 0; fi
  anunciar_logros
  anunciar_ascenso
  # Dentro de una lista de niveles, el siguiente ya aparece marcado.
  if ((!${PAUSAR:-1})); then return 0; fi
  clasificar_preguntas
  recomendar
  printf '\n%sSiguiente %s %s%s\n' "$NEGRITA$VERDE" "$SIGUE" "${SIGUIENTE[2]}" "$FIN"
}

# mostrar_apunte NOMBRE SOLUCIÓN LECCIÓN
mostrar_apunte() {
  printf '%s%s%s\n' "$NEGRITA$CIAN" "$1" "$FIN"
  printf '%s\n' "$2" | sed 's/^/    /'
  printf '%sIdea clave:%s %s\n' "$NEGRITA" "$FIN" "$3"
}

# --- Repaso espaciado (método Leitner) ---
# Cada acierto sube el elemento de caja y tarda más en volver; un fallo lo
# devuelve a la caja 1. Se guarda la caja y el día en que toca repasarlo.
ESPERAS=(0 1 3 7 14 30)

programar_repaso() { # CLAVE ACERTADO(1/0) [DÍAS_SI_FALLA]
  local caja
  caja=$(leer_punto "$1.caja")
  if (( $2 )); then caja=$((caja < 5 ? caja + 1 : 5)); else caja=1; fi
  guardar "$1.caja" "$caja"
  guardar "$1.dia" $(($(hoy) + ($2 ? ESPERAS[caja] : ${3:-0})))
}

# Un nivel completado toca repasarlo cuando llega su día.
toca_repasar() { # CLAVE.N
  (( $(leer_punto "$1") > 0 && $(leer_punto "$1.dia") <= $(hoy) ))
}

# Guarda el mejor tiempo de un nivel y deja en NOTA_TIEMPO la línea para la pantalla final.
anotar_tiempo() { # CLAVE.N
  local t=$((SECONDS - ${INICIO_PARTIDA:-SECONDS})) mejor
  if ((t < 1)); then t=1; fi
  mejor=$(leer_punto "$1.tiempo")
  formatear_tiempo "$t"
  NOTA_TIEMPO="Tiempo: $REPLY"
  if ((mejor == 0 || t < mejor)); then
    guardar "$1.tiempo" "$t"
    if ((mejor > 0)); then formatear_tiempo "$mejor"; NOTA_TIEMPO+=$'\t'"$VERDE¡Mejor tiempo! Antes: $REPLY$FIN"; fi
  else
    formatear_tiempo "$mejor"
    NOTA_TIEMPO+=$'\t'"${GRIS}Tu mejor tiempo: $REPLY$FIN"
  fi
}

# Al completar un nivel: guarda los puntos y programa cuándo volver a verlo.
completar_nivel() { # CLAVE.N PUNTOS
  # Repetirlo antes de tiempo no alarga la espera.
  ANTERIOR=$(leer_punto "$1") # para saber si es un récord
  if ((ANTERIOR == 0)) || toca_repasar "$1"; then
    programar_repaso "$1" $(($2 == 100)) 1
  fi
  guardar_max "$1" "$2"
  anotar_tiempo "$1"
  anotar_racha
}

nivel_para_repasar() { # CLAVE TOTAL
  local n
  for ((n = 1; n <= $2; n++)); do
    if toca_repasar "$1.$n"; then echo "$n"; return; fi
  done
}

# Primer nivel sin completar (vacío si no queda ninguno).
nivel_pendiente() { # CLAVE TOTAL
  local n
  for ((n = 1; n <= $2; n++)); do
    if [[ $1 == mision ]] && ! disponible_mision "$n"; then continue; fi
    if (( $(leer_punto "$1.$n") == 0 )); then echo "$n"; return; fi
  done
}

AVISO_REAL='Los comandos se ejecutan de verdad, con tus permisos. No salgas de la carpeta del juego.'
avisar_real() { printf '%s' "$GRIS"; parrafo 2 "$AVISO_REAL"; printf '%s\n' "$FIN"; }

# contar_hechos CLAVE TOTAL: deja en HECHOS los niveles completados y en PUNTOS su suma.
contar_hechos() {
  local n
  HECHOS=0 PUNTOS=0
  for ((n = 1; n <= $2; n++)); do
    punto "$1.$n"
    HECHOS=$((HECHOS + (REPLY > 0))) PUNTOS=$((PUNTOS + REPLY))
  done
}

# Menú de niveles: TÍTULO CLAVE TOTAL ARRAY_DE_NOMBRES FUNCIÓN [NIVEL]
elegir_nivel() {
  local n p siguiente total=$3 nombre fn=$5 marca
  if [[ -n ${6:-} ]]; then
    if [[ ! $6 =~ ^[1-9][0-9]?$ ]] || (($6 > total)); then
      mal "Elige un número del 1 al $total."
      return 2
    fi
    "$fn" "$6"
    return
  fi
  # shellcheck disable=SC2034
  PAUSAR=0 # cada nivel ya hace su pausa
  while true; do
    limpiar
    siguiente=$(nivel_pendiente "$2" "$total")
    contar_hechos "$2" "$total"
    titulo "$1" "$HECHOS/$total"
    printf '  %s\n' "$(barra "$HECHOS" "$total" 30)"
    avisar_real
    nuevo_menu
    for ((n = 1; n <= total; n++)); do
      nombre="$4[n]"
      punto "$2.$n"
      p=$REPLY
      marca=''
      if ((p > 0)); then
        if [[ $2 != inicio ]] && toca_repasar "$2.$n"; then marca="  $AMARILLO$TOCA toca repasar$FIN"; fi
        agregar "$n" "$AMARILLO$(estrellas "$p")$FIN ${!nombre}$marca"
      elif [[ $n == "$siguiente" ]]; then
        agregar "$n" "$VERDE  $SIGUE ${!nombre}$FIN"
      else
        agregar "$n" "$GRIS  $HUECO$FIN ${!nombre}"
      fi
    done
    agregar 0 'Volver'
    elegir "${siguiente:-0}" 9 || return 0
    if [[ $ELEGIDA == 0 ]]; then return 0; fi
    if [[ -n $ELEGIDA ]]; then
      limpiar
      avisar_real
      "$fn" "$ELEGIDA"
    fi
    pausa
  done
}

# Baraja los argumentos y los deja en el array BARAJADO.
barajar() {
  local i j t
  BARAJADO=("$@")
  for ((i = ${#BARAJADO[@]} - 1; i > 0; i--)); do
    j=$((RANDOM % (i + 1)))
    t=${BARAJADO[i]} BARAJADO[i]=${BARAJADO[j]} BARAJADO[j]=$t
  done
}

# Permisos en octal (GNU o BSD).
modo() { stat -c %a "$1" 2> /dev/null || stat -f %Lp "$1"; }
