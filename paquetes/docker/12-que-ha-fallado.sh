# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='¿Cuál ha fallado? (logs y down)'
TEXTO='El proyecto de tienda/ tiene 4 servicios, y uno se ha caído al arrancar.
  1. Averigua cuál es.
  2. En sus registros hay un código de error, como E1234. Guárdalo en codigo.txt,
     en la carpeta del juego (fuera de tienda/).
  3. Retira el proyecto entero: contenedores, red y también sus volúmenes.
Ojo: el que se ha caído no es el único que escribe avisos.'
COMANDOS=('docker compose ps -a|estado de todos los servicios, con los que han terminado' 'docker compose logs SERVICIO|lo que ha escrito uno de ellos'
  'echo E1234 > ../codigo.txt|escribe el archivo en la carpeta de arriba' 'docker compose down -v|borra contenedores y red; con -v, también los volúmenes')
PISTAS=('docker compose ps -a: el que busques estará en "Exited" con un número distinto de 0.'
  'docker compose logs SERVICIO te da el código. Guárdalo antes de docker compose down -v, que borra los registros.')
SOLUCION='cd tienda
docker compose ps -a
caido=$(docker compose ps -a --format "{{.Service}} {{.ExitCode}}" | awk "\$2 != 0 {print \$1}")
docker compose logs "$caido" | grep -oE "ERROR E[0-9]+" | cut -d" " -f2 > ../codigo.txt
docker compose down -v'
LECCION='Sin -v, down conserva los volúmenes: es lo que quieres casi siempre. Con -v, los datos se van.'

preparar() {
  local s codigos=()
  limpiar_docker
  mkdir tienda
  barajar web pagos correo buscador
  mapfile -t codigos < <(shuf -i 1000-9999 -n 4)
  echo "E${codigos[0]}" > "$GB_ESTADO/codigo"
  {
    echo 'services:'
    for s in 0 1 2 3; do
      printf '  %s:\n    image: alpine\n    init: true\n    volumes:\n      - datos:/datos\n' "${BARAJADO[s]}"
      if ((s == 0)); then
        printf '    command: sh -c "echo iniciando; echo ERROR E%s sin configuracion; exit 3"\n' "${codigos[s]}"
      else
        printf '    command: sh -c "echo iniciando; echo AVISO E%s reintento; exec sleep 3600"\n' "${codigos[s]}"
      fi
    done
    printf 'volumes:\n  datos:\n'
  } > "$GB_ESTADO/compose.yaml"
  # Se levanta con los códigos, pero en el archivo no se ven: hay que mirar los registros.
  sed -E 's/E[0-9]{4} (sin configuracion|reintento)/.../; s/ERROR \.\.\.; exit 3/.../; s/AVISO \.\.\.; exec sleep 3600/.../' "$GB_ESTADO/compose.yaml" > tienda/compose.yaml
  docker compose -f "$GB_ESTADO/compose.yaml" --project-directory tienda up -d > /dev/null 2>&1 ||
    { mal 'Docker no ha podido levantar el proyecto.'; return 1; }
}
comprobar() {
  if [[ ! -f codigo.txt ]]; then mal 'No encuentro codigo.txt en la carpeta del juego.'; return 1; fi
  [[ $(tr -d '[:space:]' < codigo.txt) == "$(< "$GB_ESTADO/codigo")" ]] || { mal 'codigo.txt no tiene el código del servicio caído.'; return 1; }
  [[ -z $(docker ps -aq --filter label=com.docker.compose.project=bashgames-tienda) ]] || { mal 'Quedan contenedores del proyecto.'; return 1; }
  [[ -z $(docker network ls -q --filter label=com.docker.compose.project=bashgames-tienda) ]] || { mal 'Queda la red del proyecto.'; return 1; }
  [[ -z $(docker volume ls -q --filter label=com.docker.compose.project=bashgames-tienda) ]] || { mal 'Queda el volumen del proyecto: down lo borra con -v.'; return 1; }
}
