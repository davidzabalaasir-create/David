#!/usr/bin/env bash
# Juega dentro de un contenedor: nada de lo que hagas toca tus archivos ni tu sistema.
#   bash jugar-en-docker.sh [JUEGO] [ARGUMENTOS]   igual que bashgames.sh
#   bash jugar-en-docker.sh --quitar               borra la imagen y conserva el progreso

CARPETA=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P) || exit 1
# Sin el prefijo "bashgames-": las misiones de Docker borran todo lo que empieza así.
IMAGEN=bashgames
VOLUMEN=progreso-bashgames
DATOS=/home/jugador/.local/share/bashgames

fallo() { printf '✘ %s\n' "$1" >&2; exit 1; }

command -v docker > /dev/null || fallo "No encuentro Docker. Instálalo desde https://docs.docker.com/get-docker/"
docker info > /dev/null 2>&1 || fallo "Docker no responde. Comprueba que está en marcha y que tu usuario puede usarlo (prueba: docker info)."

if [[ ${1:-} == --quitar ]]; then
  if docker image inspect "$IMAGEN" > /dev/null 2>&1; then docker rmi "$IMAGEN" > /dev/null || exit 1; fi
  echo "Imagen borrada. Tu progreso sigue guardado; para borrarlo también: docker volume rm $VOLUMEN"
  exit 0
fi

preparar() { # IMAGEN_BASE
  docker build --quiet --tag "$IMAGEN" --build-arg "BASE=$1" --file - "$CARPETA" << FIN
ARG BASE
FROM \$BASE
RUN apt-get update && apt-get install -y --no-install-recommends \\
    bash bsdextrautils curl file gawk git iproute2 jq less lsof nano openssh-client procps python3 vim-tiny xxd \\
    && rm -rf /var/lib/apt/lists/*
RUN useradd --create-home --shell /bin/bash jugador && mkdir -p $DATOS && chown -R jugador: /home/jugador/.local
COPY bashgames.sh README.md /bashgames/
COPY lib /bashgames/lib
COPY juegos /bashgames/juegos
COPY paquetes /bashgames/paquetes
RUN chmod -R a+rX /bashgames
USER jugador
ENV LANG=C.UTF-8 GB_EN_DOCKER=1
WORKDIR $DATOS
ENTRYPOINT ["bash", "/bashgames/bashgames.sh"]
FIN
}

existe=1
if ! docker image inspect "$IMAGEN" > /dev/null 2>&1; then
  existe=0
  echo "Preparo el contenedor. Solo tarda la primera vez..."
fi
# Con todo ya descargado es instantáneo, y así recoge las versiones nuevas del juego.
if ! error=$(preparar ubuntu:24.04 2>&1) && ! error=$(preparar mirror.gcr.io/library/ubuntu:24.04 2>&1); then
  if ((!existe)); then
    printf '%s\n' "$error" >&2
    fallo "No he podido preparar el contenedor. ¿Hay conexión a Internet?"
  fi
  echo "No he podido actualizar el contenedor: uso el que ya tenías."
fi

terminal=()
if [[ -t 0 && -t 1 ]]; then terminal=(--tty); fi
# Sin red, sin privilegios y sin ninguna carpeta tuya: solo un volumen con el progreso.
exec docker run --rm --init --interactive "${terminal[@]}" --hostname bashgames \
  --network none --cap-drop ALL --security-opt no-new-privileges --pids-limit 500 --memory 1g \
  --env "TERM=${TERM:-xterm}" ${NO_COLOR:+--env "NO_COLOR=$NO_COLOR"} \
  ${GB_SIN_ANIMACIONES:+--env "GB_SIN_ANIMACIONES=$GB_SIN_ANIMACIONES"} \
  --volume "$VOLUMEN:$DATOS" "$IMAGEN" "$@"
