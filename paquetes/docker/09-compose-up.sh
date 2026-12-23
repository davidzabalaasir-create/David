# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Todo en un archivo (compose up)'
TEXTO='Con Docker Compose describes tus contenedores en un archivo y los arrancas todos con
una sola orden. En tienda/ hay un compose.yaml con un servicio, db. Añádele otro:
  - se llama web y usa la imagen alpine
  - ejecuta: sleep 3600                 (command)
  - tiene la variable MODO=produccion   (environment)
Después, ponlos en marcha en segundo plano desde la carpeta tienda.
En YAML manda la sangría: web va a la misma altura que db, con espacios.'
COMANDOS=('cat compose.yaml|mira cómo está escrito el servicio db' 'nano compose.yaml|edita el archivo (o vim, el que prefieras)' 'docker compose config|revisa el archivo y avisa de los errores'
  'docker compose up -d|crea y arranca todos los servicios, en segundo plano' 'docker compose ps|lista los servicios en marcha')
PISTAS=('Copia el bloque de db, cámbiale el nombre a web y ajusta command y environment.'
  'Dentro de services: "  web:", "    image: alpine", "    command: sleep 3600", "    environment:", "      MODO: produccion". Luego, docker compose up -d')
SOLUCION="cd tienda
cat >> compose.yaml << 'FIN'
  web:
    image: alpine
    command: sleep 3600
    init: true
    environment:
      MODO: produccion
FIN
docker compose up -d"
LECCION='Si cambias el archivo, repite docker compose up -d: solo recrea lo que ha cambiado.'

preparar() {
  limpiar_docker
  mkdir tienda
  printf '%s\n' 'services:' '  db:' '    image: alpine' '    command: sleep 3600' '    init: true' '    environment:' '      MODO: datos' > tienda/compose.yaml
}
comprobar() {
  local s
  compose_valido || return 1
  for s in db web; do
    contenedor "$s" || return 1
    en_marcha "$REPLY" || { mal "El servicio $s no está en marcha."; return 1; }
  done
  [[ $(dato container "$REPLY" '{{.Config.Image}} {{.Config.Cmd}}') == 'alpine'*' [sleep 3600]' ]] || { mal 'web no usa alpine, o no ejecuta sleep 3600.'; return 1; }
  dato container "$REPLY" '{{range .Config.Env}}{{println .}}{{end}}' | grep -qx 'MODO=produccion' || { mal 'web no tiene la variable MODO=produccion.'; return 1; }
}
