# shellcheck shell=bash
# Misiones en archivos sueltos. Los paquetes incluidos (paquetes/) y las que
# crea el jugador usan el mismo formato, explicado en crear_plantilla.

# Carga el archivo: define NOMBRE, TEXTO, PISTAS, SOLUCION, LECCION y las
# funciones preparar y comprobar. Ejecuta código: solo para archivos de confianza.
cargar_mision() {
  local dir
  dir=$(dirname "$1")
  unset -f preparar comprobar
  NOMBRE='' TEXTO='' COMANDOS=() PISTAS=() SOLUCION='' LECCION=''
  # Solo los paquetes incluidos pueden tener un archivo común.
  if [[ $dir == "$GB_RAIZ"/paquetes/* && -f $dir/_comun.sh ]]; then
    # shellcheck source=/dev/null
    source "$dir/_comun.sh"
  fi
  # shellcheck source=/dev/null
  source "$1" || return 1
  if [[ -z $NOMBRE || -z $TEXTO || -z $SOLUCION ]] || ((${#PISTAS[@]} == 0)) ||
    ! declare -F preparar > /dev/null || ! declare -F comprobar > /dev/null; then
    mal "Al archivo le falta algo: necesita NOMBRE, TEXTO, PISTAS, SOLUCION, preparar y comprobar."
    return 1
  fi
  if ((${#PISTAS[@]} > 4)); then mal "Como mucho, 4 pistas."; return 1; fi
}

# Lee el título sin ejecutar el archivo.
nombre_mision() {
  local linea
  while IFS= read -r linea; do
    if [[ $linea == NOMBRE=?* ]]; then
      linea=${linea#NOMBRE=?}
      linea=${linea%?}
      echo "${linea//[[:cntrl:]]/}"
      return
    fi
  done < "$1"
}

# etiqueta_archivo ARCHIVO: deja en REPLY de qué juego y nivel es.
etiqueta_archivo() {
  local n=${1##*/}
  REPLY='Tu misión'
  if [[ $1 != "$GB_RAIZ"/paquetes/* ]]; then return; fi
  n=$((10#${n%%-*}))
  case $1 in
    */git/*) REPLY="Git $n" ;;
    */docker/*) REPLY="Docker $n" ;;
    */permisos/*) REPLY="Permisos $n" ;;
    */sistemas/*) REPLY="Sistemas $n" ;;
    */seguridad/*) REPLY="Seguridad $n" ;;
  esac
}

accion_mision() {
  cargar_mision "$GB_ARCHIVO" || return 1
  etiqueta_archivo "$GB_ARCHIVO"
  titulo "$NOMBRE" "$REPLY · vale $(puntos_con_pistas)"
  printf '%s\n\n' "$TEXTO"
  listar_comandos_mision
  ordenes comprobar "pista -20" comandos mision reiniciar abandonar
}
# Los de COMANDOS (elemento 'comando|explicación'), o los de la solución si no hay.
listar_comandos_mision() {
  local c
  if [[ -n ${GB_EXAMEN:-} ]]; then return 0; fi
  if ((${#COMANDOS[@]} == 0)); then explicar_comandos "$SOLUCION"; return; fi
  medir_comandos "${COMANDOS[@]%%|*}"
  insignia 'Comandos que te servirán'
  for c in "${COMANDOS[@]}"; do linea_comando "${c%%|*}" "${c#*|}"; done
  echo
}
accion_comandos() { cargar_mision "$GB_ARCHIVO" && listar_comandos_mision; }
accion_pista() { cargar_mision "$GB_ARCHIVO" && dar_pista "${PISTAS[@]}"; }
accion_comprobar() {
  local mensaje
  cargar_mision "$GB_ARCHIVO" || return 1
  if ! mensaje=$(comprobar 2>&1); then
    printf '%s\n' "${mensaje:-$(mal 'Todavía no está.')}"
    return 1
  fi
  puntos_con_pistas > "$GB_ESTADO/resultado"
  return 10
}
accion_reiniciar() {
  cargar_mision "$GB_ARCHIVO" || return 1
  matar_procesos
  chmod -R u+rwx . 2> /dev/null
  find . -mindepth 1 -delete
  (preparar) || return 1
  bien "Nivel reiniciado."
}

# apunte_archivo ARCHIVO [PREFIJO]
apunte_archivo() (cargar_mision "$1" && mostrar_apunte "${2:+$2: }$NOMBRE" "$SOLUCION" "$LECCION")

# jugar_archivo ARCHIVO FUNCIÓN CLAVE: al superarla llama a FUNCIÓN CLAVE PUNTOS, que los guarda.
# El archivo se carga en un subproceso: así no puede alterar las funciones del juego.
jugar_archivo() {
  local p
  export GB_ARCHIVO=$1
  crear_partida
  (cargar_mision "$1" && cd "$GB_DIR" && preparar && abrir_shell paquete)
  p=$(leer_estado resultado)
  terminar_partida
  ((p > 0)) || { aviso "Misión sin completar."; return 1; }
  "$2" "$3" "$p"
  (cargar_mision "$1" && pantalla_nivel '¡Misión completada!' "$p" "$ANTERIOR" "$NOMBRE" "$SOLUCION" "$LECCION")
  cerrar_partida
}

# --- Paquetes incluidos ---

# listar_paquete CARPETA ARCHIVOS NOMBRES: llena los dos arrays, desde el 1.
listar_paquete() {
  local f
  local -n _archivos=$2 _nombres=$3
  _archivos=('') _nombres=('')
  for f in "$GB_RAIZ/paquetes/$1"/[0-9]*.sh; do
    _archivos+=("$f")
    _nombres+=("$(nombre_mision "$f")")
  done
}
listar_paquete git G_ARCHIVOS G_NOMBRES
listar_paquete permisos P_ARCHIVOS P_NOMBRES
listar_paquete sistemas S_ARCHIVOS S_NOMBRES
listar_paquete docker D_ARCHIVOS D_NOMBRES
listar_paquete seguridad SG_ARCHIVOS SG_NOMBRES
TOTAL_GIT=$((${#G_ARCHIVOS[@]} - 1))
TOTAL_PERMISOS=$((${#P_ARCHIVOS[@]} - 1))
TOTAL_SISTEMAS=$((${#S_ARCHIVOS[@]} - 1))
TOTAL_DOCKER=$((${#D_ARCHIVOS[@]} - 1))
TOTAL_SEGURIDAD=$((${#SG_ARCHIVOS[@]} - 1))

# Se pregunta a Docker una sola vez: puede tardar.
disponible_docker() {
  if [[ -z ${DOCKER_OK:-} ]]; then
    DOCKER_OK=0
    if command -v docker > /dev/null && timeout 5 docker info > /dev/null 2>&1; then DOCKER_OK=1; fi
  fi
  ((DOCKER_OK))
}

# Las misiones parten de la imagen alpine. Si falta, se descarga una vez.
preparar_docker() {
  # Dentro de la partida HOME cambia, pero Docker necesita tu configuración.
  export DOCKER_CONFIG=${DOCKER_CONFIG:-$HOME/.docker}
  DOCKER_OK=''
  if ! disponible_docker; then
    mal "Estas misiones necesitan Docker en marcha, y que tu usuario pueda usarlo (prueba: docker info)."
    return 1
  fi
  if docker image inspect alpine > /dev/null 2>&1; then return 0; fi
  read -r -p 'Hay que descargar la imagen alpine (unos 4 MB). ¿La descargo? [S/n]: ' REPLY || { echo; return 1; }
  if [[ ${REPLY,,} == n* ]]; then return 1; fi
  if docker pull alpine; then return 0; fi
  aviso "Docker Hub no responde. Pruebo con la réplica de Google..."
  docker pull mirror.gcr.io/library/alpine && docker tag mirror.gcr.io/library/alpine alpine &&
    docker rmi mirror.gcr.io/library/alpine > /dev/null
}

jugar_nivel_git() {
  if ! command -v git > /dev/null; then mal "Estas misiones necesitan git. Instálalo y vuelve."; return 1; fi
  jugar_archivo "${G_ARCHIVOS[$1]}" completar_nivel "git.$1"
}
jugar_nivel_permisos() {
  jugar_archivo "${P_ARCHIVOS[$1]}" completar_nivel "permisos.$1"
}
jugar_nivel_sistemas() {
  jugar_archivo "${S_ARCHIVOS[$1]}" completar_nivel "sistemas.$1"
}
jugar_nivel_docker() {
  preparar_docker || return 1
  if (($1 >= 9)) && ! docker compose version > /dev/null 2>&1; then
    mal "Esta misión necesita Docker Compose 2 (paquete docker-compose-plugin). Instálalo y vuelve."
    return 1
  fi
  jugar_archivo "${D_ARCHIVOS[$1]}" completar_nivel "docker.$1"
}
jugar_nivel_seguridad() {
  # Solo estas tres usan los programas de SSH; el resto trabaja con archivos.
  if [[ $1 =~ ^[134]$ ]] && ! command -v ssh-keygen > /dev/null; then
    mal "Esta misión necesita el cliente de SSH (paquete openssh-client). Instálalo y vuelve."
    return 1
  fi
  jugar_archivo "${SG_ARCHIVOS[$1]}" completar_nivel "seguridad.$1"
}
jugar_seguridad() { elegir_nivel 'SSH y cortafuegos' seguridad "$TOTAL_SEGURIDAD" SG_NOMBRES jugar_nivel_seguridad "${1:-}"; }
jugar_git() { elegir_nivel Git git "$TOTAL_GIT" G_NOMBRES jugar_nivel_git "${1:-}"; }
jugar_permisos() { elegir_nivel 'Permisos especiales' permisos "$TOTAL_PERMISOS" P_NOMBRES jugar_nivel_permisos "${1:-}"; }
jugar_sistemas() { elegir_nivel 'Administración de sistemas' sistemas "$TOTAL_SISTEMAS" S_NOMBRES jugar_nivel_sistemas "${1:-}"; }
jugar_docker() { elegir_nivel Docker docker "$TOTAL_DOCKER" D_NOMBRES jugar_nivel_docker "${1:-}"; }
