#!/usr/bin/env bash
# Pruebas del instalador, con una carpeta personal de mentira: bash tests/instalar.sh
# shellcheck disable=SC2016,SC1090,SC1091,SC2034,SC2154
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"
HOME="$TMPDIR/casa con espacios"
unset XDG_DATA_HOME
export HOME
D=$HOME/.local/lib/bashgames
B=$HOME/.local/bin/bashgames
C=$HOME/.local/share/bash-completion/completions/bashgames
# Seguro: estas pruebas instalan y borran, así que solo pueden correr en la carpeta temporal.
if [[ -z $TMPDIR || $HOME != "$TMPDIR"/* ]]; then echo "HOME no es la carpeta de prueba: $HOME"; exit 1; fi
mkdir -p "$HOME"
instalar() { bash "$GB_RAIZ/instalar.sh" "$@"; }

prueba "quitar sin instalar" 0 instalar --quitar
prueba "opción desconocida" 2 instalar --nada
prueba "instala" 0 instalar
prueba "avisa si falta en el PATH" 0 bash -c 'bash "$GB_RAIZ/instalar.sh" | grep -q "export PATH"'
prueba "funciona desde otra carpeta" 0 bash -c 'cd / && "$HOME/.local/bin/bashgames" puntos'
prueba "la ayuda usa el nombre instalado" 0 bash -c '"$HOME/.local/bin/bashgames" --help | grep -q "^Uso: bashgames "'
prueba "sin instalar, usa el nombre del archivo" 0 bash -c 'bash "$GB_RAIZ/bashgames.sh" --help | grep -q "^Uso: bash bashgames.sh "'

# Actualizar: quita lo que sobra de la versión anterior y conserva el progreso.
mkdir -p "$HOME/.local/share/bashgames"
echo 'mision.1 100' > "$HOME/.local/share/bashgames/puntos"
touch "$D/viejo.sh"
prueba "actualiza" 0 instalar
prueba "no quedan archivos viejos" 1 test -e "$D/viejo.sh"
prueba "no quedan carpetas a medias" 0 test "$(find "$HOME/.local/lib" -mindepth 1 -maxdepth 1 | wc -l)" -eq 1
prueba "la copia instalada no se instala a sí misma" 1 bash "$D/instalar.sh"
prueba "sigue funcionando" 0 "$B" --help

# Autocompletado.
completar() { # PALABRA...
  COMP_WORDS=(bashgames "$@") COMP_CWORD=$#
  _bashgames
  echo "${COMPREPLY[*]}"
}
source "$C"
prueba "completa el juego" 0 test "$(completar se)" = seguridad
prueba "completa el nivel" 0 test "$(completar aventura '')" = '1 2 3'
mkdir -p "$HOME/.local/share/bashgames/misiones" && touch "$HOME/.local/share/bashgames/misiones/gatos.sh"
prueba "completa tus misiones" 0 test "$(completar mias probar g)" = gatos
prueba "completa todos los juegos del menú" 0 bash -c '
  source "$1"
  COMP_WORDS=(bashgames "") COMP_CWORD=1; _bashgames
  lista=$(sed -n "s/^  .\(aprender\|jugar\|progreso\|crear\)|\([a-z]*\).*/\2/p" "$GB_RAIZ/bashgames.sh")
  [[ $(wc -l <<< "$lista") -ge 21 ]] || { echo "no leo la lista de juegos"; exit 1; }
  for j in $lista; do
    [[ " ${COMPREPLY[*]} " == *" $j "* ]] || { echo "falta $j"; exit 1; }
  done' _ "$C"
for f in "$GB_RAIZ"/juegos/{inicio,misiones,taller,paquete}.sh; do source "$f"; done
for j in "inicio $TOTAL_INICIO" "misiones $TOTAL_MISIONES" "taller $TOTAL_TALLER" "permisos $TOTAL_PERMISOS" "sistemas $TOTAL_SISTEMAS" "seguridad $TOTAL_SEGURIDAD" "git $TOTAL_GIT" "docker $TOTAL_DOCKER"; do
  completar "${j% *}" '' > /dev/null
  prueba "completa los niveles de ${j% *}" 0 test "${#COMPREPLY[@]}" = "${j#* }"
done

prueba "quita" 0 bash "$D/instalar.sh" --quitar
prueba "no queda nada instalado" 1 test -e "$D" -o -L "$B" -o -e "$C"
prueba "conserva el progreso" 0 grep -qx 'mision.1 100' "$HOME/.local/share/bashgames/puntos"

# Lo que no es suyo no se toca, ni al instalar ni al quitar.
mkdir -p "$D" && echo mío > "$D/nota"
prueba "carpeta ajena: no instala" 1 instalar
prueba "carpeta ajena: no quita" 1 instalar --quitar
prueba "carpeta ajena: intacta" 0 grep -qx mío "$D/nota"
rm -rf "$D"
echo mío > "$B"
prueba "orden ajena: no instala" 1 instalar
prueba "orden ajena: intacta" 0 grep -qx mío "$B"
prueba "orden ajena: no deja nada a medias" 1 test -e "$D"

# Al descomprimir un ZIP se pueden perder los permisos de ejecución.
prueba "zip: funciona sin permisos de ejecución" 0 bash -c '
  copia="$TMPDIR/desde zip"
  mkdir "$copia" && cp -R "$GB_RAIZ"/{bashgames.sh,instalar.sh,README.md,lib,juegos,paquetes} "$copia"/ || exit 1
  find "$copia" -type f -exec chmod a-x {} + || exit 1
  bash "$copia/bashgames.sh" puntos | grep -q Récords || exit 1
  printf "%s\n" "pwd" "comprobar" "abandonar" | bash "$copia/bashgames.sh" git 1 2>&1 | grep -q "Todavía\|✘"'

echo "Pruebas del instalador: $ok correctas, $ko fallidas"
((ko == 0))
