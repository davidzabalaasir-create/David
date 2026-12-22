# shellcheck shell=bash
# Aventura: El servidor fantasma. Cinco capítulos en una misma partida.
# Las claves cambian en cada partida y se guardan en $GB_ESTADO/clave.N

TOTAL_CAPITULOS=5
CAPITULOS=(''
  'La intrusión' 'El rastro oculto' 'El mensaje cifrado' 'La puerta trasera' 'El fantasma')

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

Clave: el canal (con el proceso ya terminado).')

PISTAS_CAP_A=(''
  'Compara las IP de las líneas "Failed" con las de las líneas "Accepted".'
  'Los archivos ocultos empiezan por punto. grep -r también los lee.'
  'base64 -d decodifica, y se puede encadenar con tuberías.'
  'find -perm -u=x exige ese bit; puedes combinar varios -perm.'
  'ps muestra los argumentos completos de cada proceso.')
PISTAS_CAP_B=(''
  "grep Failed logs/auth.log | grep -oE '[0-9]+(\\.[0-9]+){3}' | sort | uniq -c   (y luego lo mismo con Accepted)"
  'grep -rF "LA_IP" sistema/'
  'base64 -d sistema/var/mensaje.b64 | base64 -d'
  'find sistema/opt -type f -perm -u=x -perm -o=w'
  'ps aux | grep fantasma   (el canal va tras --canal=) y después: pkill -f fantasma.sh')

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
}

despertar_fantasma() {
  mkdir -p "$GB_TMP/bin"
  echo 'while :; do sleep 1; done' > "$GB_TMP/bin/fantasma.sh"
  rm -f "$GB_ESTADO/procesos"
  lanzar "$GB_TMP/bin/fantasma.sh" "--canal=$(leer_estado clave.5)"
}

accion_mision() {
  local c
  c=$(leer_estado capitulo)
  titulo "Capítulo $c: ${CAPITULOS[c]}"
  printf '%s\n\n' "${HISTORIA[c]}"
  aviso "Órdenes: mision · pista · resolver <clave> · abandonar"
}

accion_pista() {
  local c
  c=$(leer_estado capitulo)
  dar_pista "${PISTAS_CAP_A[c]}" "${PISTAS_CAP_B[c]}"
}

accion_resolver() {
  local c clave pid p
  c=$(leer_estado capitulo)
  clave=${1:-}
  if [[ -z $clave ]]; then aviso "Uso: resolver <clave>"; return 1; fi
  if (( c == 4 )); then clave=${clave##*/}; fi
  if (( c == 5 )); then pid=$(< "$GB_ESTADO/procesos"); fi

  if [[ ${clave,,} != "$(leer_estado "clave.$c")" ]]; then
    mal "Esa no es la clave."
    # Si lo mató sin anotar el canal, se podría quedar atascado.
    if (( c == 5 )) && ! vivo "$pid"; then
      despertar_fantasma
      aviso "El fantasma ha resucitado. Anota su canal antes de terminarlo."
    fi
    return 1
  fi
  if (( c == 5 )) && vivo "$pid"; then
    mal "El canal es correcto, pero el fantasma sigue vivo."
    return 1
  fi

  p=$(puntos_con_pistas)
  echo $(($(leer_estado puntos) + p)) > "$GB_ESTADO/puntos"
  echo 0 > "$GB_ESTADO/pistas"
  bien "¡Capítulo $c resuelto! +$p puntos"
  if (( c == TOTAL_CAPITULOS )); then
    leer_estado puntos > "$GB_ESTADO/resultado"
    return 10
  fi
  echo $((c + 1)) > "$GB_ESTADO/capitulo"
  if (( c + 1 == 5 )); then despertar_fantasma; fi
  accion_mision
}

jugar_aventura() {
  local p
  crear_partida
  (cd "$GB_DIR" && preparar_aventura) || return 1
  abrir_shell aventura
  p=$(leer_estado resultado)
  terminar_partida
  (( p > 0 )) || { aviso "La investigación queda abierta..."; return 1; }
  titulo "Caso cerrado: $p/500"
  echo "El canal enmudece. El servidor vuelve a ser solo un servidor. Por ahora."
  if (( p > $(leer_punto aventura) )); then bien "¡Nuevo récord!"; fi
  guardar_max aventura "$p"
  anotar_racha
}
