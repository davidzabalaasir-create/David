# shellcheck shell=bash
# Tus misiones: crear, probar, jugar y compartir.

DIR_MIAS=$GB_DATOS/misiones

crear_plantilla() {
  cat <<'FIN_PLANTILLA'
# Misión de BashGames. Es un script de Bash: cambia lo que quieras.
# Pruébala con:  ./bashgames.sh mias probar IDENTIFICADOR

NOMBRE='Los gatos de la lista'

TEXTO='animales.txt tiene un animal por línea.
Guarda en gatos.txt solo las líneas que contienen "gato".'

# Cada pista usada resta 20 puntos. Pon entre 1 y 4.
PISTAS=(
  'grep muestra las líneas que contienen un texto.'
  'grep gato animales.txt'
)

# Opcional: la lista de comandos que se enseña con el enunciado. Si la quitas,
# el juego explica los que reconozca en SOLUCION.
COMANDOS=(
  'grep|muestra las líneas que contienen un texto'
  '>|guarda la salida en un archivo'
)

# Se enseña al terminar y se usa para comprobar que la misión tiene solución.
SOLUCION='grep gato animales.txt > gatos.txt'

LECCION='Con grep -v obtienes justo lo contrario: las líneas que no coinciden.'

# Crea los archivos de la misión en la carpeta actual.
# Guarda en "$GB_ESTADO" lo que el jugador no deba ver.
preparar() {
  printf '%s\n' 'gato negro' 'perro' 'gato gris' 'loro' > animales.txt
}

# Debe terminar bien (código 0) solo si la misión está resuelta.
# Usa  mal "mensaje"  para explicar qué falla.
comprobar() {
  [ -f gatos.txt ] || { mal 'No encuentro gatos.txt.'; return 1; }
  [ "$(cat gatos.txt)" = "$(printf 'gato negro\ngato gris')" ] || { mal 'gatos.txt no es correcto.'; return 1; }
}
FIN_PLANTILLA
}

# Admite el identificador de una misión tuya o la ruta de un archivo.
ruta_mia() { if [[ $1 == */* || $1 == *.sh ]]; then echo "$1"; else echo "$DIR_MIAS/$1.sh"; fi; }
id_valido() { [[ $1 =~ ^[a-z0-9][a-z0-9-]*$ ]]; }

mia_nueva() {
  local id=${1:-} f
  if ! id_valido "$id"; then
    mal "El identificador solo admite minúsculas, números y guiones. Ejemplo: mias nueva mis-gatos"
    return 2
  fi
  f=$DIR_MIAS/$id.sh
  if [[ -e $f ]]; then mal "Ya existe: $f"; return 1; fi
  mkdir -p "$DIR_MIAS" && crear_plantilla > "$f" || return 1
  bien "Creada con un ejemplo que ya funciona:"
  echo "  $f"
  echo "Edítala y pruébala con: ./bashgames.sh mias probar $id"
}

# Una misión vale si sin tocar nada falla y con su solución se supera.
mia_probar() {
  local f rc=0
  f=$(ruta_mia "${1:-}")
  if [[ ! -f $f ]]; then mal "No encuentro la misión: ${1:-(falta el nombre)}"; return 1; fi
  if ! bash -n "$f"; then mal "El archivo tiene errores de sintaxis."; return 1; fi
  f=$(cd "$(dirname "$f")" && pwd)/$(basename "$f")
  export GB_ARCHIVO=$f GB_JUEGO=paquete
  crear_partida
  if ! (cargar_mision "$f" && cd "$GB_DIR" && preparar); then
    mal "No se ha podido preparar la misión."
    rc=1
  else
    bash "$GB_RAIZ/lib/accion.sh" comprobar > /dev/null
    if [[ -f $GB_ESTADO/resultado ]]; then
      mal "Se da por resuelta sin hacer nada: revisa comprobar."
      rc=1
    else
      (cargar_mision "$f" && cd "$GB_DIR" && HOME=$GB_DIR timeout 30 bash -c "$SOLUCION") > /dev/null 2>&1 < /dev/null
      bash "$GB_RAIZ/lib/accion.sh" comprobar
      if [[ ! -f $GB_ESTADO/resultado ]]; then
        mal "Con tu SOLUCION, la misión no se supera."
        rc=1
      fi
    fi
  fi
  terminar_partida
  if ((rc == 0)); then
    bien "La misión funciona: empieza sin resolver y tu solución la supera."
    if [[ $f == "$DIR_MIAS"/* ]]; then guardar autor 1; fi
  fi
  return "$rc"
}

mia_instalar() {
  local f=${1:-} id op
  if [[ ! -f $f ]]; then mal "Indica el archivo. Ejemplo: mias instalar ~/Descargas/mis-gatos.sh"; return 1; fi
  id=$(basename "$f" .sh)
  if ! id_valido "$id"; then mal "Renombra el archivo: solo minúsculas, números y guiones."; return 2; fi
  if [[ -e $DIR_MIAS/$id.sh ]]; then mal "Ya tienes una misión llamada $id."; return 1; fi
  titulo "Contenido de $f"
  # cat -v deja a la vista los caracteres de control que podrían ocultar texto.
  cat -v "$f"
  echo
  aviso "Una misión es un programa que se ejecuta con tus permisos. Instala solo las de gente de confianza."
  read -r -p "¿La has leído y quieres instalarla? [s/N]: " op || { echo; return 1; }
  if [[ ${op,,} != s* ]]; then echo "No se ha instalado."; return 1; fi
  mkdir -p "$DIR_MIAS" && cp "$f" "$DIR_MIAS/$id.sh" && bien "Instalada. Juégala con: ./bashgames.sh mias $id"
}

mia_jugar() {
  local f=$DIR_MIAS/$1.sh
  if ! id_valido "$1" || [[ ! -f $f ]]; then mal "No tienes ninguna misión llamada \"$1\"."; return 1; fi
  jugar_archivo "$f" || return 1
  guardar_max "mia.$1" "$PUNTOS_ARCHIVO"
  anotar_racha
}

jugar_mias() { # [nueva|probar|instalar] [ARGUMENTO], o un identificador
  local archivos f id op i marca
  case ${1:-} in
    nueva | probar | instalar) "mia_$1" "${2:-}"; return ;;
    ?*) mia_jugar "$1"; return ;;
  esac
  # shellcheck disable=SC2034
  PAUSAR=0
  while true; do
    limpiar
    titulo "Tus misiones"
    archivos=()
    for f in "$DIR_MIAS"/[a-z0-9]*.sh; do if [[ -f $f ]]; then archivos+=("$f"); fi; done
    if ((${#archivos[@]} == 0)); then echo "  Aún no tienes ninguna."; fi
    for i in "${!archivos[@]}"; do
      id=$(basename "${archivos[i]}" .sh)
      punto "mia.$id"
      marca='   '
      if ((REPLY > 0)); then marca=$(estrellas "$REPLY"); fi
      ANCHO_OPCION=40 opcion $((i + 1)) "$(nombre_mision "${archivos[i]}")" "$marca  $GRIS$id$FIN"
    done
    printf '\n'
    opcion n 'Crear una nueva'
    opcion 0 'Volver'
    printf '\n%sPara compartir una, envía su archivo. Para añadir la de otra persona:\n./bashgames.sh mias instalar ARCHIVO\n%s%s\n\n' "$GRIS" "$AVISO_REAL" "$FIN"
    read -r -p 'Elige: ' op || { echo; return 0; }
    case $op in
      0 | '') return 0 ;;
      n)
        read -r -p 'Identificador (por ejemplo, mis-gatos): ' id || { echo; return 0; }
        mia_nueva "$id"
        ;;
      *)
        if [[ $op =~ ^[1-9][0-9]?$ ]] && ((op <= ${#archivos[@]})); then
          mia_jugar "$(basename "${archivos[op - 1]}" .sh)"
        else
          mal "Opción no válida."
        fi
        ;;
    esac
    pausa
  done
}
