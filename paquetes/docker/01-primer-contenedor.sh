# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Tu primer contenedor (run)'
TEXTO='Una IMAGEN es una plantilla (un sistema de archivos con programas). Un CONTENEDOR
es un proceso aislado que nace de ella.

Crea un contenedor llamado bashgames-hola, con la imagen alpine, que escriba:
    hola desde docker
No uses --rm: lo borraría al terminar, y aquí debe quedar parado.'
PISTAS=('docker run crea y arranca. El nombre se pone con --name, antes de la imagen.'
  'docker run --name bashgames-hola alpine echo hola desde docker')
SOLUCION='docker run --name bashgames-hola alpine echo hola desde docker
docker ps -a'
LECCION='Un contenedor vive lo que vive su proceso principal. docker ps -a muestra también los que ya terminaron.'

preparar() { limpiar_docker; }
comprobar() {
  hay container bashgames-hola || return 1
  [[ $(dato container bashgames-hola '{{.Config.Image}}') == alpine* ]] || { mal 'El contenedor debe usar la imagen alpine.'; return 1; }
  [[ $(docker logs bashgames-hola 2>&1) == 'hola desde docker' ]] || { mal 'El contenedor no ha escrito "hola desde docker".'; return 1; }
}
