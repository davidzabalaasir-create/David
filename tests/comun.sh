# shellcheck shell=bash disable=SC2016,SC1091,SC2034
# Lo que comparten las pruebas.
GB_RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMPDIR=$(mktemp -d)
GB_DATOS=$TMPDIR/datos
GB_TMP=''
export GB_RAIZ GB_DATOS TMPDIR
source "$GB_RAIZ/lib/comun.sh"
trap 'terminar_partida; rm -rf "$TMPDIR"' EXIT

ok=0 ko=0
prueba() { # prueba DESCRIPCIÓN CÓDIGO_ESPERADO COMANDO...
  local desc=$1 quiero=$2 cod
  shift 2
  "$@" > "$TMPDIR/salida" 2>&1
  cod=$?
  if (( cod == quiero )); then ok=$((ok + 1)); else
    ko=$((ko + 1))
    echo "FALLO: $desc (código $cod, esperado $quiero)"
    sed 's/^/    /' "$TMPDIR/salida"
  fi
}
accion() { bash "$GB_RAIZ/lib/accion.sh" "$@"; }
en_juego() { (cd "$GB_DIR" && bash -c "$1"); }

# probar_paquete ARCHIVO SOLUCIÓN_INCORRECTA: el ciclo completo de una misión en archivo.
en_paquete() { (cargar_mision "$GB_ARCHIVO" && cd "$GB_DIR" && bash -c "$1") > /dev/null 2>&1; }
probar_paquete() {
  local n=${1#*/paquetes/}
  n=${n%%-*}
  export GB_JUEGO=paquete GB_ARCHIVO=$1
  crear_partida
  (cargar_mision "$GB_ARCHIVO" && cd "$GB_DIR" && preparar)
  prueba "$n: título" 0 test "$(cargar_mision "$GB_ARCHIVO"; echo "$NOMBRE")" = "$(nombre_mision "$GB_ARCHIVO")"
  prueba "$n: explica comandos" 0 test "$(cargar_mision "$GB_ARCHIVO"; listar_comandos_mision | grep -c 'te servirán')" = 1
  prueba "$n sin resolver" 1 accion comprobar
  en_paquete "$2"
  prueba "$n mal resuelta" 1 accion comprobar
  prueba "$n reiniciar" 0 accion reiniciar
  prueba "$n tras reiniciar" 1 accion comprobar
  en_paquete "$(cargar_mision "$GB_ARCHIVO"; printf '%s' "$SOLUCION")"
  prueba "$n resuelta" 10 accion comprobar
  prueba "$n: pistas" 0 test "$(accion pista | grep -c 'Pista 1')" = 1
}
