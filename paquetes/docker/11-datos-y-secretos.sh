# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Ni datos perdidos ni claves a la vista (.env)'
TEXTO='El compose.yaml de tienda/ tiene dos problemas: la clave de db está escrita en él,
y los datos se pierden al borrar el contenedor.
  1. Lleva la clave a un archivo tienda/.env, con la línea CLAVE=...
     y en compose.yaml usa ${CLAVE} en su lugar.
  2. Guarda /datos de db en un volumen llamado datos. Hay que ponerlo en el
     servicio y declararlo al final del archivo, en volumes.
Después, levanta el proyecto.'
COMANDOS=('cat compose.yaml|mira cómo está ahora' 'nano .env|variables que Compose lee solo, una por línea' '${CLAVE}|en compose.yaml, se sustituye por el valor de .env'
  'volumes|en un servicio, qué monta y dónde; al final, qué volúmenes existen' 'docker compose config|enseña el resultado, con las variables ya puestas' 'docker compose up -d|aplica los cambios')
PISTAS=('En el servicio: "    volumes:" y "      - datos:/datos". Al final del archivo, sin sangría: "volumes:" y debajo "  datos:".'
  'Para la clave: grep CLAVE compose.yaml te la enseña; ponla en .env como CLAVE=valor y deja en compose.yaml CLAVE: ${CLAVE}')
SOLUCION="cd tienda
sed -n 's/^ *CLAVE: /CLAVE=/p' compose.yaml > .env
sed -i 's/CLAVE: .*/CLAVE: \${CLAVE}/' compose.yaml
cat >> compose.yaml << 'FIN'
    volumes:
      - datos:/datos
volumes:
  datos:
FIN
docker compose up -d"
LECCION='compose.yaml va a Git; .env, a .gitignore. Se suele subir un .env.example con los nombres y sin los valores.'

preparar() {
  limpiar_docker
  mkdir tienda
  echo "azul-$RANDOM$RANDOM" > "$GB_ESTADO/clave"
  printf '%s\n' 'services:' '  db:' '    image: alpine' '    command: sleep 3600' '    init: true' '    environment:' "      CLAVE: $(< "$GB_ESTADO/clave")" > tienda/compose.yaml
}
comprobar() {
  local clave
  clave=$(< "$GB_ESTADO/clave")
  compose_valido || return 1
  if grep -qF "$clave" tienda/compose.yaml; then mal 'La clave sigue escrita en compose.yaml.'; return 1; fi
  if [[ ! -f tienda/.env ]] || ! grep -qF "$clave" tienda/.env; then mal 'La clave no está en tienda/.env.'; return 1; fi
  contenedor db || return 1
  en_marcha "$REPLY" || { mal 'El servicio db no está en marcha.'; return 1; }
  dato container "$REPLY" '{{range .Config.Env}}{{println .}}{{end}}' | grep -qxF "CLAVE=$clave" || { mal 'A db no le llega la clave. Revisa .env y repite docker compose up -d.'; return 1; }
  dato container "$REPLY" '{{range .Mounts}}{{.Type}} {{.Name}} {{.Destination}}{{println}}{{end}}' | grep -qx 'volume bashgames-tienda_datos /datos' ||
    { mal 'db no guarda /datos en el volumen datos.'; return 1; }
}
