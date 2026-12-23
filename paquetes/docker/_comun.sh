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

# --- Docker Compose ---
# Fija el nombre del proyecto: así todo lo que cree empieza por bashgames-,
# aunque el jugador ponga otro nombre a la carpeta o al archivo.
export COMPOSE_PROJECT_NAME=bashgames-tienda COMPOSE_MENU=0
unset COMPOSE_FILE COMPOSE_PROFILES COMPOSE_ENV_FILES
# contenedor SERVICIO: deja en REPLY su identificador, o falla si no hay ninguno.
contenedor() {
  REPLY=$(docker ps -aq --filter label=com.docker.compose.project=bashgames-tienda --filter "label=com.docker.compose.service=$1" 2> /dev/null | head -n 1)
  [[ -n $REPLY ]] || { mal "No hay ningún contenedor del servicio $1. ¿Has usado docker compose up -d?"; return 1; }
}
compose_valido() {
  if [[ ! -f tienda/compose.yaml ]]; then mal 'No encuentro tienda/compose.yaml.'; return 1; fi
  (cd tienda && docker compose config -q > /dev/null 2>&1) ||
    { mal 'compose.yaml tiene un error. Míralo con: docker compose config'; return 1; }
}
