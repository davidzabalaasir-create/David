# shellcheck shell=bash
# Motor de las aventuras y la primera: El servidor fantasma. El avance se guarda.
# Las claves cambian en cada partida y se guardan en $GB_ESTADO/clave.N

AVENTURA=aventura # nombre con el que se guarda el avance
TOTAL_CAPITULOS=10
DESPEDIDA='El canal enmudece. El servidor vuelve a ser solo un servidor. Por ahora.'
CAPITULOS=(''
  'La intrusión' 'El rastro oculto' 'El mensaje cifrado' 'La puerta trasera' 'El fantasma'
  'La cuenta de más' 'La hora del regreso' 'El cambio invisible' 'La foto que no era' 'La última transmisión')

HISTORIA=(''
'Son las 3:07. El servidor de la empresa responde solo, y nadie está conectado.
En logs/auth.log está la verdad: alguien falló muchas veces la contraseña...
y al final ENTRÓ. Otros solo fallaron, o entraron con normalidad.

Clave: la IP del intruso.'
'La IP dejó huella. En algún archivo OCULTO de sistema/ el intruso anotó su
propia IP junto a su alias.

Clave: el alias del intruso.'
'El alias firma un mensaje: sistema/var/mensaje.b64. No es un cifrado de
verdad, solo una codificación... aplicada más de una vez.

Clave: la palabra secreta que contiene.'
'El mensaje hablaba de una puerta trasera en sistema/opt/. Entre decenas de
módulos, solo uno es A LA VEZ ejecutable por su dueño y escribible por
cualquiera (otros).

Clave: el nombre de ese archivo.'
'La puerta trasera ha despertado algo: un proceso llamado fantasma.sh emite por
un canal secreto. Averigua el canal en su línea de comando y termina el proceso.

Clave: el canal (con el proceso ya terminado).'
'Silencio. Pero el fantasma no trabajaba solo: dejó creada una cuenta en
sistema/etc/passwd con los mismos poderes que root, es decir, con UID 0
(el UID es el tercer campo).

Clave: el nombre de esa cuenta.'
'La cuenta tenía una cita. En sistema/etc/cron.d/ hay muchas tareas
programadas, pero solo una se ejecuta TODOS los días a las 3:07.

Clave: el nombre del script que lanza esa tarea.'
'El script cambió un solo valor de la configuración. En sistema/etc/ están
original.conf y actual.conf, con las mismas opciones... pero desordenadas.

Clave: el valor NUEVO de la opción cambiada (solo el número).'
'La opción apuntaba a sistema/var/fotos/. Todas parecen imágenes .jpg, pero una
es en realidad un archivo comprimido (tar.gz) con una nota dentro.

Clave: la palabra que contiene la nota.'
'La nota decía: "Júntame en orden y gira 13 letras". En sistema/var/partes/ hay
trozos numerados de un mensaje. Únelos en orden NUMÉRICO (parte_2 va antes que
parte_10) y descifra el resultado, que está en ROT13 (la a es n, la b es o...).

Clave: la última palabra del mensaje.')

# Los comandos que se explican en cada capítulo, en el orden en que se usan.
COMANDOS_CAP=(''
  'grep | sort | uniq' 'ls; grep' 'cat | base64' 'ls; find' 'ps | grep; pkill'
  'cat; awk' 'cat; grep' 'sort; diff' 'file; gzip; tar' 'ls | sort | xargs cat | tr')

PISTAS_CAP_A=(''
  'Compara las IP de las líneas "Failed" con las de las líneas "Accepted".'
  'Los archivos ocultos empiezan por punto. grep -r también los lee.'
  'base64 -d decodifica, y se puede encadenar con tuberías.'
  'find -perm -u=x exige ese bit; puedes combinar varios -perm.'
  'ps muestra los argumentos completos de cada proceso.'
  'awk -F: separa por dos puntos y puede comparar un campo con un número.'
  'En cron, el primer campo son los MINUTOS y el segundo la hora. "Todos los días" son tres asteriscos.'
  'Si ordenas los dos archivos, diff solo mostrará lo que cambia.'
  'La extensión no dice nada: mira el contenido. gzip -t comprueba si algo es gzip de verdad.'
  'sort -V ordena números dentro de nombres, y tr puede sustituir un alfabeto por otro.')
PISTAS_CAP_B=(''
  "grep Failed logs/auth.log | grep -oE '[0-9]+(\\.[0-9]+){3}' | sort | uniq -c   (y luego lo mismo con Accepted)"
  'grep -rF "LA_IP" sistema/'
  'base64 -d sistema/var/mensaje.b64 | base64 -d'
  'find sistema/opt -type f -perm -u=x -perm -o=w'
  'ps aux | grep fantasma   (el canal va tras --canal=) y después: pkill -f fantasma.sh'
  "awk -F: '\$3 == 0' sistema/etc/passwd"
  "grep -rE '^7 3 \* \* \* ' sistema/etc/cron.d"
  'diff <(sort sistema/etc/original.conf) <(sort sistema/etc/actual.conf)'
  'for f in sistema/var/fotos/*; do gzip -t "$f" 2>/dev/null && echo "$f"; done   (y luego tar -xzOf ARCHIVO)'
  "ls sistema/var/partes/* | sort -V | xargs cat | tr 'a-z' 'n-za-m'")

preparar_aventura() {
  local i j lineas=() intruso ruidoso legitimo alias palabra modulo f
  intruso=203.0.113.$((RANDOM % 80 + 10))
  ruidoso=198.51.100.$((RANDOM % 80 + 10))
  legitimo=192.0.2.$((RANDOM % 80 + 10))
  barajar espectro niebla cuervo umbra polilla
  alias=${BARAJADO[0]}$((RANDOM % 90 + 10))
  barajar obsidiana eclipse laberinto marea ceniza
  palabra=${BARAJADO[0]}
  modulo=modulo_$((RANDOM % 50 + 10))
  echo "$intruso" > "$GB_ESTADO/clave.1"
  echo "$alias" > "$GB_ESTADO/clave.2"
  echo "$palabra" > "$GB_ESTADO/clave.3"
  echo "$modulo" > "$GB_ESTADO/clave.4"
  echo "$((RANDOM % 9000 + 1000))" > "$GB_ESTADO/clave.5"
  echo 1 > "$GB_ESTADO/capitulo"

  # 1. Log: el ruidoso falla más que nadie, pero nunca entra.
  for i in {1..60}; do lineas+=("Failed password for root from $ruidoso"); done
  for i in {1..35}; do lineas+=("Failed password for admin from $intruso"); done
  for i in {1..25}; do lineas+=("Accepted publickey for ana from $legitimo"); done
  barajar "${lineas[@]}"
  lineas=("${BARAJADO[@]}" "Accepted password for admin from $intruso" "Accepted publickey for ana from $legitimo")
  mkdir logs
  for i in "${!lineas[@]}"; do
    printf 'Dec 22 03:%02d:%02d srv sshd[%d]: %s port %d ssh2\n' \
      $((i / 60)) $((i % 60)) $((2000 + i)) "${lineas[i]}" $((RANDOM % 20000 + 40000))
  done > logs/auth.log

  # 2. Archivos ocultos.
  for i in ana luis web copias; do
    for j in .cache .config docs; do
      mkdir -p "sistema/home/$i/$j"
      echo "origen=$legitimo alias=$i" > "sistema/home/$i/$j/.sesion"
      echo "Notas de $i" > "sistema/home/$i/$j/notas.txt"
    done
  done
  echo "origen=$intruso alias=$alias" > sistema/home/copias/.cache/.sesion

  # 3. Mensaje codificado dos veces.
  mkdir -p sistema/var
  printf 'He dejado una puerta trasera en opt.\nLa palabra secreta es: %s\n-- %s\n' "$palabra" "$alias" |
    base64 | base64 > sistema/var/mensaje.b64

  # 4. Módulos: señuelos con solo uno de los dos permisos.
  mkdir -p sistema/opt/a sistema/opt/b
  for i in {10..59}; do
    f=sistema/opt/$( ((i % 2)) && echo a || echo b)/modulo_$i
    echo "# modulo $i" > "$f"
    case $((i % 3)) in 0) chmod 755 "$f" ;; 1) chmod 646 "$f" ;; 2) chmod 644 "$f" ;; esac
    if [[ ${f##*/} == "$modulo" ]]; then chmod 757 "$f"; fi
  done

  preparar_regreso
}

# Capítulos 6 a 10.
preparar_regreso() {
  local i cuenta guion opcion valor foto palabra final mensaje lineas=() tmp=$GB_ESTADO/nota
  cuenta=svc$((RANDOM % 900 + 100))
  guion=tarea_$((RANDOM % 900 + 100)).sh
  opcion=$((RANDOM % 200 + 1))
  valor=$((RANDOM % 9000 + 1000))
  foto=$((RANDOM % 40 + 10))
  barajar brujula glaciar tormenta amatista horizonte
  palabra=${BARAJADO[0]}
  barajar amanecer silencio libertad memoria infinito
  final=${BARAJADO[0]}
  echo "$cuenta" > "$GB_ESTADO/clave.6"
  echo "$guion" > "$GB_ESTADO/clave.7"
  echo "$valor" > "$GB_ESTADO/clave.8"
  echo "$palabra" > "$GB_ESTADO/clave.9"
  echo "$final" > "$GB_ESTADO/clave.10"

  # 6. Cuentas: señuelos con el 0 en otro campo o dentro del número.
  mkdir -p sistema/etc/cron.d
  for i in {1..30}; do lineas+=("svc$((i + 1000)):x:$((i * 100)):$((i % 3 ? i : 0)):servicio:/srv/$i:/usr/sbin/nologin"); done
  lineas+=("$cuenta:x:0:1000:servicio:/srv/x:/bin/bash" 'ana:x:1001:1001:Ana:/home/ana:/bin/bash')
  barajar "${lineas[@]}"
  printf '%s\n' 'root:x:0:0:root:/root:/bin/bash' "${BARAJADO[@]}" > sistema/etc/passwd

  # 7. Tareas: señuelos con la hora invertida o que no son diarias.
  lineas=("7 3 * * * root /opt/$guion")
  for i in '3 7 * * *' '7 3 * * 1' '7 3 1 * *' '37 3 * * *' '7 13 * * *' '*/7 3 * * *' '0 3 * * *' '7 * * * *' '30 4 * * *'; do
    lineas+=("$i root /opt/tarea_$((${#lineas[@]} + 10)).sh")
  done
  barajar "${lineas[@]}"
  for i in "${!BARAJADO[@]}"; do
    printf '# grupo %d\n%s\n' "$i" "${BARAJADO[i]}" > "sistema/etc/cron.d/grupo_$i"
  done

  # 8. Configuración: el valor original tiene 3 cifras; el nuevo, 4.
  lineas=()
  for i in {1..200}; do lineas+=("opcion_$i = $((RANDOM % 900 + 100))"); done
  barajar "${lineas[@]}"
  printf '%s\n' "${BARAJADO[@]}" > sistema/etc/original.conf
  lineas[opcion - 1]="opcion_$opcion = $valor"
  barajar "${lineas[@]}"
  printf '%s\n' "${BARAJADO[@]}" > sistema/etc/actual.conf

  # 9. Fotos falsas, y una que es un tar.gz.
  mkdir -p sistema/var/fotos sistema/var/partes "$tmp"
  for i in {10..49}; do printf '\xff\xd8\xff\xe0JFIF %d' "$RANDOM" > "sistema/var/fotos/foto_$i.jpg"; done
  printf 'Júntame en orden y gira 13 letras.\nPalabra: %s\n' "$palabra" > "$tmp/nota.txt"
  tar -czf "sistema/var/fotos/foto_$foto.jpg" -C "$tmp" nota.txt

  # 10. Mensaje en ROT13, partido en trozos de 3 letras.
  mensaje=$(tr 'a-z' 'n-za-m' <<< "me has encontrado y ya no quedan sombras mi ultima palabra es $final")
  for ((i = 0; i * 3 < ${#mensaje}; i++)); do
    printf '%s' "${mensaje:i * 3:3}" > "sistema/var/partes/parte_$((i + 1))"
  done
}

despertar_fantasma() {
  mkdir -p "$GB_TMP/bin"
  echo 'while :; do sleep 1; done' > "$GB_TMP/bin/fantasma.sh"
  rm -f "$GB_ESTADO/procesos"
  lanzar "$GB_TMP/bin/fantasma.sh" "--canal=$(leer_estado clave.5)"
}

# Lo propio de cada aventura (aventura2.sh lo redefine). $1 es el capítulo.
normalizar_clave() { case $1 in 4 | 7) echo "${2##*/}" ;; *) echo "$2" ;; esac; }
al_empezar() { if (($1 == 5)); then despertar_fantasma; fi; }
al_mostrar() { :; }
comprobar_extra() {
  if (($1 == 5)) && vivo "$(leer_estado procesos)"; then
    mal "El canal es correcto, pero el fantasma sigue vivo."
    return 1
  fi
}
al_fallar() {
  # Si lo mató sin anotar el canal, se podría quedar atascado.
  if (($1 == 5)) && ! vivo "$(leer_estado procesos)"; then
    despertar_fantasma
    aviso "El fantasma ha resucitado. Anota su canal antes de terminarlo."
  fi
}

accion_mision() {
  local c i notas
  c=$(leer_estado capitulo)
  al_mostrar
  titulo "Capítulo $c de $TOTAL_CAPITULOS · ${CAPITULOS[c]}" "$(printf '%04d' "$(leer_estado puntos)")"
  printf '%s\n\n' "${HISTORIA[c]}"
  if (( c > 1 )); then
    notas='Notas del caso:'
    for ((i = 1; i < c; i++)); do notas+=" [$i] $(leer_estado "clave.$i")"; done
    parrafo 0 "$notas"
    echo
  fi
  accion_comandos
  ordenes 'resolver <clave>' 'pista -20' comandos mision abandonar
}

accion_comandos() { explicar_comandos "${COMANDOS_CAP[$(leer_estado capitulo)]}"; }

accion_pista() {
  local c
  c=$(leer_estado capitulo)
  dar_pista "${PISTAS_CAP_A[c]}" "${PISTAS_CAP_B[c]}"
  guardar_avance
}

guardar_avance() {
  guardar "$AVENTURA.capitulo" "$(leer_estado capitulo)"
  guardar "$AVENTURA.puntos" "$(leer_estado puntos)"
  guardar "$AVENTURA.pistas" "$(leer_estado pistas)"
}

accion_resolver() {
  local c clave p
  c=$(leer_estado capitulo)
  clave=${1:-}
  if [[ -z $clave ]]; then aviso "Uso: resolver <clave>"; return 1; fi
  clave=$(normalizar_clave "$c" "$clave")
  if [[ ${clave,,} != "$(leer_estado "clave.$c")" ]]; then
    mal "Esa no es la clave."
    al_fallar "$c"
    return 1
  fi
  comprobar_extra "$c" || return 1

  p=$(puntos_con_pistas)
  echo $(($(leer_estado puntos) + p)) > "$GB_ESTADO/puntos"
  echo 0 > "$GB_ESTADO/pistas"
  bien "¡Capítulo $c resuelto! +$p puntos"
  if (( c == TOTAL_CAPITULOS )); then
    leer_estado puntos > "$GB_ESTADO/resultado"
    return 10
  fi
  echo $((c + 1)) > "$GB_ESTADO/capitulo"
  guardar_avance
  al_empezar $((c + 1))
  accion_mision
}

jugar_aventura() {
  local p c op
  c=$(leer_punto "$AVENTURA.capitulo")
  if (( c > 1 && c <= TOTAL_CAPITULOS )); then
    read -r -p "¿Continuar en el capítulo $c? [S/n]: " op || { echo; return 0; }
    if [[ ${op,,} == n* ]]; then c=0; fi
  else
    c=0
  fi
  crear_partida
  (cd "$GB_DIR" && preparar_aventura) || { terminar_partida; return 1; }
  if (( c > 1 )); then
    # El escenario es nuevo; las claves anteriores salen en "Notas del caso".
    echo "$c" > "$GB_ESTADO/capitulo"
    leer_punto "$AVENTURA.puntos" > "$GB_ESTADO/puntos"
    leer_punto "$AVENTURA.pistas" > "$GB_ESTADO/pistas"
    al_empezar "$c"
  fi
  abrir_shell "$AVENTURA"
  p=$(leer_estado resultado)
  terminar_partida
  (( p > 0 )) || { aviso "La investigación queda abierta. Tu avance se guarda al resolver cada capítulo."; return 1; }
  guardar "$AVENTURA.capitulo" 0
  pantalla_final "Caso cerrado" "$p" $((TOTAL_CAPITULOS * 100)) "$(leer_punto "$AVENTURA")"
  echo
  parrafo 0 "$DESPEDIDA"
  guardar_max "$AVENTURA" "$p"
  anotar_racha
  cerrar_partida
}
