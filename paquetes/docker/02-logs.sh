# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Qué ha dicho (logs y stop)'
TEXTO='El contenedor bashgames-misterio está en marcha en segundo plano. Al arrancar
escribió una clave, pero nadie la vio.
  1. Guarda la clave (solo la palabra tras "clave:") en clave.txt.
  2. Detén el contenedor, sin borrarlo.'
PISTAS=('docker logs NOMBRE muestra todo lo que ha escrito un contenedor.'
  'docker logs bashgames-misterio, y después docker stop bashgames-misterio')
SOLUCION="docker ps
docker logs bashgames-misterio | sed -n 's/^clave: //p' > clave.txt
docker stop bashgames-misterio"
LECCION='docker stop pide al proceso que termine (SIGTERM) y, si no lo hace en 10 segundos, lo mata. Con logs -f lo sigues en directo.'

preparar() {
  limpiar_docker
  echo "faro$RANDOM" > "$GB_ESTADO/clave"
  espera bashgames-misterio "echo arrancando; echo clave: $(< "$GB_ESTADO/clave"); echo listo"
}
comprobar() {
  [[ -f clave.txt && $(awk 'NF {print $NF}' clave.txt) == "$(< "$GB_ESTADO/clave")" ]] || { mal 'clave.txt no tiene la clave.'; return 1; }
  hay container bashgames-misterio || return 1
  if en_marcha bashgames-misterio; then mal 'El contenedor sigue en marcha.'; return 1; fi
}
