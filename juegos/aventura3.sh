# shellcheck shell=bash disable=SC2034
# Tercera aventura: La puerta trasera. Investiga un ataque por SSH y ciérralo.
# shellcheck source=juegos/aventura.sh
source "$GB_RAIZ/juegos/aventura.sh"
# El simulador de cortafuegos y limpio(). Nada de esto toca el equipo.
# shellcheck source=paquetes/seguridad/_comun.sh
source "$GB_RAIZ/paquetes/seguridad/_comun.sh"

AVENTURA=aventura3
TOTAL_CAPITULOS=8
DESPEDIDA='Esa noche, alguien prueba la puerta de siempre. Nadie abre. En el registro queda una sola línea.'
CAPITULOS=('' 'Miles de golpes' 'La primera visita' 'La llave de más' 'El programa dormido' 'El botín' 'Cambiar la cerradura' 'Retirar las llaves' 'El muro')

HISTORIA=(''
'Lunes, 8:00. El servidor de la biblioteca va lento y nadie sabe por qué. En
registros/auth.log están los intentos de entrar por SSH. Muchas direcciones
fallan, pero solo una falló más de 20 veces y DESPUÉS consiguió entrar.

Clave: la dirección IP del intruso.'
'No era su primera visita. Los registros antiguos están en registros/, y casi
todos comprimidos: auth.log.1, auth.log.2.gz... hasta auth.log.6.gz.
Cada línea empieza por la fecha.

Clave: el día en que apareció por primera vez esa IP (como 2026-02-14).'
'Quien entra una vez deja una copia de la llave. Cada persona tiene la suya en
sistema/home/NOMBRE/.ssh/authorized_keys, y las llaves autorizadas están en
sistema/llaves_aprobadas.txt. Hay una que no debería existir.

Clave: el comentario (la última palabra) de la llave que no está aprobada.'
'También dejó un programa con el bit SUID: quien lo ejecute tendrá los permisos
de su dueño. Hay más programas SUID en sistema/usr, pero son antiguos. El suyo
es el único posterior a la última copia (la fecha de sistema/ultima_copia).

Clave: el nombre de ese programa.'
'¿Qué se llevó? registros/conexiones.csv apunta cada envío:
    hora,origen,destino,puerto,bytes
Los destinos que empiezan por 10.0.0. son de casa. Suma los bytes de cada
destino de FUERA: el que más ha recibido es su almacén. No te fíes del envío
más grande ni del destino que más se repite.

Clave: la dirección IP de ese destino.'
'Ya lo sabes todo. Ahora, cierra. Edita sistema/etc/ssh/sshd_config para que:
    root no pueda entrar                  PermitRootLogin no
    no se admitan contraseñas             PasswordAuthentication no
Ojo: si una opción se repite, SSH hace caso a la PRIMERA.

Cuando lo tengas: resolver cerrado'
'Su llave sigue dentro, y en más de una cuenta (el comentario está en las notas
del caso). Bórrala de todos los authorized_keys sin tocar las demás. Algunos
archivos los puede leer cualquiera: deja todos los authorized_keys en 600.

Cuando lo tengas: resolver cerrado'
'Último paso: el cortafuegos. sistema/etc/reglas.v4 deja pasar a todo el mundo.
Cámbialo para que:
    el intruso (nota 1) no pueda entrar a NADA, ni siquiera a la web
    SSH (puerto 22) solo se admita desde la oficina, 10.0.0.0/24
    la web (80 y 443) siga abierta para los demás
Gana la primera regla que coincide, así que el orden importa. Una regla es así:
    -A INPUT -p tcp -s 10.0.0.0/24 --dport 22 -j ACCEPT     (o DROP)

Cuando lo tengas: resolver cerrado')

COMANDOS_CAP=(''
  'grep | sort | uniq; awk' 'zgrep | sort | head' 'cat; grep' 'ls; find' 'awk | sort'
  'cat; nano; sed' 'grep; sed; find; chmod' 'cat; nano; iptables')

PISTAS_CAP_A=(''
  'Cuenta los "Failed" de cada IP y quédate con las que pasan de 20. Después mira cuál de ellas tiene un "Accepted".'
  'zgrep funciona como grep, pero también lee archivos .gz. Con -h no escribe el nombre del archivo.'
  'grep -f ARCHIVO busca todas las líneas de ese archivo, y con -v muestra las que NO están.'
  'find entiende de permisos (-perm -4000 es SUID) y de fechas (-newer ARCHIVO).'
  'En awk, una tabla suma por separado: s[$3] += $5. Descarta antes los destinos de casa.'
  'Las líneas que empiezan por # no cuentan. Cambia la primera que sí cuenta, o todas.'
  'grep -rl dice qué archivos contienen un texto, y sed -i "/TEXTO/d" borra sus líneas.'
  'Primero la regla que descarta al intruso; después lo permitido; y la política de INPUT en DROP.')
PISTAS_CAP_B=(''
  "grep Failed registros/auth.log | grep -oE '[0-9]+(\\.[0-9]+){3}' | sort | uniq -c | awk '\$1 > 20'   (y busca cada una con grep Accepted)"
  'zgrep -hF " LA_IP " registros/auth.log* | sort | head -n 1'
  'cat sistema/home/*/.ssh/authorized_keys | grep -vxFf sistema/llaves_aprobadas.txt'
  'find sistema/usr -type f -perm -4000 -newer sistema/ultima_copia'
  "awk -F, 'NR > 1 && \$3 !~ /^10\\.0\\.0\\./ {s[\$3] += \$5} END {for (d in s) print s[d], d}' registros/conexiones.csv | sort -n"
  "sed -i -e 's/^PermitRootLogin.*/PermitRootLogin no/' -e 's/^PasswordAuthentication.*/PasswordAuthentication no/' sistema/etc/ssh/sshd_config"
  "sed -i '/COMENTARIO/d' sistema/home/*/.ssh/authorized_keys; chmod 600 sistema/home/*/.ssh/authorized_keys"
  ':INPUT DROP [0:0]   y, como primera regla:   -A INPUT -s LA_IP -j DROP')

linea_ssh() { # FECHA_HORA TEXTO
  printf '%s biblioteca sshd[%d]: %s port %d ssh2\n' "$1" $((RANDOM % 9000 + 1000)) "$2" $((RANDOM % 20000 + 40000))
}

preparar_aventura() {
  local ips=() intruso ruidosa ruidosa2 vecina dia hora i j n f llave comentario programa almacen u usuarios nombres
  mkdir -p registros sistema/usr/bin sistema/usr/sbin sistema/etc/ssh
  # Todas de tres cifras al final: ninguna es el principio de otra.
  while ((${#ips[@]} < 12)); do
    i=203.0.113.$((RANDOM % 150 + 100))
    if [[ " ${ips[*]} " != *" $i "* ]]; then ips+=("$i"); fi
  done
  intruso=${ips[0]} ruidosa=${ips[1]} ruidosa2=${ips[2]} vecina=${ips[3]}
  usuarios=(ana luis eva marta pablo nora hugo irene)

  # 1. El intruso no es quien más falla, ni la única IP que falla y luego entra.
  {
    for ((i = 0; i < 90; i++)); do linea_ssh "$(hora_de 2026-03-09 $((i * 400)))" "Failed password for root from $ruidosa"; done
    for ((i = 0; i < 55; i++)); do linea_ssh "$(hora_de 2026-03-09 $((i * 500 + 7)))" "Failed password for admin from $ruidosa2"; done
    for ((i = 0; i < 38; i++)); do linea_ssh "$(hora_de 2026-03-09 $((i * 60 + 9000)))" "Failed password for luis from $intruso"; done
    linea_ssh "$(hora_de 2026-03-09 11400)" "Accepted password for luis from $intruso"
    for ((i = 0; i < 3; i++)); do linea_ssh "$(hora_de 2026-03-09 $((i * 20 + 30000)))" "Failed password for eva from $vecina"; done
    linea_ssh "$(hora_de 2026-03-09 30090)" "Accepted password for eva from $vecina"
    for i in "${!usuarios[@]}"; do linea_ssh "$(hora_de 2026-03-09 $((i * 700 + 28000)))" "Accepted publickey for ${usuarios[i]} from 10.0.0.$((i + 11))"; done
  } | sort > registros/auth.log
  echo "$intruso" > "$GB_ESTADO/clave.1"

  # 2. Seis semanas de registros: aparece en varias, y otras IP son más antiguas.
  dia=$((RANDOM % 7 + 1))
  echo "2026-02-$(printf '%02d' "$dia")" > "$GB_ESTADO/clave.2"
  n=0
  for f in 2026-03-0 2026-02-2 2026-02-1 2026-02-0 2026-01-2 2026-01-1; do
    n=$((n + 1))
    {
      for ((i = 1; i <= 7; i++)); do
        for j in 1 2 3; do linea_ssh "$(hora_de "$f$i" $((RANDOM % 80000)))" "Failed password for root from ${ips[RANDOM % 8 + 4]}"; done
        if ((n == 1 && i == 3 || n == 2 && i % 2 || n == 4 && i >= dia)); then
          linea_ssh "$(hora_de "$f$i" $((RANDOM % 80000)))" "Failed password for luis from $intruso"
        fi
      done
    } | sort > "registros/auth.log.$n"
    if ((n > 1)); then gzip "registros/auth.log.$n"; fi
  done

  # 3 y 7. Una llave de más, en dos cuentas.
  barajar respaldo mantenimiento soporte impresora monitor
  comentario=${BARAJADO[0]}@$((RANDOM % 900 + 100))
  echo "$comentario" > "$GB_ESTADO/clave.3"
  llave=$(clave_falsa "$comentario")
  mkdir -p "$GB_ESTADO/llaves"
  for u in "${usuarios[@]}"; do
    mkdir -p "sistema/home/$u/.ssh"
    { clave_falsa "$u@portatil"; clave_falsa "$u@casa"; } > "$GB_ESTADO/llaves/$u"
  done
  cat "$GB_ESTADO"/llaves/* | sort > sistema/llaves_aprobadas.txt
  barajar "${usuarios[@]}"
  nombres=("${BARAJADO[@]}")
  for i in "${!nombres[@]}"; do
    u=${nombres[i]} f=sistema/home/${nombres[i]}/.ssh/authorized_keys
    cp "$GB_ESTADO/llaves/$u" "$f"
    # En una cuenta va al principio y en la otra al final.
    if ((i == 0)); then { echo "$llave"; cat "$GB_ESTADO/llaves/$u"; } > "$f"; fi
    if ((i == 1)); then echo "$llave" >> "$f"; fi
    if ((i % 3 == 0)); then chmod 644 "$f"; else chmod 600 "$f"; fi
  done

  # 4. Programas: SUID antiguos, normales nuevos y uno que es las dos cosas.
  barajar .cache-x syncd fontutil helper2 dbus-aux
  programa=${BARAJADO[0]}
  for i in passwd su mount umount newgrp chsh gpasswd; do
    echo "programa $i" > "sistema/usr/bin/$i"
    chmod 4755 "sistema/usr/bin/$i"
    touch -t 202601100900 "sistema/usr/bin/$i"
  done
  touch -t 202602010000 sistema/ultima_copia
  for i in informe catalogo prestamos indexar "${BARAJADO[@]:1}"; do
    echo "programa $i" > "sistema/usr/sbin/$i"
    chmod 755 "sistema/usr/sbin/$i"
  done
  echo 'programa' > "sistema/usr/sbin/$programa"
  chmod 4755 "sistema/usr/sbin/$programa"
  echo "$programa" > "$GB_ESTADO/clave.4"

  # 5. Señuelos: el envío más grande, el destino más repetido y uno de casa.
  i=$((RANDOM % 100 + 100))
  almacen=198.51.100.$i
  echo "$almacen" > "$GB_ESTADO/clave.5"
  {
    for ((j = 0; j < 40; j++)); do envio "$almacen" $((RANDOM % 9000 + 60000)); done
    for ((j = 0; j < 120; j++)); do envio 192.0.2.10 $((RANDOM % 900 + 100)); done
    envio 192.0.2.77 1500000
    for ((j = 0; j < 30; j++)); do envio 10.0.0.5 $((RANDOM % 9000 + 200000)); done
    for ((j = 0; j < 40; j++)); do envio 192.0.2.$((RANDOM % 90 + 100)) $((RANDOM % 9000 + 1000)); done
  } | sort > "$GB_ESTADO/envios"
  { echo 'hora,origen,destino,puerto,bytes'; cat "$GB_ESTADO/envios"; } > registros/conexiones.csv

  # 6. La opción que manda es la primera sin comentar.
  cat > sistema/etc/ssh/sshd_config << 'FIN'
# Servidor SSH de la biblioteca
Port 22
#PermitRootLogin no
PermitRootLogin yes
#PasswordAuthentication no
PasswordAuthentication yes
PubkeyAuthentication yes

# Añadido el 9 de marzo
PasswordAuthentication yes
FIN

  # 8. Todo abierto.
  cat > sistema/etc/reglas.v4 << 'FIN'
*filter
:INPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A INPUT -p tcp --dport 22 -j ACCEPT
-A INPUT -p tcp --dport 80 -j ACCEPT
-A INPUT -p tcp --dport 443 -j ACCEPT
COMMIT
FIN
  for i in 6 7 8; do echo cerrado > "$GB_ESTADO/clave.$i"; done
  echo 1 > "$GB_ESTADO/capitulo"
}
hora_de() { # DÍA SEGUNDOS
  printf '%sT%02d:%02d:%02d' "$1" $(($2 / 3600)) $(($2 % 3600 / 60)) $(($2 % 60))
}
envio() { # DESTINO BYTES
  printf '%s,10.0.0.%d,%s,%d,%d\n' "$(hora_de 2026-03-09 $((RANDOM % 80000)))" $((RANDOM % 8 + 11)) "$1" 443 "$2"
}

normalizar_clave() { if (($1 == 4)); then echo "${2##*/}"; else echo "$2"; fi; }
al_empezar() { :; }
al_mostrar() { :; }
al_fallar() { if (($1 >= 6)); then aviso "Cuando lo hayas arreglado, escribe: resolver cerrado"; fi; }
comprobar_extra() {
  case $1 in
    6) revisar_sshd ;;
    7) revisar_llaves ;;
    8) revisar_muro ;;
    *) return 0 ;;
  esac && return 0
  if (($1 >= 6)); then echo '¿Lo has roto? Usa abandonar y vuelve a entrar: sigues en este capítulo con los archivos nuevos.'; fi
  return 1
}

revisar_sshd() {
  local f=sistema/etc/ssh/sshd_config o suyo
  existe "$f" || return 1
  for o in 'PermitRootLogin no' 'PasswordAuthentication no' 'PubkeyAuthentication yes' 'Port 22'; do
    suyo=$(limpio "$f" | sed 's/ *= */ /' | awk -v o="${o% *}" 'tolower($1) == tolower(o) {print $2; exit}' | tr -d '"')
    if [[ $suyo != "${o#* }" ]]; then mal "${o% *} vale \"${suyo:-nada}\" y debería ser \"${o#* }\"."; return 1; fi
  done
}

revisar_llaves() {
  local u f malos
  for f in "$GB_ESTADO"/llaves/*; do
    u=${f##*/}
    existe "sistema/home/$u/.ssh/authorized_keys" || return 1
    if grep -qF "$(leer_estado clave.3)" "sistema/home/$u/.ssh/authorized_keys"; then mal "La llave del intruso sigue en alguna cuenta."; return 1; fi
    if ! cmp -s <(sort "$f") <(limpio "sistema/home/$u/.ssh/authorized_keys" | sort); then mal "Las llaves de $u no son las que tenía aprobadas."; return 1; fi
  done
  malos=$(find sistema/home -name authorized_keys ! -perm 600)
  if [[ -n $malos ]]; then mal "Todavía no tienen permisos 600:"; echo "$malos"; return 1; fi
}

revisar_muro() {
  local intruso
  intruso=$(leer_estado clave.1)
  existe sistema/etc/reglas.v4 || return 1
  leer_reglas sistema/etc/reglas.v4 || return 1
  prueba_paso no 'la web para el intruso' eth0 tcp "$intruso" 80 NEW &&
    prueba_paso no 'la web segura para el intruso' eth0 tcp "$intruso" 443 NEW &&
    prueba_paso no 'SSH para el intruso' eth0 tcp "$intruso" 22 NEW &&
    prueba_paso no 'lo que el intruso ya tenía abierto' eth0 tcp "$intruso" 443 ESTABLISHED &&
    prueba_paso si 'SSH desde la oficina' eth0 tcp 10.0.0.12 22 NEW &&
    prueba_paso no 'SSH desde fuera' eth0 tcp 192.0.2.44 22 NEW &&
    prueba_paso si 'la web (80)' eth0 tcp 192.0.2.44 80 NEW &&
    prueba_paso si 'la web (443)' eth0 tcp 192.0.2.44 443 NEW &&
    prueba_paso si 'lo que el equipo se envía a sí mismo' lo tcp 127.0.0.1 5432 NEW &&
    prueba_paso si 'las respuestas a lo que pide el equipo' eth0 tcp 192.0.2.44 40000 ESTABLISHED &&
    prueba_paso no 'la base de datos desde fuera' eth0 tcp 192.0.2.44 3306 NEW
}
