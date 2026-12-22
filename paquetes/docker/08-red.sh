# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Que se hablen (redes)'
TEXTO='bashgames-db está en marcha, pero en la red por defecto los contenedores no se
encuentran por su nombre. En una red propia, sí.
  1. Crea una red llamada bashgames-red.
  2. Conecta a ella bashgames-db, sin pararlo ni recrearlo.
  3. Lanza en esa red un contenedor bashgames-app, de alpine, que ejecute
     ping -c 1 bashgames-db   (sin --rm, para poder comprobarlo).'
PISTAS=('docker network create RED crea la red y docker network connect RED CONTENEDOR lo conecta.'
  'docker run --name bashgames-app --network bashgames-red alpine ping -c 1 bashgames-db')
SOLUCION='docker network create bashgames-red
docker network connect bashgames-red bashgames-db
docker run --name bashgames-app --network bashgames-red alpine ping -c 1 bashgames-db'
LECCION='Docker Compose hace esto solo: crea una red para el proyecto, y cada servicio encuentra a los demás por su nombre.'

preparar() {
  limpiar_docker
  espera bashgames-db && dato container bashgames-db '{{.Id}}' > "$GB_ESTADO/db"
}
comprobar() {
  hay network bashgames-red || return 1
  en_marcha bashgames-db && [[ $(dato container bashgames-db '{{.Id}}') == "$(< "$GB_ESTADO/db")" ]] || { mal 'bashgames-db debe seguir en marcha y ser el mismo contenedor.'; return 1; }
  dato container bashgames-db '{{json .NetworkSettings.Networks}}' | grep -q '"bashgames-red"' || { mal 'bashgames-db no está conectado a bashgames-red.'; return 1; }
  hay container bashgames-app || return 1
  dato container bashgames-app '{{json .NetworkSettings.Networks}}' | grep -q '"bashgames-red"' || { mal 'bashgames-app no está en bashgames-red.'; return 1; }
  [[ $(dato container bashgames-app '{{.State.ExitCode}} {{.State.Running}}') == '0 false' && $(docker logs bashgames-app 2>&1) == *'bashgames-db'* ]] || { mal 'bashgames-app no ha podido hacer ping a bashgames-db.'; return 1; }
}
