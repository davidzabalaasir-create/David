#!/usr/bin/env bash
# Instala BashGames para tu usuario, sin root. Para actualizar, ejecútalo desde la versión nueva.
#   ./instalar.sh            instala o actualiza
#   ./instalar.sh --quitar   desinstala, sin tocar tu progreso

if [[ -z ${BASH_VERSINFO:-} ]] || ((BASH_VERSINFO[0] < 4)); then
  echo "BashGames necesita Bash 4 o superior." >&2
  exit 1
fi

ORIGEN=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
DATOS=${XDG_DATA_HOME:-$HOME/.local/share}
DESTINO=$HOME/.local/lib/bashgames
ENLACE=$HOME/.local/bin/bashgames
COMPLETADO=$DATOS/bash-completion/completions/bashgames
MARCA=.instalado # identifica lo que ha creado este script
ORDEN=$DESTINO/bashgames.sh

fallo() { echo "✘ $*" >&2; exit 1; }

# Nunca se sustituye ni se borra algo que no haya puesto este script.
comprobar_propios() {
  if [[ -e $DESTINO || -L $DESTINO ]] && [[ -L $DESTINO || ! -f $DESTINO/$MARCA ]]; then
    fallo "Ya existe $DESTINO y no es de BashGames. No lo toco."
  fi
  if [[ -e $ENLACE || -L $ENLACE ]] && [[ $(readlink "$ENLACE") != "$ORDEN" ]]; then
    fallo "Ya existe $ENLACE y no es de BashGames. No lo toco."
  fi
  if [[ -e $COMPLETADO ]] && ! grep -q '^# Autocompletado de BashGames' "$COMPLETADO"; then
    fallo "Ya existe $COMPLETADO y no es de BashGames. No lo toco."
  fi
}

instalar() {
  local nuevo="$DESTINO.nuevo.$$" viejo="$DESTINO.viejo.$$"
  if [[ $ORIGEN == "$(cd "$DESTINO" 2> /dev/null && pwd -P)" ]]; then
    fallo "Esta es la copia instalada. Para actualizar, ejecuta instalar.sh desde la versión nueva."
  fi
  comprobar_propios
  mkdir -p "$nuevo" "$(dirname "$ENLACE")" "$(dirname "$COMPLETADO")" || fallo "No puedo crear las carpetas."
  # La copia se completa aparte: si algo falla, la versión anterior sigue intacta.
  if ! cp -R "$ORIGEN"/{bashgames.sh,instalar.sh,README.md,docs,lib,juegos,paquetes} "$nuevo"/ || ! touch "$nuevo/$MARCA"; then
    rm -rf "$nuevo"
    fallo "No he podido copiar los archivos."
  fi
  if [[ -d $DESTINO ]]; then mv "$DESTINO" "$viejo" || { rm -rf "$nuevo"; fallo "No puedo sustituir la versión anterior."; }; fi
  if ! mv "$nuevo" "$DESTINO"; then
    if [[ -d $viejo ]]; then mv "$viejo" "$DESTINO"; fi
    rm -rf "$nuevo"
    fallo "No he podido instalar la versión nueva."
  fi
  rm -rf "$viejo"
  chmod +x "$ORDEN" "$DESTINO/instalar.sh"
  if [[ ! -L $ENLACE ]]; then ln -s "$ORDEN" "$ENLACE" || fallo "No puedo crear $ENLACE."; fi
  cp "$DESTINO/lib/completado.bash" "$COMPLETADO" || fallo "No puedo crear $COMPLETADO."

  echo "✔ BashGames instalado en $DESTINO"
  if [[ :$PATH: == *":$HOME/.local/bin:"* ]]; then
    echo "Abre una terminal nueva y escribe: bashgames"
  else
    echo "Falta un paso: ~/.local/bin no está en tu PATH. Ejecuta esto y abre una terminal nueva:"
    # shellcheck disable=SC2016
    echo "  echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc"
  fi
  echo "El tabulador completa los juegos si tienes el paquete bash-completion."
  echo "Para desinstalar: $DESTINO/instalar.sh --quitar"
}

quitar() {
  if [[ ! -e $DESTINO && ! -L $ENLACE && ! -e $COMPLETADO ]]; then echo "BashGames no está instalado."; return; fi
  comprobar_propios
  rm -f "$ENLACE" "$COMPLETADO"
  rm -rf "$DESTINO"
  echo "✔ BashGames desinstalado."
  if [[ -d $DATOS/bashgames ]]; then echo "Tu progreso sigue en $DATOS/bashgames. Bórralo tú si ya no lo quieres."; fi
}

case ${1:-} in
  '') instalar ;;
  --quitar) quitar ;;
  *) echo "Uso: ./instalar.sh [--quitar]" >&2; exit 2 ;;
esac
