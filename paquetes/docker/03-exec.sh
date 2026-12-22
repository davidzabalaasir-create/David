# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Entrar en un contenedor (exec)'
TEXTO='bashgames-caja está en marcha. Dentro, en algún sitio de /srv, hay un archivo
llamado tesoro.txt.
  1. Copia su contenido a tesoro.txt en tu carpeta (fuera del contenedor).
  2. Crea DENTRO del contenedor el archivo vacío /tmp/visto.'
PISTAS=('docker exec NOMBRE ORDEN ejecuta algo dentro. Con docker exec -it NOMBRE sh abres un terminal.'
  'docker exec bashgames-caja find /srv -name tesoro.txt   y luego docker exec ... cat RUTA > tesoro.txt')
SOLUCION='ruta=$(docker exec bashgames-caja find /srv -name tesoro.txt)
docker exec bashgames-caja cat "$ruta" > tesoro.txt
docker exec bashgames-caja touch /tmp/visto'
LECCION='Lo que cambias con exec se pierde al recrear el contenedor: sirve para mirar, no para configurar. Eso va en el Dockerfile.'

preparar() {
  local d=$((RANDOM % 9 + 1))
  limpiar_docker
  echo "moneda-$RANDOM" > "$GB_ESTADO/tesoro"
  espera bashgames-caja &&
    docker exec bashgames-caja sh -c "mkdir -p /srv/a1 /srv/a2 /srv/a3 /srv/a4 /srv/a5 /srv/a6 /srv/a7 /srv/a8 /srv/a9; echo $(< "$GB_ESTADO/tesoro") > /srv/a$d/tesoro.txt"
}
comprobar() {
  [[ -f tesoro.txt && $(< tesoro.txt) == "$(< "$GB_ESTADO/tesoro")" ]] || { mal 'tesoro.txt no tiene el contenido correcto en tu carpeta.'; return 1; }
  en_marcha bashgames-caja || { mal 'bashgames-caja debe seguir en marcha.'; return 1; }
  docker exec bashgames-caja test -f /tmp/visto || { mal 'No encuentro /tmp/visto dentro del contenedor.'; return 1; }
}
