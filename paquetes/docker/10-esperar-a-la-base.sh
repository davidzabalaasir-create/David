# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Primero la base de datos (depends_on)'
TEXTO='En tienda/, app se conecta a db nada más arrancar y falla: db tarda 3 segundos en
estar lista. Compruébalo con docker compose up -d y docker compose logs app.
db ya tiene un healthcheck, que dice cuándo está lista de verdad.

Cambia compose.yaml para que app espere a que db esté sana, y vuelve a levantarlo.
app debe terminar bien. No cambies los command: nada de esperar "a ojo" con sleep.'
COMANDOS=('docker compose up -d|crea y arranca los servicios, o recrea los que han cambiado' 'docker compose ps -a|estado de todos, también de los que han terminado'
  'docker compose logs app|lo que ha escrito app' 'depends_on|en compose.yaml: de qué servicios depende este' 'condition: service_healthy|espera a que pase el healthcheck, no solo a que arranque')
PISTAS=('depends_on: [db] a secas solo espera a que db arranque. Hace falta la forma larga, con condition.'
  'Dentro de app: "    depends_on:", "      db:", "        condition: service_healthy". Después, docker compose up -d')
SOLUCION="cd tienda
cat >> compose.yaml << 'FIN'
    depends_on:
      db:
        condition: service_healthy
FIN
docker compose up -d
docker compose logs app"
LECCION='Arrancado no significa listo. Aun así, un buen programa reintenta la conexión: la base también puede caerse más tarde.'

preparar() {
  limpiar_docker
  mkdir tienda
  cat > tienda/compose.yaml << 'FIN'
services:
  db:
    image: alpine
    init: true
    command: sh -c "sleep 3; exec nc -lk -p 5432 -e echo conectado"
    healthcheck:
      test: ["CMD", "nc", "-z", "127.0.0.1", "5432"]
      interval: 1s
      retries: 20
  app:
    image: alpine
    command: sh -c "nc -w 2 db 5432 < /dev/null || { echo sin conexion; exit 1; }"
FIN
}
comprobar() {
  local q
  compose_valido || return 1
  for q in 'sh -c "sleep 3; exec nc -lk -p 5432 -e echo conectado"' 'sh -c "nc -w 2 db 5432 < /dev/null || { echo sin conexion; exit 1; }"'; do
    grep -qF -- "$q" tienda/compose.yaml || { mal 'Los command de db y app deben quedar como estaban.'; return 1; }
  done
  (cd tienda && docker compose config 2> /dev/null) | grep -q 'condition: service_healthy' || { mal 'app no espera a que db esté sana.'; return 1; }
  contenedor app || return 1
  [[ $(dato container "$REPLY" '{{.State.Status}} {{.State.ExitCode}}') == 'exited 0' && $(docker logs "$REPLY" 2>&1) == *conectado* ]] ||
    { mal 'app no ha llegado a conectar. ¿Has repetido docker compose up -d?'; return 1; }
}
