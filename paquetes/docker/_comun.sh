# shellcheck shell=bash
# Funciones comunes de las misiones de Docker. Todo lo que crean se llama
# bashgames-ALGO: es lo que borra limpiar_docker (lib/comun.sh) al salir.
if [[ -n ${GB_ESTADO:-} && -d $GB_ESTADO ]]; then touch "$GB_ESTADO/docker"; fi

dato() { docker inspect --type "$1" -f "$3" "$2" 2> /dev/null; } # TIPO NOMBRE FORMATO
hay() { dato "$1" "$2" . > /dev/null || { mal "No existe $2 ($1)."; return 1; }; }
en_marcha() { [[ $(dato container "$1" '{{.State.Running}}') == true ]]; }
# Un contenedor que espera, pero se detiene al instante cuando se le pide.
espera() { # NOMBRE [ORDEN PREVIA]
  docker run -d --name "$1" alpine sh -c "trap 'exit 0' TERM; ${2:-:}; sleep 3600 & wait" > /dev/null
}
