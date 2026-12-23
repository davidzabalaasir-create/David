# shellcheck shell=bash disable=SC2016
# Contrarreloj. Cada reto son 2 elementos: enunciado y solución de referencia.
# La salida del jugador se compara con la que produce la solución.

RETOS=(
'Muestra cuántas líneas de app.log contienen ERROR (solo el número).' 'grep -c ERROR app.log'
'Muestra los nombres de usuario (1.er campo) de usuarios.txt, separado por ":".' 'cut -d: -f1 usuarios.txt'
'Suma la 2.ª columna de gastos.txt.' "awk '{s += \$2} END {print s}' gastos.txt"
'Muestra solo las líneas 3 a 5 de app.log.' "sed -n '3,5p' app.log"
'Muestra gastos.txt ordenado por la 2.ª columna, de mayor a menor.' 'sort -k2,2nr gastos.txt'
'Muestra los colores de colores.txt sin repetir, en orden alfabético.' 'sort -u colores.txt'
'Muestra el color que más se repite en colores.txt (solo el nombre).' "sort colores.txt | uniq -c | sort -rn | awk 'NR == 1 {print \$2}'"
'Cuenta los archivos .conf que hay en etc/ y sus subcarpetas (solo el número).' "find etc -type f -name '*.conf' | wc -l"
'Muestra colores.txt en MAYÚSCULAS.' 'tr a-z A-Z < colores.txt'
'Muestra el último campo de cada línea de app.log.' "awk '{print \$NF}' app.log"
'Muestra los usuarios de usuarios.txt cuyo shell es /bin/bash (solo el nombre).' "awk -F: '\$NF == \"/bin/bash\" {print \$1}' usuarios.txt"
'Muestra app.log sin las líneas DEBUG.' 'grep -v DEBUG app.log'
'Cuenta las palabras de notas.txt (solo el número).' 'wc -w < notas.txt'
'Extrae los correos electrónicos de notas.txt, uno por línea.' "grep -oE '[[:alnum:]._-]+@[[:alnum:].-]+' notas.txt"
'Suma las unidades (3.ª columna) vendidas del producto raton en ventas.csv.' "awk -F, '\$1 == \"raton\" {s += \$3} END {print s}' ventas.csv"
'Muestra ventas.csv sin la cabecera (la primera línea).' 'tail -n +2 ventas.csv'
'Muestra app.log al revés: de la última línea a la primera.' 'tac app.log'
'Muestra las líneas ERROR de app.log con su número delante (número:línea).' 'grep -n ERROR app.log'
'Muestra los usuarios de usuarios.txt con UID (3.er campo) mayor que 1001 (solo el nombre).' "awk -F: '\$3 > 1001 {print \$1}' usuarios.txt"
'Muestra app.log cambiando "web" por "srv".' "sed 's/web/srv/g' app.log"
'Muestra los colores de colores.txt en una sola línea, separados por comas.' 'paste -sd, colores.txt'
'Cuenta cuántos colores distintos hay en colores.txt (solo el número).' 'sort -u colores.txt | wc -l'
'Muestra el nombre del gasto más alto de gastos.txt (solo el nombre).' "sort -k2,2nr gastos.txt | awk 'NR == 1 {print \$1}'"
'Muestra solo la última línea ERROR de app.log.' 'grep ERROR app.log | tail -n 1'
'Muestra los nombres de los contenedores activos de contenedores.txt (solo el nombre).' "awk '\$3 == \"activo\" {print \$1}' contenedores.txt"
'Cuenta los contenedores parados de contenedores.txt (solo el número).' 'grep -c parado contenedores.txt'
'Muestra las imágenes (2.ª columna) de contenedores.txt, sin la cabecera, sin repetir y en orden alfabético.' "tail -n +2 contenedores.txt | awk '{print \$2}' | sort -u"
'Muestra el nombre del contenedor que usa el puerto 5432 en contenedores.txt (solo el nombre).' "awk '\$4 == 5432 {print \$1}' contenedores.txt"
'Muestra las líneas de Dockerfile que empiezan por RUN.' "grep '^RUN' Dockerfile"
'Muestra la imagen base de Dockerfile (solo lo que va tras FROM).' "awk '\$1 == \"FROM\" {print \$2}' Dockerfile"
'Muestra las cuentas de passwd con UID 0 (3.er campo, solo el nombre).' "awk -F: '\$3 == 0 {print \$1}' passwd"
'Muestra las cuentas de passwd que no pueden entrar: su línea acaba en nologin (solo el nombre).' "grep 'nologin\$' passwd | cut -d: -f1"
'Muestra tareas.cron sin los comentarios (#) ni las líneas vacías.' "grep -vE '^(#|\$)' tareas.cron"
'Muestra solo los comandos (último campo) de tareas.cron, sin contar los comentarios.' "awk '!/^#/ && NF {print \$NF}' tareas.cron"
'Cuenta los intentos fallidos (Failed) de accesos.log (solo el número).' 'grep -c Failed accesos.log'
'Muestra las direcciones IP con intentos fallidos de accesos.log, sin repetir y en orden.' "grep Failed accesos.log | grep -oE '[0-9]+(\\.[0-9]+){3}' | sort -u"
'Muestra la dirección IP con más intentos fallidos de accesos.log (solo la IP).' "grep Failed accesos.log | grep -oE '[0-9]+(\\.[0-9]+){3}' | sort | uniq -c | sort -rn | awk 'NR == 1 {print \$2}'"
'Muestra el puerto (opción Port) de sshd_config (solo el número).' "awk '\$1 == \"Port\" {print \$2}' sshd_config"
'Muestra los puertos que siguen a --dport en reglas.txt (solo los números).' "grep -oE 'dport [0-9]+' reglas.txt | cut -d' ' -f2"
'Cuenta las reglas de reglas.txt que terminan en DROP (solo el número).' "grep -c 'DROP\$' reglas.txt"
'Muestra el dominio (server_name) de nginx.conf, sin el punto y coma.' "awk '\$1 == \"server_name\" {print \$2}' nginx.conf | tr -d ';'"
'Muestra las rutas de los bloques location de nginx.conf (solo la ruta).' "awk '\$1 == \"location\" {print \$2}' nginx.conf"
'Muestra el valor de OnCalendar de copia.timer (todo lo que va tras el =).' "sed -n 's/^OnCalendar=//p' copia.timer"
'Muestra los nombres de las secciones de copia.timer, sin los corchetes.' "grep '^\[' copia.timer | tr -d '[]'"
'Muestra los programas que mató el núcleo en nucleo.txt (lo que va entre paréntesis en las líneas "Killed process").' "grep 'Killed process' nucleo.txt | sed 's/.*(\(.*\)).*/\1/'"
'Cuenta cuántas veces se quedó sin memoria el equipo ("Out of memory") en nucleo.txt (solo el número).' "grep -c 'Out of memory' nucleo.txt"
'Muestra las imágenes de compose.yaml (lo que va tras image:), sin repetir y en orden alfabético.' "awk '\$1 == \"image:\" {print \$2}' compose.yaml | sort -u"
'Muestra los autores de historia.txt (2.º campo, separado por "|") con el número de commits delante, de más a menos.' "cut -d'|' -f2 historia.txt | sort | uniq -c | sort -rn"
)
RETOS_POR_PARTIDA=8
SEGUNDOS_POR_RETO=45

preparar_contrarreloj() {
  printf '%s\n' '10:01 INFO inicio web1' '10:02 DEBUG carga web2' '10:03 ERROR disco db1' \
    '10:04 INFO login web1' '10:05 ERROR red web2' '10:06 DEBUG cache db1' \
    '10:07 ERROR memoria web3' '10:08 INFO fin web1' > app.log
  printf '%s\n' 'ana:x:1001:/home/ana:/bin/bash' 'luis:x:1002:/home/luis:/bin/zsh' \
    'nginx:x:33:/var/www:/usr/sbin/nologin' 'eva:x:1003:/home/eva:/bin/bash' > usuarios.txt
  printf '%s\n' 'luz 80' 'comida 310' 'agua 25' 'internet 40' 'alquiler 700' > gastos.txt
  printf '%s\n' rojo azul verde rojo negro azul rojo > colores.txt
  printf '%s\n' 'escribe a ana@uno.com para dudas' 'copia a luis.gil@dos.org y eva@tres.net hoy' \
    'no hay arroba aqui' > notas.txt
  printf '%s\n' 'producto,region,unidades' 'raton,norte,12' 'cable,sur,30' 'raton,sur,8' \
    'teclado,norte,5' 'cable,norte,10' > ventas.csv
  printf '%s\n' 'NOMBRE IMAGEN ESTADO PUERTO' 'web nginx activo 80' 'api node parado 3000' \
    'db postgres activo 5432' 'cache redis activo 6379' 'cola redis parado 6380' > contenedores.txt
  printf '%s\n' 'FROM alpine' 'RUN apk add curl' 'COPY . /app' 'RUN adduser -D app' 'USER app' \
    'CMD ["sh", "/app/inicio.sh"]' > Dockerfile
  printf '%s\n' 'root:x:0:0:root:/root:/bin/bash' 'daemon:x:1:1::/usr/sbin:/usr/sbin/nologin' \
    'ana:x:1000:1000:Ana:/home/ana:/bin/bash' 'www:x:33:33::/var/www:/usr/sbin/nologin' \
    'soporte:x:0:0::/home/soporte:/bin/sh' > passwd
  printf '%s\n' '# Copias' '30 2 * * * /opt/copia.sh' '' '# Cada 15 minutos' \
    '*/15 * * * * /opt/revisa.sh' '0 8 1 * * /opt/informe.sh' > tareas.cron
  printf '%s\n' 'Failed password for root from 10.0.0.9 port 4001' 'Accepted publickey for ana from 10.0.0.5 port 4002' \
    'Failed password for root from 10.0.0.7 port 4003' 'Failed password for luis from 10.0.0.9 port 4004' \
    'Failed password for root from 10.0.0.9 port 4005' 'Failed password for eva from 10.0.0.7 port 4006' > accesos.log
  printf '%s\n' '#Port 22' 'Port 2222' 'PermitRootLogin no' 'PasswordAuthentication no' > sshd_config
  printf '%s\n' '-A INPUT -i lo -j ACCEPT' '-A INPUT -s 10.0.0.9 -j DROP' '-A INPUT -p tcp --dport 22 -j ACCEPT' \
    '-A INPUT -p tcp --dport 80 -j ACCEPT' '-A INPUT -p tcp --dport 443 -j ACCEPT' '-A INPUT -j DROP' > reglas.txt
  printf '%s\n' 'server {' '  listen 80;' '  server_name tienda.example;' '  location / {' '    proxy_pass http://127.0.0.1:3000;' \
    '  }' '  location /img/ {' '    root /srv/tienda;' '  }' '}' > nginx.conf
  printf '%s\n' '[Unit]' 'Description=Copia diaria' '' '[Timer]' 'OnCalendar=*-*-* 03:30:00' 'Persistent=true' '' \
    '[Install]' 'WantedBy=timers.target' > copia.timer
  printf '%s\n' '[100.1] eth0: link up' '[140.2] web invoked oom-killer: order=0' '[140.3] Out of memory: Killed process 812 (informes) anon-rss:700kB' \
    '[155.0] usb 1-1: new device' '[190.7] Out of memory: Killed process 955 (buscador) anon-rss:640kB' > nucleo.txt
  printf '%s\n' 'services:' '  web:' '    image: nginx' '    ports:' '      - "80:80"' '  api:' '    image: node' '  tareas:' \
    '    image: node' '  db:' '    image: postgres' > compose.yaml
  printf '%s\n' 'a1f3|eva|Corrige el pago' 'b2c4|ana|Añade el buscador' 'c9d1|eva|Mejora el inicio' 'd7e2|luis|Traduce la ayuda' \
    'e5a8|eva|Actualiza el logo' 'f0b6|ana|Quita un aviso' > historia.txt
  mkdir -p etc/nginx/sitios etc/ssh
  touch etc/red.conf etc/nginx/nginx.conf etc/nginx/sitios/web.conf etc/ssh/clave.pub etc/hosts
}

# ejecutar_reto COMANDO SEGUNDOS: lo corre sobre una copia nueva de los datos.
# La salida va a un archivo con tamaño limitado, por si el comando no para.
ejecutar_reto() {
  local copia=$GB_TMP/copia
  chmod -R u+rwx "$copia" 2> /dev/null
  rm -rf "$copia"
  cp -R "$GB_DIR" "$copia"
  {
    (
      cd "$copia" || exit 1
      ulimit -f 1024
      HOME=$copia exec timeout -k 1 "$2" bash -c "$1"
    ) > "$GB_ESTADO/salida" 2> "$GB_ESTADO/error" < /dev/null
  } 2> /dev/null # oculta el aviso de Bash si se supera el límite
}

salida_normal() { awk '{$1 = $1; print}' "$GB_ESTADO/salida" | tr -d '\0'; }

# jugar_reto ÍNDICE: deja en GANADO los puntos (0 si no lo resuelve).
# Devuelve 1 si el jugador abandona.
jugar_reto() {
  local cmd esperado limite resta
  GANADO=0
  ejecutar_reto "${RETOS[$1 * 2 + 1]}" 5
  esperado=$(salida_normal)
  printf '\n%s%s%s\n' "$NEGRITA" "${RETOS[$1 * 2]}" "$FIN"
  limite=$((SECONDS + SEGUNDOS_POR_RETO))
  while resta=$((limite - SECONDS)); ((resta > 0)); do
    cmd=''
    if ! read -e -r -t "$resta" -p "[${resta}s] \$ " cmd; then
      echo
      # Sin tiempo agotado, es fin de entrada (Ctrl+D): salir.
      if ((SECONDS < limite)); then return 1; fi
      break
    fi
    if [[ $cmd == q ]]; then return 1; fi
    if [[ -z ${cmd//[[:space:]]/} ]]; then continue; fi
    resta=$((limite - SECONDS))
    if ((resta <= 0)); then break; fi
    ejecutar_reto "$cmd" $((resta < 5 ? resta : 5))
    if [[ $(salida_normal) == "$esperado" ]]; then
      resta=$((limite - SECONDS))
      GANADO=$((50 + 50 * (resta > 0 ? resta : 0) / SEGUNDOS_POR_RETO))
      bien "¡Correcto! +$GANADO"
      anotar_fallo "r.$1" 1
      return 0
    fi
    head -n 10 "$GB_ESTADO/salida"
    head -n 3 "$GB_ESTADO/error"
    mal "Esa no es la salida pedida."
  done
  mal "Tiempo agotado."
  anotar_fallo "r.$1" 0
}

# comandos_de_retos ÍNDICE...: explica los comandos que van a hacer falta, ordenados
# alfabéticamente para no dar pistas de cuál toca en cada reto.
comandos_de_retos() {
  local i lista=()
  for i in "$@"; do
    extraer_comandos "${RETOS[i * 2 + 1]}"
    lista+=("${COMANDOS_VISTOS[@]}")
  done
  explicar_comandos "$(printf '%s\n' "${lista[@]}" | grep '^[a-z]' | LC_ALL=C sort -u)"
}

jugar_contrarreloj() {
  local total=$((${#RETOS[@]} / 2)) indices=() i n=0 puntos=0 historial=''
  RETOS_FALLADOS=()
  for ((i = 0; i < total; i++)); do indices+=("$i"); done
  barajar "${indices[@]}"
  indices=("${BARAJADO[@]:0:RETOS_POR_PARTIDA}")
  crear_partida
  (cd "$GB_DIR" && preparar_contrarreloj)

  titulo "Contrarreloj"
  echo "$RETOS_POR_PARTIDA retos de $SEGUNDOS_POR_RETO segundos. Puedes reintentar hasta que acabe el tiempo."
  echo "Todo lo que escribas se ejecuta: también puedes mirar los archivos con head o cat."
  echo "Escribe q para salir."
  echo
  comandos_de_retos "${indices[@]}"
  read -r -p 'Pulsa Enter para empezar... ' || { echo; terminar_partida; return 1; }

  for i in "${indices[@]}"; do
    n=$((n + 1))
    marcador "Reto $n/$RETOS_POR_PARTIDA" "$puntos" "$historial" "$RETOS_POR_PARTIDA"
    jugar_reto "$i" || { aviso "Contrarreloj abandonado."; terminar_partida; return 1; }
    puntos=$((puntos + GANADO))
    historial+=$((GANADO > 0))
    if ((GANADO == 0)); then RETOS_FALLADOS+=("$i"); fi
    printf '  Una solución: %s\n' "${RETOS[i * 2 + 1]}"
  done
  terminar_partida
  if [[ -z ${SIN_RECORD:-} ]]; then
    pantalla_final Resultado "$puntos" $((RETOS_POR_PARTIDA * 100)) "$(leer_punto contrarreloj)"
    guardar_max contrarreloj "$puntos"
  else
    pantalla_final Resultado "$puntos" $((RETOS_POR_PARTIDA * 100))
  fi
  if (( puntos > 0 )); then anotar_racha; fi
  cerrar_partida
}
