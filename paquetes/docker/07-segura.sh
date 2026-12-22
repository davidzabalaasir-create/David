# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Una imagen segura (USER y .dockerignore)'
TEXTO='app/Dockerfile funciona, pero tiene dos problemas graves:
  - el programa se ejecuta como root dentro del contenedor
  - COPY . mete en la imagen secreto.env, con una contraseña

Arréglalo para que se ejecute como un usuario normal y sin secreto.env en la imagen,
y constrúyela con el nombre bashgames-segura. Debe seguir escribiendo "funciona", y
app/secreto.env debe seguir en tu carpeta.'
PISTAS=('En alpine, RUN adduser -D app crea un usuario, y USER app lo activa. Lo que nombres en .dockerignore no se copia.'
  'echo secreto.env > app/.dockerignore, añade RUN adduser -D app y USER app antes de CMD, y docker build -t bashgames-segura app')
SOLUCION="echo secreto.env > app/.dockerignore
cat > app/Dockerfile << 'FIN'
FROM alpine
RUN adduser -D app
COPY . /app
USER app
CMD [\"sh\", \"/app/programa.sh\"]
FIN
docker build -t bashgames-segura app"
LECCION='Borrar el secreto con RUN rm no sirve: sigue en la capa anterior, y cualquiera con la imagen puede sacarlo.'

preparar() {
  limpiar_docker
  mkdir app
  echo 'echo funciona' > app/programa.sh
  echo "CLAVE=$RANDOM" > app/secreto.env
  printf 'FROM alpine\nCOPY . /app\nCMD ["sh", "/app/programa.sh"]\n' > app/Dockerfile
}
comprobar() {
  local uid
  hay image bashgames-segura || return 1
  [[ -f app/secreto.env ]] || { mal 'app/secreto.env debe seguir en tu carpeta.'; return 1; }
  if grep -iE '^ *RUN .*rm ' app/Dockerfile | grep -q secreto; then mal 'Borrarlo con RUN rm no basta: sigue en la capa anterior.'; return 1; fi
  [[ $(timeout 20 docker run --rm --name bashgames-prueba bashgames-segura 2>&1) == funciona ]] || { mal 'La imagen ya no escribe "funciona".'; return 1; }
  uid=$(docker run --rm --name bashgames-prueba --entrypoint id bashgames-segura -u 2> /dev/null)
  [[ $uid =~ ^[1-9][0-9]*$ ]] || { mal 'El programa todavía se ejecuta como root.'; return 1; }
  [[ -z $(docker run --rm --name bashgames-prueba -u 0 --entrypoint find bashgames-segura / -xdev -name secreto.env 2> /dev/null) ]] || { mal 'secreto.env está dentro de la imagen.'; return 1; }
}
