# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Datos que sobreviven (volúmenes)'
TEXTO='Al borrar un contenedor se pierde lo que escribió. Un VOLUMEN vive aparte.
  1. Crea un volumen llamado bashgames-datos.
  2. Con un contenedor de alpine que lo monte en /datos, escribe en él el archivo
     nota.txt con el texto: sigo aqui
  3. No dejes ningún contenedor: usa --rm.'
PISTAS=('El volumen se monta con -v NOMBRE:/carpeta. Para usar > dentro del contenedor hace falta sh -c.'
  "docker run --rm -v bashgames-datos:/datos alpine sh -c 'echo sigo aqui > /datos/nota.txt'")
SOLUCION="docker volume create bashgames-datos
docker run --rm -v bashgames-datos:/datos alpine sh -c 'echo sigo aqui > /datos/nota.txt'
docker run --rm -v bashgames-datos:/datos alpine cat /datos/nota.txt"
LECCION='Sin sh -c, el > lo interpreta tu terminal y el archivo acaba en tu equipo, no en el contenedor.'

preparar() { limpiar_docker; }
comprobar() {
  hay volume bashgames-datos || return 1
  [[ $(docker run --rm --name bashgames-prueba -v bashgames-datos:/v:ro alpine cat /v/nota.txt 2> /dev/null) == 'sigo aqui' ]] || { mal 'El volumen no tiene nota.txt con el texto pedido.'; return 1; }
  [[ -z $(docker ps -aq --filter volume=bashgames-datos) ]] || { mal 'Queda un contenedor que usa el volumen: bórralo con docker rm.'; return 1; }
}
