# shellcheck shell=bash
# Misiones en archivos sueltos. Los paquetes incluidos (git, permisos) y las que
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

accion_mision() {
  cargar_mision "$GB_ARCHIVO" || return 1
  titulo "$NOMBRE"
  printf '%s\n\n' "$TEXTO"
  listar_comandos_mision
  aviso "Órdenes: mision · comandos · pista · comprobar · reiniciar · abandonar"
}
# Los de COMANDOS (elemento 'comando|explicación'), o los de la solución si no hay.
listar_comandos_mision() {
  local c
  if [[ -n ${GB_EXAMEN:-} ]]; then return 0; fi
  if ((${#COMANDOS[@]} == 0)); then explicar_comandos "$SOLUCION"; return; fi
  printf '%sComandos que te servirán:%s\n' "$NEGRITA" "$FIN"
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

# jugar_archivo ARCHIVO: deja los puntos en PUNTOS_ARCHIVO.
# El archivo se carga en un subproceso: así no puede alterar las funciones del juego.
jugar_archivo() {
  export GB_ARCHIVO=$1
  crear_partida
  (cargar_mision "$1" && cd "$GB_DIR" && preparar && abrir_shell paquete)
  PUNTOS_ARCHIVO=$(leer_estado resultado)
  terminar_partida
  ((PUNTOS_ARCHIVO > 0)) || { aviso "Misión sin completar."; return 1; }
  bien "¡Misión completada! +$PUNTOS_ARCHIVO puntos  $(estrellas "$PUNTOS_ARCHIVO")"
  printf '\nUna solución:\n'
  apunte_archivo "$1"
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
TOTAL_GIT=$((${#G_ARCHIVOS[@]} - 1))
TOTAL_PERMISOS=$((${#P_ARCHIVOS[@]} - 1))

jugar_nivel_git() {
  if ! command -v git > /dev/null; then mal "Estas misiones necesitan git. Instálalo y vuelve."; return 1; fi
  jugar_archivo "${G_ARCHIVOS[$1]}" || return 1
  completar_nivel "git.$1" "$PUNTOS_ARCHIVO"
}
jugar_nivel_permisos() {
  jugar_archivo "${P_ARCHIVOS[$1]}" || return 1
  completar_nivel "permisos.$1" "$PUNTOS_ARCHIVO"
}
jugar_git() { elegir_nivel Git git "$TOTAL_GIT" G_NOMBRES jugar_nivel_git "${1:-}"; }
jugar_permisos() { elegir_nivel 'Permisos especiales' permisos "$TOTAL_PERMISOS" P_NOMBRES jugar_nivel_permisos "${1:-}"; }
