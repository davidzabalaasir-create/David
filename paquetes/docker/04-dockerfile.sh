# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Tu primera imagen (Dockerfile)'
TEXTO='En app/ hay un saludo.txt. Escribe app/Dockerfile para crear una imagen que:
  - parta de alpine                     (FROM)
  - lleve saludo.txt en /saludo.txt     (COPY)
  - al arrancar, muestre ese archivo    (CMD)
Después constrúyela con el nombre bashgames-saludo.'
PISTAS=('Son tres líneas: FROM, COPY origen destino y CMD ["cat", "/saludo.txt"].'
  'docker build -t bashgames-saludo app   (el último argumento es la carpeta)')
SOLUCION="cat > app/Dockerfile << 'FIN'
FROM alpine
COPY saludo.txt /saludo.txt
CMD [\"cat\", \"/saludo.txt\"]
FIN
docker build -t bashgames-saludo app
docker run --rm bashgames-saludo"
LECCION='Cada instrucción crea una capa que se reutiliza. Pon primero lo que cambia poco, y al final tu código: construirás más rápido.'

preparar() {
  limpiar_docker
  mkdir app
  echo "Buenos días, visitante $RANDOM" > app/saludo.txt
}
comprobar() {
  [[ -f app/Dockerfile ]] || { mal 'No encuentro app/Dockerfile.'; return 1; }
  hay image bashgames-saludo || return 1
  [[ $(timeout 20 docker run --rm --name bashgames-prueba bashgames-saludo 2>&1) == "$(< app/saludo.txt)" ]] || { mal 'La imagen no muestra saludo.txt al arrancar.'; return 1; }
}
