# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Listo para producción (opciones de run)'
TEXTO='Arranca en segundo plano un contenedor bashgames-api, con la imagen alpine y la orden
sleep 3600, que tenga:
  - la variable de entorno MODO con el valor produccion
  - un máximo de 64 MB de memoria
  - reinicio automático, salvo que lo pares tú (unless-stopped)'
PISTAS=('Las opciones son -d, --name, -e, --memory y --restart. Todas van ANTES de la imagen.'
  'docker run -d --name bashgames-api -e MODO=produccion --memory 64m --restart unless-stopped alpine sleep 3600')
SOLUCION='docker run -d --name bashgames-api -e MODO=produccion --memory 64m --restart unless-stopped alpine sleep 3600
docker inspect bashgames-api | grep -i memory'
LECCION='Sin límite, un contenedor puede agotar la memoria de todo el equipo. docker stats muestra lo que gasta cada uno.'

preparar() { limpiar_docker; }
comprobar() {
  hay container bashgames-api || return 1
  en_marcha bashgames-api || { mal 'El contenedor no está en marcha.'; return 1; }
  dato container bashgames-api '{{range .Config.Env}}{{println .}}{{end}}' | grep -qx 'MODO=produccion' || { mal 'Falta la variable MODO=produccion.'; return 1; }
  [[ $(dato container bashgames-api '{{.HostConfig.Memory}}') == 67108864 ]] || { mal 'El límite de memoria no es de 64 MB.'; return 1; }
  [[ $(dato container bashgames-api '{{.HostConfig.RestartPolicy.Name}}') == unless-stopped ]] || { mal 'La política de reinicio no es unless-stopped.'; return 1; }
}
