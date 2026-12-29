# shellcheck shell=bash
# Autocompletado de BashGames. Lo copia instalar.sh.
_bashgames() {
  local actual=${COMP_WORDS[COMP_CWORD]} opciones='' f
  COMPREPLY=()
  if ((COMP_CWORD == 1)); then
    opciones='inicio misiones permisos sistemas seguridad git docker taller historia quiz contrarreloj aventura averia duelo reto diario fallos examen puntos certificado chuleta comandos ajustes mias --help'
  elif ((COMP_CWORD == 2)); then
    case ${COMP_WORDS[1]} in
      inicio) opciones=$(printf '%s ' {1..10}) ;;
      misiones) opciones=$(printf '%s ' {1..28}) ;;
      git | sistemas | docker) opciones=$(printf '%s ' {1..12}) ;;
      permisos | seguridad | taller) opciones=$(printf '%s ' {1..8}) ;;
      aventura) opciones='1 2 3' ;;
      mias)
        opciones='nueva probar instalar'
        for f in "${XDG_DATA_HOME:-$HOME/.local/share}"/bashgames/misiones/*.sh; do
          if [[ -f $f ]]; then f=${f##*/}; opciones+=" ${f%.sh}"; fi
        done
        ;;
    esac
  elif ((COMP_CWORD == 3)) && [[ ${COMP_WORDS[1]} == mias ]]; then
    case ${COMP_WORDS[2]} in
      instalar) mapfile -t COMPREPLY < <(compgen -f -- "$actual"); return ;;
      probar) for f in "${XDG_DATA_HOME:-$HOME/.local/share}"/bashgames/misiones/*.sh; do
        if [[ -f $f ]]; then f=${f##*/}; opciones+=" ${f%.sh}"; fi
      done ;;
    esac
  fi
  mapfile -t COMPREPLY < <(compgen -W "$opciones" -- "$actual")
}
complete -F _bashgames bashgames
