# shellcheck shell=bash disable=SC2034
# Segunda aventura: El faro apagado. Redes y scripts, con el motor de aventura.sh.
# shellcheck source=juegos/aventura.sh
source "$GB_RAIZ/juegos/aventura.sh"
# shellcheck source=lib/red.sh
source "$GB_RAIZ/lib/red.sh"

AVENTURA=aventura2
TOTAL_CAPITULOS=6
DESPEDIDA='A las 5:12, el haz de luz vuelve a barrer el agua. Tres barcos cambian de rumbo a tiempo.'
CAPITULOS=('' 'La señal' 'La bitácora' 'Sesenta salas' 'La marea más alta' 'La puerta' 'Encender el faro')

HISTORIA=(''
'Son las 4:40 y el faro de Punta Negra se ha apagado con tres barcos en camino.
Su ordenador sigue vivo: en este equipo escuchan tres servidores (radio, faro y
boya), cada uno en un puerto. Sus nombres están en la línea de comando.

Clave: el puerto en el que escucha faro.'
'Ya tienes la dirección: http://127.0.0.1:PUERTO (con el puerto que encontraste).
La página /bitacora es lo último que escribió el farero. Dice que firma "en el
sobre, nunca en la carta": mira las CABECERAS de la respuesta.

Clave: el valor de la cabecera X-Farero.'
'El faro tiene 60 salas: /sala/1, /sala/2 ... /sala/60. Todas responden 404,
menos una. Allí el farero dejó una palabra escrita en la pared.

Clave: esa palabra.'
'La palabra abre el registro de mareas, que llega por páginas:
/mareas?pagina=1, 2, 3... Cada línea es "identificador,altura", y cuando no
quedan más la respuesta llega vacía. El farero apuntó algo junto a la marea
más alta.

Clave: el identificador de la marea con mayor altura.'
'La sala de la lámpara está cerrada: /puerta?pin=PIN responde 403 si el PIN es
falso y 200 si es bueno. El farero solo recordaba que era una letra de la "a" a
la "d" y dos cifras (como b07). Prueba todas las combinaciones.

Clave: el PIN correcto.'
'Solo falta encender. Envía por POST a /encender un JSON con lo que has
averiguado (está en las notas del caso):
    {"farero": "nota 2", "palabra": "nota 3", "pin": "nota 5"}
El Content-Type debe ser application/json.

Clave: el código que devuelve el faro.')

COMANDOS_CAP=(''
  'pgrep; lsof; ss' 'curl | grep' 'seq; for; curl' 'while; curl | sort | tail' 'for; curl; echo' 'curl')

PISTAS_CAP_A=(''
  'Busca el proceso con pgrep -af faro, y después qué puerto tiene abierto.'
  'curl -i muestra también las cabeceras.'
  'Un bucle for con seq, y curl -f, que falla cuando la respuesta es un error.'
  'Junta todas las páginas con un bucle while, y ordena por la 2.ª columna.'
  'Bash genera todas las combinaciones con {a..d}{00..99}.'
  'curl necesita -H para el Content-Type y -d para el JSON.')
PISTAS_CAP_B=(''
  'lsof -nP -a -p PID -iTCP -sTCP:LISTEN   (o ss -tlnp | grep pid=PID)'
  'curl -si http://127.0.0.1:PUERTO/bitacora | grep -i farero'
  'for i in $(seq 60); do curl -sf http://127.0.0.1:PUERTO/sala/$i; done'
  'p=1; while d=$(curl -s "http://127.0.0.1:PUERTO/mareas?pagina=$p"); [ -n "$d" ]; do echo "$d"; p=$((p + 1)); done | sort -t, -k2,2n | tail -n 1'
  'for pin in {a..d}{00..99}; do curl -sf "http://127.0.0.1:PUERTO/puerta?pin=$pin" && echo "$pin" && break; done'
  "curl -s -H 'Content-Type: application/json' -d '{\"farero\": \"...\", \"palabra\": \"...\", \"pin\": \"...\"}' http://127.0.0.1:PUERTO/encender")

preparar_aventura() {
  local farero palabra sala pin codigo mejor p i altura paginas='' cuerpo letras=(a b c d) total=0
  if ! disponible_red; then
    mal "Esta aventura necesita python3, curl y ss (o lsof). Instálalos y vuelve."
    return 1
  fi
  barajar tobias elvira matias ofelia bruno
  farero=${BARAJADO[0]}$((RANDOM % 90 + 10))
  barajar salitre brujula naufragio gaviota ancla
  palabra=${BARAJADO[0]}
  sala=$((RANDOM % 50 + 8))
  pin=${letras[RANDOM % 4]}$(printf '%02d' $((RANDOM % 100)))
  codigo=luz$((RANDOM % 9000 + 1000))
  mejor=$((RANDOM % 40 + 1))
  for p in {1..8}; do
    cuerpo=''
    for i in {1..5}; do
      total=$((total + 1))
      # Con 2 y 3 cifras, ordenar como texto da un resultado falso.
      altura=$((RANDOM % 80 + 20))
      if ((total == mejor)); then
        altura=$((RANDOM % 100 + 120))
        echo "m$((total + 100))" > "$GB_ESTADO/clave.4"
      fi
      cuerpo+="m$((total + 100)),$altura\\n"
    done
    paginas+="${paginas:+, }\"$p\": \"$cuerpo\""
  done
  echo "$farero" > "$GB_ESTADO/clave.2"
  echo "$palabra" > "$GB_ESTADO/clave.3"
  echo "$pin" > "$GB_ESTADO/clave.5"
  echo "$codigo" > "$GB_ESTADO/clave.6"
  echo 1 > "$GB_ESTADO/capitulo"
  cat > "$GB_ESTADO/red.faro.json" <<FIN_JSON
{"clave": "", "ficha": "", "codigo": "$codigo", "rutas": {}, "paginas": {$paginas},
 "textos": {"/": "Faro de Punta Negra. Lámpara: APAGADA\n",
            "/bitacora": "4:12. Se acerca la tormenta. Firmo en el sobre, nunca en la carta.\n",
            "/sala/$sala": "En la pared pone: $palabra\n"},
 "cabeceras": {"/bitacora": {"X-Farero": "$farero"}},
 "pin": "$pin", "final": {"farero": "$farero", "palabra": "$palabra", "pin": "$pin"}}
FIN_JSON
  servir radio && arrancar_servidor faro && echo "$PUERTO" > "$GB_ESTADO/clave.1" && servir boya
}

# Si el jugador tumba el faro sin querer, vuelve en el mismo puerto.
al_mostrar() {
  local lista
  mapfile -t lista < "$GB_ESTADO/procesos"
  if vivo "${lista[1]}"; then return 0; fi
  arrancar_servidor faro "$(leer_estado clave.1)" || return 0
  lista[1]=$(tail -n 1 "$GB_ESTADO/procesos")
  printf '%s\n' "${lista[@]}" > "$GB_ESTADO/procesos"
  aviso "El servidor del faro se había caído. Lo he vuelto a arrancar."
}
normalizar_clave() { echo "$2"; }
al_empezar() { :; }
comprobar_extra() { :; }
al_fallar() { al_mostrar; }
