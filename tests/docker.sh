#!/usr/bin/env bash
# Pruebas de las misiones de Docker: bash tests/docker.sh
# Necesitan Docker en marcha y la imagen alpine. Borran todo lo que se llame bashgames-*.
# shellcheck disable=SC2016,SC1091,SC2034,SC2154
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"
source "$GB_RAIZ/juegos/paquete.sh"
if ! disponible_docker || ! docker image inspect alpine > /dev/null 2>&1; then
  echo "Hace falta Docker en marcha y la imagen alpine (docker pull alpine)."
  exit 1
fi
restos() { { docker ps -a --format '{{.Names}}'; docker images --format '{{.Repository}}'; docker network ls --format '{{.Name}}'; docker volume ls --format '{{.Name}}'; } | grep '^bashgames-'; }

MAL=(''
  'docker run --name bashgames-hola alpine echo adios'
  'docker logs bashgames-misterio | sed -n "s/^clave: //p" > clave.txt'
  'docker exec bashgames-caja sh -c "cat /srv/*/tesoro.txt" > tesoro.txt; touch /tmp/visto-fuera; rm -f /tmp/visto-fuera'
  'printf "FROM alpine\\nCOPY saludo.txt /saludo.txt\\n" > app/Dockerfile; docker build -q -t bashgames-saludo app'
  'docker run --name bashgames-x -v bashgames-datos:/datos alpine sh -c "echo sigo aqui > /datos/nota.txt"'
  'docker run -d --name bashgames-api -e MODO=produccion alpine sleep 3600'
  'printf "FROM alpine\\nRUN adduser -D app\\nCOPY . /app\\nUSER app\\nCMD [\\"sh\\", \\"/app/programa.sh\\"]\\n" > app/Dockerfile; docker build -q -t bashgames-segura app'
  'docker network create bashgames-red; docker run --name bashgames-app --network bashgames-red alpine ping -c 1 -W 1 bashgames-db'
  'cd tienda; printf "  web:\n    image: alpine\n    command: sleep 3600\n" >> compose.yaml; docker compose up -d'
  'cd tienda; printf "    depends_on: [db]\n" >> compose.yaml; docker compose up -d'
  'cd tienda; sed -n "s/^ *CLAVE: /CLAVE=/p" compose.yaml > .env; sed -i "s/CLAVE: .*/CLAVE: \${CLAVE}/" compose.yaml; docker compose up -d'
  'cd tienda; docker compose logs | grep -oE "AVISO E[0-9]+" | head -n 1 | cut -d" " -f2 > ../codigo.txt; docker compose down -v')
# Un contenedor ajeno no se toca.
docker run -d --name ajeno-bashgames-prueba alpine sleep 600 > /dev/null
for ((i = 1; i <= TOTAL_DOCKER; i++)); do probar_paquete "${D_ARCHIVOS[i]}" "${MAL[i]}"; done
terminar_partida
prueba "no queda nada de las misiones" 1 restos
prueba "no toca lo de otros" 0 docker inspect ajeno-bashgames-prueba
docker rm -f ajeno-bashgames-prueba > /dev/null

echo "Pruebas de Docker: $ok correctas, $ko fallidas"
((ko == 0))
