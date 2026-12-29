#!/usr/bin/env bash
# Pruebas de BashGames: bash tests/test.sh
# shellcheck disable=SC2016,SC1091,SC2034,SC2154

source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

for f in "$GB_RAIZ"/{bashgames.sh,lib/*.sh,lib/shell.rc,juegos/*.sh,tests/*.sh,paquetes/*/*.sh}; do prueba "sintaxis de $f" 0 bash -n "$f"; done

# --- Misiones: sin resolver falla, con la solución pasa ---
source "$GB_RAIZ/juegos/misiones.sh"
MAL=(''
  "grep 50 acceso.log | cut -d' ' -f1 | sort -u > ips.txt"
  "echo 'norte 1' > totales.txt"
  "sed -e 's/8080/9090/' -e '/^#/d' config.ini > n && mv n config.ini"
  "find datos -name '*.tmp' -delete"
  'uniq -c historial.txt | sort -rn | head -3 > top3.txt'
  'chmod -R 755 web'
  'ln -sfn versiones/v2 actual; rm enlaces/*'
  'kill $(cat "$GB_ESTADO/procesos"); sleep 0.3'
  'tar -czf copia.tar.gz proyecto'
  "printf '%s\n' '#!/bin/bash' '[ \$# -eq 0 ] && exit 2' 'echo 3' > contar.sh; chmod +x contar.sh"
  'ls datos/* > corruptos.txt'
  'paste -d" " <(cut -d" " -f2 empleados.txt) <(cut -d" " -f2 salarios.txt) > nomina.txt'
  'bash programa.sh > salida.txt 2>&1; echo 0 > codigo.txt; : > errores.txt'
  'for f in fotos/*; do mv "$f" "${f// /_}"; done'
  'rm fotos/IMG_002.jpg'
  "printf '%s\n' '#!/bin/bash' '[ -f \"\$1\" ] || exit 1' 'mv \"\$1\" \"\$1.1\"; : > \"\$1\"' > rotar.sh; chmod +x rotar.sh"
  "ls disco > grandes.txt"
  "find almacen -name '*.dat' > nombres.txt"
  "mkdir archivo; cp logs/* archivo/"
  "grep -B2 caido servidores.txt | awk '/nombre/ {print \$2}' > caidos.txt"
  "printf '%s\\n' '#!/bin/bash' 'echo \"\$1\"' > repetir.sh; chmod +x repetir.sh"
  "printf '%s\\n' '#!/bin/bash' 'export TRABAJO=\$(mktemp -d)' '\"\$@\"' 'rm -rf \"\$TRABAJO\"' > con_temporal.sh; chmod +x con_temporal.sh"
  "cat \"\$GB_ESTADO/red.web.puerto\" > puerto.txt"
  "curl -s \"\$(cat url.txt)/estado\" > respuesta.json"
  "for r in \$(cat rutas.txt); do curl -sf \"\$(cat url.txt)\$r\" >/dev/null || echo \$r; done > rotas.txt"
  "curl -s \"\$(cat url.txt)/pedidos?pagina=1\" | awk -F, '{s+=\$2} END {print s}' > total.txt"
  "curl -s -d '{\"usuario\": \"ana\"}' \"\$(cat url.txt)/registro\" | cut -d' ' -f2 > codigo.txt"
  "cut -d' ' -f4 conexiones.txt | cut -d: -f1 | sort | uniq -c | awk '\$1 >= 20 {print \$2}' > sospechosas.txt")
# La solución pública usa pkill, que alcanzaría a otra partida abierta.
SOLUCIONES[23]="lsof -nP -a -p \$(sed -n 2p \"\$GB_ESTADO/procesos\") -iTCP -sTCP:LISTEN | awk 'NR == 2 {sub(/.*:/, \"\", \$9); print \$9}' > puerto.txt"
SOLUCIONES[8]='kill -9 $(sed 1d "$GB_ESTADO/procesos"); sleep 0.3'
prueba "todas las misiones tienen textos" 0 test \
  "${#NOMBRES[@]} ${#TEXTOS[@]} ${#PISTAS_A[@]} ${#PISTAS_B[@]} ${#SOLUCIONES[@]} ${#LECCIONES[@]}" = '29 29 29 29 29 29'
export GB_JUEGO=misiones GB_MISION no_proxy=127.0.0.1 NO_PROXY=127.0.0.1
for ((GB_MISION = 1; GB_MISION <= TOTAL_MISIONES; GB_MISION++)); do
  if ! disponible_mision "$GB_MISION"; then echo "Omitida la misión $GB_MISION: faltan herramientas"; continue; fi
  crear_partida
  (cd "$GB_DIR" && "preparar_$GB_MISION")
  prueba "misión $GB_MISION sin resolver" 1 accion comprobar
  en_juego "${MAL[GB_MISION]}" > /dev/null 2>&1
  prueba "misión $GB_MISION mal resuelta" 1 accion comprobar
  prueba "misión $GB_MISION reiniciar" 0 accion reiniciar
  prueba "misión $GB_MISION tras reiniciar" 1 accion comprobar
  en_juego "${SOLUCIONES[GB_MISION]}"
  prueba "misión $GB_MISION resuelta" 10 accion comprobar
  prueba "misión $GB_MISION da 100 puntos" 0 test "$(leer_estado resultado)" = 100
  mapfile -t pids < <(cat "$GB_ESTADO/procesos" 2> /dev/null)
  dir=$GB_TMP
  terminar_partida
  sleep 0.1
  prueba "misión $GB_MISION borra su carpeta" 1 test -e "$dir"
  for pid in "${pids[@]}"; do prueba "misión $GB_MISION sin proceso $pid" 1 vivo "$pid"; done
done

# --- Taller: el script roto falla y el corregido pasa ---
source "$GB_RAIZ/juegos/taller.sh"
GB_JUEGO=taller
prueba "el taller tiene todos los textos" 0 test \
  "${#T_NOMBRES[@]} ${#T_ARCHIVOS[@]} ${#T_TEXTOS[@]} ${#T_ROTOS[@]} ${#T_SOLUCIONES[@]} ${#T_PISTAS_A[@]} ${#T_PISTAS_B[@]} ${#T_LECCIONES[@]}" = '9 9 9 9 9 9 9 9'
for ((GB_MISION = 1; GB_MISION <= TOTAL_TALLER; GB_MISION++)); do
  crear_partida
  (cd "$GB_DIR" && preparar_taller "$GB_MISION")
  prueba "taller $GB_MISION roto" 1 accion comprobar
  printf '%s\n' "${T_SOLUCIONES[GB_MISION]}" > "$GB_DIR/${T_ARCHIVOS[GB_MISION]}"
  prueba "taller $GB_MISION arreglado" 10 accion comprobar
  prueba "taller $GB_MISION reiniciar" 0 accion reiniciar
  prueba "taller $GB_MISION roto de nuevo" 1 accion comprobar
done

# --- Primeros pasos ---
source "$GB_RAIZ/juegos/inicio.sh"
GB_JUEGO=inicio
prueba "primeros pasos: todos los textos" 0 test \
  "${#I_NOMBRES[@]} ${#I_TEXTOS[@]} ${#I_PISTAS_A[@]} ${#I_SOLUCIONES[@]} ${#I_LECCIONES[@]}" = '11 11 11 11 11'
for ((GB_MISION = 1; GB_MISION <= TOTAL_INICIO; GB_MISION++)); do
  crear_partida
  (cd "$GB_DIR" && preparar_inicio "$GB_MISION")
  prueba "paso $GB_MISION sin resolver" 1 accion comprobar
  en_juego "${I_SOLUCIONES[GB_MISION]}" > /dev/null
  prueba "paso $GB_MISION resuelto" 10 accion comprobar
  prueba "paso $GB_MISION reiniciar" 0 accion reiniciar
  prueba "paso $GB_MISION tras reiniciar" 1 accion comprobar
done

# --- Examen: sin pistas y con límite de tiempo ---
GB_MISION=1
crear_partida
(cd "$GB_DIR" && preparar_inicio 1)
export GB_EXAMEN=1 GB_LIMITE=$(($(date +%s) + 60))
prueba "examen: no da pistas" 0 test "$(accion pista | grep -c 'no hay pistas')" = 1
prueba "examen: dentro de tiempo comprueba" 1 accion comprobar
GB_LIMITE=1
prueba "examen: fuera de tiempo termina" 10 accion comprobar
prueba "examen: fuera de tiempo no puntúa" 1 test -e "$GB_ESTADO/resultado"
unset GB_EXAMEN GB_LIMITE
GB_JUEGO=misiones

# --- Pistas ---
GB_MISION=1
crear_partida
accion pista > /dev/null; accion pista > /dev/null; accion pista > /dev/null
prueba "dos pistas dejan 60 puntos" 0 test "$(puntos_con_pistas)" = 60

# --- Quiz ---
source "$GB_RAIZ/juegos/quiz.sh"
prueba "quiz: 145 preguntas de 6 elementos" 0 test "${#PREGUNTAS[@]}" = 870
prueba "quiz: enunciados sin repetir" 0 test \
  "$(for ((i = 0; i < ${#PREGUNTAS[@]}; i += 6)); do echo "${PREGUNTAS[i]}"; done | sort -u | grep -c .)" = 145
for ((i = 0; i < ${#PREGUNTAS[@]}; i += 6)); do
  distintas=$(printf '%s\n' "${PREGUNTAS[@]:i + 1:4}" | sort -u | grep -c .)
  prueba "quiz: opciones de «${PREGUNTAS[i]}»" 0 test "$distintas" = 4
  prueba "quiz: enunciado y explicación $i" 0 test -n "${PREGUNTAS[i]}" -a -n "${PREGUNTAS[i + 5]}"
done
prueba "quiz: partida completa" 0 jugar_quiz < <(yes a | head -10)
cp "$TMPDIR/salida" "$TMPDIR/quiz"
prueba "quiz: muestra el resultado" 0 grep -q 'Resultado: ' "$TMPDIR/quiz"

# Repaso espaciado: acertar aleja la pregunta y fallar la trae de vuelta.
rm -rf "$GB_DATOS"
GB_HOY=100
anotar_respuesta 3 1
prueba "repaso: el 1.er acierto vuelve en 1 día" 0 test "$(leer_punto repaso.3.dia)" = 101
GB_HOY=101
clasificar_preguntas
prueba "repaso: pendiente al llegar el día" 0 test "${PENDIENTES[*]}" = 3
anotar_respuesta 3 1
prueba "repaso: el 2.º acierto vuelve en 3 días" 0 test "$(leer_punto repaso.3.dia)" = 104
anotar_respuesta 3 0
prueba "repaso: el fallo vuelve hoy a la caja 1" 0 test "$(leer_punto repaso.3.dia) $(leer_punto repaso.3.caja)" = '101 1'

# Repaso de misiones completadas.
rm -rf "$GB_DATOS"
completar_nivel mision.5 100
prueba "repaso de misión: vuelve en 1 día" 0 test "$(leer_punto mision.5.dia)" = 102
prueba "repaso de misión: hoy no toca" 1 toca_repasar mision.5
completar_nivel mision.5 100
prueba "repaso de misión: repetir antes no la aleja" 0 test "$(leer_punto mision.5.dia)" = 102
GB_HOY=102
prueba "repaso de misión: toca al llegar el día" 0 test "$(nivel_para_repasar mision "$TOTAL_MISIONES")" = 5
completar_nivel mision.5 60
prueba "repaso de misión: con pistas vuelve mañana" 0 test "$(leer_punto mision.5.dia) $(leer_punto mision.5.caja)" = '103 1'
prueba "repaso de misión: conserva el récord" 0 test "$(leer_punto mision.5)" = 100
rm -rf "$GB_DATOS"
GB_HOY=101

# Tiempos: se guarda el mejor.
INICIO_PARTIDA=$((SECONDS - 90)); anotar_tiempo mision.5
prueba "tiempo: el primero" 0 test "$NOTA_TIEMPO" = 'Tiempo: 1:30'
INICIO_PARTIDA=$((SECONDS - 200)); anotar_tiempo mision.5
prueba "tiempo: uno peor no lo cambia" 0 test "$(leer_punto mision.5.tiempo)" = 90
INICIO_PARTIDA=$((SECONDS - 60)); anotar_tiempo mision.5
prueba "tiempo: uno mejor se anuncia" 0 grep -q 'Mejor tiempo! Antes: 1:30' <(echo "$NOTA_TIEMPO")
prueba "tiempo: con horas" 0 test "$(formatear_tiempo 3725; echo "$REPLY")" = 1:02:05
rm -rf "$GB_DATOS"

# Racha: sube en días seguidos y se pierde al saltarse uno.
anotar_racha; anotar_racha
prueba "racha: un día" 0 test "$(leer_racha)" = 1
GB_HOY=102; anotar_racha
prueba "racha: dos días" 0 test "$(leer_racha)" = 2
GB_HOY=104
prueba "racha: perdida" 0 test "$(leer_racha)" = 0
anotar_racha
prueba "racha: vuelve a empezar" 0 test "$(leer_racha)" = 1
unset GB_HOY
prueba "hoy: día local" 0 test "$(TZ=UTC hoy)" = "$(($(date +%s) / 86400))"

# --- Contrarreloj ---
source "$GB_RAIZ/juegos/contrarreloj.sh"
crear_partida
(cd "$GB_DIR" && preparar_contrarreloj)
ESPERADO=(3 'ana luis nginx eva' 1155 '10:03 ERROR disco db1 10:04 INFO login web1 10:05 ERROR red web2'
  'alquiler 700 comida 310 luz 80 internet 40 agua 25' 'azul negro rojo verde' rojo 3
  'ROJO AZUL VERDE ROJO NEGRO AZUL ROJO' 'web1 web2 db1 web1 web2 db1 web3 web1' 'ana eva'
  '10:01 INFO inicio web1 10:03 ERROR disco db1 10:04 INFO login web1 10:05 ERROR red web2 10:07 ERROR memoria web3 10:08 INFO fin web1'
  15 'ana@uno.com luis.gil@dos.org eva@tres.net' 20
  'raton,norte,12 cable,sur,30 raton,sur,8 teclado,norte,5 cable,norte,10'
  '10:08 INFO fin web1 10:07 ERROR memoria web3 10:06 DEBUG cache db1 10:05 ERROR red web2 10:04 INFO login web1 10:03 ERROR disco db1 10:02 DEBUG carga web2 10:01 INFO inicio web1'
  '3:10:03 ERROR disco db1 5:10:05 ERROR red web2 7:10:07 ERROR memoria web3' 'luis eva'
  '10:01 INFO inicio srv1 10:02 DEBUG carga srv2 10:03 ERROR disco db1 10:04 INFO login srv1 10:05 ERROR red srv2 10:06 DEBUG cache db1 10:07 ERROR memoria srv3 10:08 INFO fin srv1'
  'rojo,azul,verde,rojo,negro,azul,rojo' 4 alquiler '10:07 ERROR memoria web3'
  'web db cache' 2 'nginx node postgres redis' db 'RUN apk add curl RUN adduser -D app' alpine
  'root soporte' 'daemon www' '30 2 * * * /opt/copia.sh */15 * * * * /opt/revisa.sh 0 8 1 * * /opt/informe.sh'
  '/opt/copia.sh /opt/revisa.sh /opt/informe.sh' 5 '10.0.0.7 10.0.0.9' 10.0.0.9 2222 '22 80 443' 2
  tienda.example '/ /img/' '*-*-* 03:30:00' 'Unit Timer Install' 'informes buscador' 2 'nginx node postgres' '3 eva 2 ana 1 luis')
prueba "contrarreloj: 48 retos con su salida esperada" 0 test "${#RETOS[@]} ${#ESPERADO[@]}" = '96 48'
for ((i = 0; i < ${#RETOS[@]} / 2; i++)); do
  ejecutar_reto "${RETOS[i * 2 + 1]}" 5
  prueba "reto $i" 0 test "$(salida_normal | paste -sd' ' -)" = "${ESPERADO[i]}"
done
ejecutar_reto 'rm -rf ./*' 5
prueba "contrarreloj: los datos originales no cambian" 0 test -f "$GB_DIR/app.log"
SECONDS=0
ejecutar_reto 'sleep 30' 1
ejecutar_reto 'yes' 1
ejecutar_reto 'cat' 5
prueba "contrarreloj: corta los comandos que no terminan" 0 test "$SECONDS" -le 5
prueba "contrarreloj: limita la salida" 0 test "$(wc -c < "$GB_ESTADO/salida")" -le 1048576

# --- Aventura ---
source "$GB_RAIZ/juegos/aventura.sh"
GB_JUEGO=aventura
crear_partida
(cd "$GB_DIR" && preparar_aventura)
prueba "aventura: sin clave" 1 accion resolver
PISTA_REAL=(''
  "comm -12 <(grep Failed logs/auth.log | grep -oE '[0-9]+(\.[0-9]+){3}' | sort -u) <(grep Accepted logs/auth.log | grep -oE '[0-9]+(\.[0-9]+){3}' | sort -u)"
  'grep -rhF "origen=$(cat "$GB_ESTADO/clave.1") " sistema/ | sed "s/.*alias=//"'
  'base64 -d sistema/var/mensaje.b64 | base64 -d | sed -n "s/.*secreta es: //p"'
  'find sistema/opt -type f -perm -u=x -perm -o=w'
  'ps -ww -o args= -p "$(cat "$GB_ESTADO/procesos")" | sed "s/.*--canal=//"'
  "awk -F: '\$3 == 0 && \$1 != \"root\" {print \$1}' sistema/etc/passwd"
  "grep -rhE '^7 3 \* \* \* ' sistema/etc/cron.d | sed 's/.* //'"
  'diff <(sort sistema/etc/original.conf) <(sort sistema/etc/actual.conf) | sed -n "s/^> .* = //p"'
  'for f in sistema/var/fotos/*; do gzip -t "$f" 2>/dev/null && tar -xzOf "$f"; done | sed -n "s/^Palabra: //p"'
  "ls sistema/var/partes/* | sort -V | xargs cat | tr 'a-z' 'n-za-m' | awk '{print \$NF}'")
for ((c = 1; c <= TOTAL_CAPITULOS; c++)); do
  prueba "capítulo $c: clave falsa" 1 accion resolver nada
  clave=$(en_juego "${PISTA_REAL[c]}")
  if (( c == 5 )); then
    prueba "capítulo 5: fantasma vivo" 1 accion resolver "$clave"
    kill "$(< "$GB_ESTADO/procesos")"; sleep 0.3
    prueba "capítulo 5: clave falsa y fantasma muerto" 1 accion resolver nada
    pid=$(< "$GB_ESTADO/procesos")
    prueba "capítulo 5: el fantasma resucita" 0 vivo "$pid"
    kill "$pid"; sleep 0.3
    prueba "capítulo 5: resuelto" 0 accion resolver "$clave"
    prueba "aventura: guarda el avance" 0 test "$(leer_punto aventura.capitulo) $(leer_punto aventura.puntos)" = '6 500'
  else
    prueba "capítulo $c: resuelto" $((c == TOTAL_CAPITULOS ? 10 : 0)) accion resolver "$clave"
  fi
done
prueba "aventura: 1000 puntos" 0 test "$(leer_estado resultado)" = 1000

# --- Segunda aventura ---
source "$GB_RAIZ/juegos/aventura2.sh"
if disponible_red; then
  GB_JUEGO=aventura2
  crear_partida
  (cd "$GB_DIR" && preparar_aventura)
  mapfile -t pids < "$GB_ESTADO/procesos"
  U='U=http://127.0.0.1:$(cat "$GB_ESTADO/clave.1"); '
  CURL_REAL=(''
    'lsof -nP -a -p "$(sed -n 2p "$GB_ESTADO/procesos")" -iTCP -sTCP:LISTEN | sed -n "2s/.*:\([0-9]*\) .*/\1/p"'
    "$U"'curl -sI "$U/bitacora" | tr -d "\r" | sed -n "s/^X-Farero: //p"'
    "$U"'for i in $(seq 60); do curl -sf "$U/sala/$i"; done | sed "s/.*: //"'
    "$U"'p=1; while d=$(curl -s "$U/mareas?pagina=$p"); [ -n "$d" ]; do echo "$d"; p=$((p + 1)); done | sort -t, -k2,2n | tail -n 1 | cut -d, -f1'
    "$U"'for pin in {a..d}{00..99}; do curl -sf "$U/puerta?pin=$pin" > /dev/null && echo "$pin" && break; done'
    "$U"'curl -s -H "Content-Type: application/json" -d "{\"farero\": \"$(cat "$GB_ESTADO/clave.2")\", \"palabra\": \"$(cat "$GB_ESTADO/clave.3")\", \"pin\": \"$(cat "$GB_ESTADO/clave.5")\"}" "$U/encender" | sed "s/.*: //"')
  for ((c = 1; c <= TOTAL_CAPITULOS; c++)); do
    prueba "faro $c: clave falsa" 1 accion resolver nada
    prueba "faro $c: resuelto" $((c == TOTAL_CAPITULOS ? 10 : 0)) accion resolver "$(en_juego "${CURL_REAL[c]}")"
    if ((c == 2)); then
      kill "${pids[1]}"; sleep 0.3
      prueba "faro: avisa de que lo ha vuelto a arrancar" 0 test "$(accion mision | grep -c 'vuelto a arrancar')" = 1
      prueba "faro: responde en el mismo puerto" 0 en_juego "$U"'curl -sf "$U/"'
      mapfile -t pids < "$GB_ESTADO/procesos"
    fi
  done
  prueba "faro: 600 puntos" 0 test "$(leer_estado resultado)" = 600
  prueba "faro: guarda su propio avance" 0 test "$(leer_punto aventura2.capitulo)" = 6
  prueba "faro: rechaza datos falsos" 0 en_juego "$U"'curl -s -H "Content-Type: application/json" -d "{}" "$U/encender" | grep -q "no son correctos"'
  terminar_partida; sleep 0.1
  for pid in "${pids[@]}"; do prueba "faro: sin proceso $pid" 1 vivo "$pid"; done
else
  echo "Omitida la segunda aventura: faltan herramientas"
fi

# --- Tercera aventura ---
source "$GB_RAIZ/juegos/aventura3.sh"
GB_JUEGO=aventura3
crear_partida
(cd "$GB_DIR" && preparar_aventura)
R=registros H='sistema/home/*/.ssh/authorized_keys'
RASTRO=(''
  "for ip in \$(grep Failed $R/auth.log | grep -oE '[0-9]+(\.[0-9]+){3}' | sort | uniq -c | awk '\$1 > 20 {print \$2}'); do grep Accepted $R/auth.log | grep -qF \"from \$ip \" && echo \$ip; done"
  "zgrep -hF \" \$(cat \"\$GB_ESTADO/clave.1\") \" $R/auth.log* | sort | head -n 1 | cut -dT -f1"
  "cat $H | grep -vxFf sistema/llaves_aprobadas.txt | awk '{print \$NF}' | sort -u"
  'find sistema/usr -type f -perm -4000 -newer sistema/ultima_copia'
  "awk -F, 'NR > 1 && \$3 !~ /^10\.0\.0\./ {s[\$3] += \$5} END {for (d in s) print s[d], d}' $R/conexiones.csv | sort -n | tail -n 1 | cut -d' ' -f2")
for c in 1 2 3 4 5; do
  prueba "puerta $c: clave falsa" 1 accion resolver nada
  prueba "puerta $c: la pista de comandos da una sola clave" 0 test "$(en_juego "${RASTRO[c]}" | wc -l)" -eq 1
  prueba "puerta $c: resuelto" 0 accion resolver "$(en_juego "${RASTRO[c]}")"
done
prueba "puerta 6: sin arreglar" 1 accion resolver cerrado
en_juego 'echo "PermitRootLogin no" >> sistema/etc/ssh/sshd_config; echo "PasswordAuthentication no" >> sistema/etc/ssh/sshd_config'
prueba "puerta 6: añadir al final no vale" 1 accion resolver cerrado
en_juego "sed -i -e 's/^PermitRootLogin.*/PermitRootLogin no/' -e 's/^PasswordAuthentication.*/PasswordAuthentication no/' sistema/etc/ssh/sshd_config"
prueba "puerta 6: resuelto" 0 accion resolver cerrado
prueba "puerta 7: sin arreglar" 1 accion resolver cerrado
en_juego "sed -i \"/\$(cat "$GB_ESTADO/clave.3")/d\" $H"
prueba "puerta 7: faltan los permisos" 1 accion resolver cerrado
en_juego "chmod 600 $H; cp sistema/home/ana/.ssh/authorized_keys guardada; : > sistema/home/ana/.ssh/authorized_keys"
prueba "puerta 7: no se pueden borrar las demás" 1 accion resolver cerrado
en_juego "cat guardada > sistema/home/ana/.ssh/authorized_keys"
prueba "puerta 7: resuelto" 0 accion resolver cerrado
prueba "puerta 8: sin arreglar" 1 accion resolver cerrado
muro() { en_juego "printf '%s\n' '*filter' ':INPUT DROP [0:0]' $1 COMMIT > sistema/etc/reglas.v4"; }
LIBRES="'-A INPUT -i lo -j ACCEPT' '-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT' '-A INPUT -p tcp -s 10.0.0.0/24 --dport 22 -j ACCEPT' '-A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT'"
FUERA="'-A INPUT -s $(cat "$GB_ESTADO/clave.1") -j DROP'"
muro "$LIBRES $FUERA"
prueba "puerta 8: el orden importa" 1 accion resolver cerrado
muro "$FUERA $LIBRES"
prueba "puerta 8: resuelto" 10 accion resolver cerrado
prueba "puerta: 800 puntos" 0 test "$(leer_estado resultado)" = 800
terminar_partida

# --- Paquetes: Git y permisos especiales ---
source "$GB_RAIZ/juegos/paquete.sh"
declare -A MAL_PAQUETE=(
  [git/01]='cd proyecto; git init -q; git add .; git commit -qm todo; echo secreto.env > .gitignore; git add .; git commit -qm tarde'
  [git/02]='cd proyecto; git branch arreglo; sed -i s/erorr/error/ app.txt; git commit -qam directo'
  [git/03]='cd proyecto; git merge -q tema; git add .; git commit -qm "con marcas"'
  [git/04]='cd proyecto; git reset -q --hard "HEAD@{2}"'
  [git/05]='cd proyecto; git reset -q --hard HEAD~3'
  [git/06]='cd proyecto; git rev-parse HEAD > ../culpable.txt'
  [git/07]='cd proyecto; git merge -q experimento'
  [git/08]='cd proyecto; sed -i s/80800/8080/ app.txt; git commit -qam todo'
  [git/09]='git clone -q servidor.git proyecto; cd proyecto; echo "probar el pago" >> tareas.txt; git commit -qam "sin enviar"'
  [git/10]='cd proyecto; git push -q --force'
  [git/11]='cd proyecto; git add validar.txt; git commit -qm "Añade el formulario"'
  [git/12]='cd proyecto; git merge -q --no-edit buscador'
  [permisos/01]="printf '%s\n' 4755 2775 1777 4744 2751 3771 > octal.txt"
  [permisos/02]='chmod 777 buzon'
  [permisos/03]='chmod -R 2770 equipo'
  [permisos/04]='find sistema -type f -perm /6000 > suid.txt'
  [permisos/05]='chmod 755 lanzador; chmod 777 publica'
  [permisos/06]='find sistema -type f -perm /6000 -exec chmod ug-s {} +'
  [permisos/07]="printf '%s\n' '#!/bin/bash' 'echo \"clave secreta\" > \"\$1\"' > guardar.sh"
  [sistemas/01]="awk -F: '\$3 >= 1000 {print \$1}' sistema/etc/passwd > personas.txt"
  [sistemas/02]="awk -F: '\$2 == \"\" {print \$1}' sistema/etc/shadow > abiertas.txt; sed -i 's/::/:!:/g' sistema/etc/shadow"
  [sistemas/03]="printf '%s\\n' '2 30 * * * /opt/copia.sh' '*/15 * * * 1-5 /opt/revisa.sh' '0 8 1 * * /opt/informe.sh' > tareas.cron"
  [sistemas/04]="printf '%s\\n' '[Unit]' After=network.target User=web '[Service]' ExecStart=/opt/web/servidor Restart=on-failure '[Install]' WantedBy=multi-user.target > web.service"
  [sistemas/05]="grep Failed registro.txt | cut -d' ' -f6 | sort | uniq -c | sort -rn > caidas.txt"
  [sistemas/06]="echo 'ana ALL=(ALL) NOPASSWD: ALL' > sudoers-ana; chmod 440 sudoers-ana"
  [sistemas/07]="printf '%s\\n' '/var/log/tienda/*.log {' weekly 'rotate 7' compress missingok notifempty '}' > tienda.rotate"
  [sistemas/08]="echo \"UUID=\$(grep '\"datos\"' discos.txt | sed 's/.*PARTUUID=\"\(.*\)\"/\1/') /datos ext4 defaults,nofail 0 2\" >> sistema/etc/fstab"
  [sistemas/09]="printf '%s\\n' '[Timer]' 'OnCalendar=*-*-* *:30:00' Persistent=true '[Install]' WantedBy=timers.target > copia.timer"
  [sistemas/10]="grep '^sudo:' sistema/etc/group | cut -d: -f4 | tr , '\\n' | sort -u > admins.txt"
  [sistemas/11]="printf '%s\\n' 'server {' 'listen 80;' 'server_name tienda.example;' 'location / {' 'proxy_pass http://127.0.0.1:3000;' 'root /srv/tienda;' '}' 'location /img/ {' 'proxy_set_header Host \$host;' '}' '}' > tienda.conf"
  [sistemas/12]="sed -nE 's/.*Killed process [0-9]+ \\(([^)]+)\\) total-vm:([0-9]+)kB.*/\\1 \\2/p' nucleo.txt | sort -k2,2nr > muertos.txt"
  [seguridad/01]="ssh-keygen -q -t ed25519 -f .ssh/empresa -C ana@portatil -N ''; ssh-keygen -lf .ssh/empresa.pub > huella.txt"
  [seguridad/02]="sed -i /luis/d .ssh/authorized_keys; cat eva.pub >> .ssh/authorized_keys; chmod 700 .ssh; chmod 600 .ssh/authorized_keys"
  [seguridad/03]="printf '%s\\n' 'Host *' 'Port 2222' 'Host tienda' 'HostName 10.0.0.5' 'User deploy' 'IdentityFile ~/.ssh/empresa' 'Host interno' 'HostName 192.168.50.7' 'User ana' 'ProxyJump tienda' > .ssh/config"
  [seguridad/04]="ssh-keygen -R web.punta -f known_hosts; for c in claves/*.pub; do ssh-keygen -lf \$c | grep -qF \"\$(cat huella-buena.txt)\" || echo web.punta \$(cut -d' ' -f1,2 \$c); done | head -n 1 >> known_hosts"
  [seguridad/05]="printf '%s\\n' 'PermitRootLogin no' 'PasswordAuthentication no' 'AllowUsers ana eva' >> sshd_config"
  [seguridad/06]="grep Failed auth.log | grep -oE 'from [0-9.]+' | sort | uniq -c | awk '\$1 > 10 {print \$3}' > intrusos.txt"
  [seguridad/07]="sed -i '/-p tcp -j DROP/d' reglas.v4"
  [seguridad/08]="printf '%s\\n' '*filter' ':INPUT DROP [0:0]' '-A INPUT -i lo -j ACCEPT' '-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT' '-A INPUT -p tcp -m multiport --dports 22,80,443 -j ACCEPT' COMMIT > reglas.v4"
  [permisos/08]='find servidor -type d -perm -0002 > abiertas.txt; chmod +t servidor/cache')
export GB_JUEGO=paquete GB_ARCHIVO
# Una configuración de Git personal hostil no debe afectar a las misiones.
export HOME_REAL=$HOME HOME=$TMPDIR/casa
mkdir -p "$HOME"
printf '[commit]\n\tgpgsign = true\n[init]\n\tdefaultBranch = otra\n[core]\n\thooksPath = /no\n' > "$HOME/.gitconfig"
prueba "número de misiones por paquete" 0 test "$TOTAL_GIT $TOTAL_PERMISOS $TOTAL_SISTEMAS $TOTAL_DOCKER $TOTAL_SEGURIDAD" = '12 8 12 12 8'
prueba "se leen los 52 títulos" 0 test "$(printf '%s\n' "${G_NOMBRES[@]:1}" "${P_NOMBRES[@]:1}" "${S_NOMBRES[@]:1}" "${D_NOMBRES[@]:1}" "${SG_NOMBRES[@]:1}" | grep -c .)" = 52
for f in "${G_ARCHIVOS[@]:1}" "${P_ARCHIVOS[@]:1}" "${S_ARCHIVOS[@]:1}" "${SG_ARCHIVOS[@]:1}"; do
  n=${f#*/paquetes/}
  n=${n%%-*}
  if [[ $n == git/* ]] && ! command -v git > /dev/null; then echo "Omitida $n: falta git"; continue; fi
  if [[ $n == seguridad/0[134] ]] && ! command -v ssh-keygen > /dev/null; then echo "Omitida $n: falta ssh"; continue; fi
  probar_paquete "$f" "${MAL_PAQUETE[$n]}"
done
# Otras formas válidas de escribir lo mismo.
otra_solucion() { # ARCHIVO SOLUCIÓN
  GB_ARCHIVO=$1
  crear_partida
  (cargar_mision "$1" && cd "$GB_DIR" && preparar)
  en_paquete "$2"
  prueba "otra solución de ${1##*/}" 10 accion comprobar
}
otra_solucion "${S_ARCHIVOS[3]}" "printf '%s\n' '# mis tareas' '0 8 1 * * /opt/informe.sh' '0,15,30,45 * * * mon-fri /opt/revisa.sh' '30 02 * * 0-7 /opt/copia.sh' > tareas.cron"
otra_solucion "${S_ARCHIVOS[6]}" "echo 'ana  ALL = ( root ) NOPASSWD : /usr/bin/systemctl restart nginx' > sudoers-ana; chmod 440 sudoers-ana"
otra_solucion "${SG_ARCHIVOS[5]}" "sed -i -e '/^P[ea]/d' -e '1i permitrootlogin=no\\nPasswordAuthentication no\\nAllowUsers eva\\nAllowUsers ana' sshd_config"
otra_solucion "${SG_ARCHIVOS[8]}" "printf '%s\\n' '*filter' ':INPUT ACCEPT [0:0]' '-A INPUT --in-interface lo -j ACCEPT' '-A INPUT -m state --state RELATED,ESTABLISHED -j ACCEPT' '-A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT' '-A INPUT ! -s 1.1.1.1 -j DROP' COMMIT | sed 's/! -s 1.1.1.1/-p tcp -s 10.0.0.0\\/25 --dport 22/; s/22 -j DROP/22 -j ACCEPT\\n-A INPUT -p tcp -s 10.0.0.128\\/25 --dport 22 -j ACCEPT\\n-A INPUT -j REJECT/' > reglas.v4"
otra_solucion "${G_ARCHIVOS[10]}" 'cd proyecto; git pull -q --no-rebase --no-edit; git push -q'
otra_solucion "${G_ARCHIVOS[11]}" 'cd proyecto; git reset -q --soft HEAD~1; git add .; git commit -qm "Añade el formulario"'
otra_solucion "${G_ARCHIVOS[12]}" 'cd proyecto; git cherry-pick main..buscador'
otra_solucion "${S_ARCHIVOS[9]}" "printf '%s\\n' '[Timer]' 'OnCalendar = 3:30' 'Persistent = yes # siempre' '[Install]' WantedBy=timers.target > copia.timer"
otra_solucion "${S_ARCHIVOS[11]}" "echo 'server{listen 0.0.0.0:80;server_name tienda.example;location /img/{root /srv/tienda/;}location /{proxy_set_header Host \$host;proxy_pass http://127.0.0.1:3000/;}}' > tienda.conf"
nginx_roto() { # Le quita a la solución lo que diga la expresión de sed.
  GB_ARCHIVO=${S_ARCHIVOS[11]}
  en_paquete "$(cargar_mision "$GB_ARCHIVO"; printf '%s' "$SOLUCION")"
  en_juego "sed -i '$1' tienda.conf"
  accion comprobar
}
prueba "nginx: falta un punto y coma" 1 nginx_roto 's/listen 80;/listen 80/'
prueba "nginx: falta una llave" 1 nginx_roto '$d'
prueba "nginx: sobra una llave" 1 nginx_roto '$a }'
# El simulador de cortafuegos rechaza lo que iptables no aceptaría.
source "$GB_RAIZ/paquetes/seguridad/_comun.sh"
reglas() { printf '%s\n' '*filter' ':INPUT DROP [0:0]' "$1" COMMIT > "$TMPDIR/reglas"; leer_reglas "$TMPDIR/reglas"; }
prueba "cortafuegos: --dport exige -p" 1 reglas '-A INPUT --dport 22 -j ACCEPT'
prueba "cortafuegos: --dports exige multiport" 1 reglas '-A INPUT -p tcp --dports 80,443 -j ACCEPT'
prueba "cortafuegos: --ctstate exige conntrack" 1 reglas '-A INPUT --ctstate NEW -j ACCEPT'
prueba "cortafuegos: opción desconocida" 1 reglas '-A INPUT ! -s 10.0.0.1 -j ACCEPT'
prueba "cortafuegos: falta -j" 1 reglas '-A INPUT -p tcp --dport 22'
reglas '-A INPUT -p tcp -s 10.0.0.0/23 --dport 8000:8010 -j ACCEPT'
prueba "cortafuegos: red y rango dentro" 0 conexion eth0 tcp 10.0.1.9 8005 NEW
prueba "cortafuegos: red fuera" 1 conexion eth0 tcp 10.0.2.9 8005 NEW
prueba "cortafuegos: puerto fuera" 1 conexion eth0 tcp 10.0.1.9 8011 NEW
# Dentro de la partida, ssh-keygen sin -f no llega a ejecutarse.
prueba "ssh-keygen exige -f" 1 bash -c 'eval "$(sed -n "/^ssh-keygen()/,/^}/p" "$GB_RAIZ/lib/shell.rc")"; ssh-keygen -t ed25519'
if command -v visudo > /dev/null; then
  prueba "sudoers: la solución tiene sintaxis válida" 0 bash -c 'echo "ana ALL=(root) NOPASSWD: /usr/bin/systemctl restart nginx" | visudo -cf -'
fi
terminar_partida
HOME=$HOME_REAL

# --- Tus misiones ---
source "$GB_RAIZ/juegos/mias.sh"
prueba "mías: identificador peligroso" 2 mia_nueva ../fuera
prueba "mías: crear" 0 mia_nueva gatos
prueba "mías: no sobrescribe" 1 mia_nueva gatos
prueba "mías: la plantilla funciona" 0 mia_probar gatos
prueba "mías: no deja carpeta" 0 test -z "$GB_TMP"
sed 's/^comprobar() {/comprobar() {\n  return 0/' "$DIR_MIAS/gatos.sh" > "$TMPDIR/regalada.sh"
prueba "mías: detecta la que ya está resuelta" 1 mia_probar "$TMPDIR/regalada.sh"
sed "s/^SOLUCION=.*/SOLUCION='true'/" "$DIR_MIAS/gatos.sh" > "$TMPDIR/imposible.sh"
prueba "mías: detecta la solución que no sirve" 1 mia_probar "$TMPDIR/imposible.sh"
sed '/^LECCION/d; /^NOMBRE/d' "$DIR_MIAS/gatos.sh" > "$TMPDIR/incompleta.sh"
prueba "mías: detecta la incompleta" 1 mia_probar "$TMPDIR/incompleta.sh"
echo 'if' > "$TMPDIR/rota.sh"
prueba "mías: detecta errores de sintaxis" 1 mia_probar "$TMPDIR/rota.sh"
cp "$DIR_MIAS/gatos.sh" "$TMPDIR/otra.sh"
echo "touch '$TMPDIR/ejecutada'" >> "$TMPDIR/otra.sh"
prueba "mías: instalar pide permiso" 1 mia_instalar "$TMPDIR/otra.sh" < <(echo)
prueba "mías: sin permiso no se instala" 1 test -e "$DIR_MIAS/otra.sh"
prueba "mías: instalar" 0 mia_instalar "$TMPDIR/otra.sh" < <(echo s)
prueba "mías: la lista muestra el título" 0 test "$(jugar_mias < <(echo 0) | grep -c 'Los gatos')" = 2
prueba "mías: instalar y listar no la ejecutan" 1 test -e "$TMPDIR/ejecutada"

# --- Explicación de comandos ---
declare -A CASOS=(
  ["${SOLUCIONES[1]}"]='grep cut sort | >'
  ["${SOLUCIONES[4]}"]='find xargs rm |'
  ["${SOLUCIONES[7]}"]='ln find test rm'
  ["${T_SOLUCIONES[3]}"]='if echo'
  ["${I_SOLUCIONES[4]}"]='echo > >>'
  ['git add . && git commit -m "x"; git add y']='git add git commit'
  ['docker run -d alpine sh; docker ps -a | grep x']='docker run docker ps grep |')
CASOS["${SOLUCIONES[22]}"]='cat mktemp exit export trap chmod >'
for i in "${!CASOS[@]}"; do
  extraer_comandos "$i"
  prueba "comandos de «${i%%$'\n'*}»: ${COMANDOS_VISTOS[*]}" 0 test "${COMANDOS_VISTOS[*]}" = "${CASOS[$i]}"
done
con_lista() { [[ $(explicar_comandos "$1") == *'Comandos que te servirán'* ]]; }
for i in "${SOLUCIONES[@]:1}" "${T_SOLUCIONES[@]:1}" "${I_SOLUCIONES[@]:1}"; do prueba "explica: ${i%%$'\n'*}" 0 con_lista "$i"; done
for ((i = 1; i < ${#RETOS[@]}; i += 2)); do prueba "explica: ${RETOS[i]}" 0 con_lista "${RETOS[i]}"; done
for GB_ARCHIVO in "${D_ARCHIVOS[@]:1}" "$DIR_MIAS/gatos.sh"; do
  prueba "explica: $GB_ARCHIVO" 0 test "$(cargar_mision "$GB_ARCHIVO"; listar_comandos_mision | grep -c 'te servirán')" = 1
done
for i in aventura aventura2 aventura3; do
  prueba "$i: todos los comandos de cada capítulo tienen explicación" 0 bash -c '
    source "$GB_RAIZ/lib/comun.sh"; source "$GB_RAIZ/juegos/'"$i"'.sh"
    ((${#COMANDOS_CAP[@]} == TOTAL_CAPITULOS + 1)) || exit 1
    for c in "${COMANDOS_CAP[@]:1}"; do
      extraer_comandos "$c"; vistos=" ${COMANDOS_VISTOS[*]} "
      for w in ${c//[;|]/ }; do [[ $vistos == *" $w "* ]] || { echo "falta $w"; exit 1; }; done
    done'
done
prueba "examen: sin lista de comandos" 0 test -z "$(GB_EXAMEN=1 explicar_comandos 'grep x y')"
prueba "quiz: explica lo mencionado" 0 test "$(explicar_mencionados '¿Qué hace grep -v?' | grep -c grep)" = 1
prueba "diccionario: busca" 0 test "$(ver_comandos xyzzy | grep -c 'No hay nada')" = 1

# --- Reto del día y repaso de fallos ---
source "$GB_RAIZ/juegos/reto.sh"
todos_los_dias() { local d; for ((d = 20900; d < 20900 + $2 / $3; d++)); do del_dia "$d" "$2" "$3"; echo "${#ELEGIDOS[@]}:${ELEGIDOS[*]}"; done; }
prueba "reto: es igual para todos" 0 test "$(del_dia 20809 130 3; echo "${ELEGIDOS[*]}")" = "$(RANDOM=5; del_dia 20809 130 3; echo "${ELEGIDOS[*]}")"
prueba "reto: cambia cada día" 0 test "$(del_dia 20809 130 3; echo "${ELEGIDOS[*]}")" != "$(del_dia 20810 130 3; echo "${ELEGIDOS[*]}")"
prueba "reto: siempre salen 2" 0 test "$(todos_los_dias x 40 2 | cut -d: -f1 | sort -u)" = 2
guardar reto.ultimo 20809; guardar reto.puntos 74; guardar reto.serie 101101
prueba "reto: texto para compartir" 0 test "$(texto_para_compartir | sed -n 1,2p)" = "BashGames · Reto 1 (2026-12-22)
$BLOQUE_NO$BLOQUE_SI$BLOQUE_SI $BLOQUE_NO$BLOQUE_SI  74/100"
prueba "reto: uno al día" 0 grep -q 'Ya has jugado' <(GB_HOY=20809 jugar_reto_del_dia)
anotar_fallo q.4 1
prueba "fallos: acertar sin haber fallado no cuenta" 0 test "$(leer_punto fallos.superados)" = 0
for i in 1 2 3 4 5; do anotar_fallo q.4 0; done; anotar_fallo q.9 0; anotar_fallo r.2 0
buscar_fallos
prueba "fallos: primero lo más fallado" 0 test "${FALLOS_Q[*]}/${FALLOS_R[*]}" = '4 9/2'
SIN_FALLOS=1 anotar_fallo q.9 1
for i in 1 2 3; do anotar_fallo q.4 1; done
buscar_fallos
prueba "fallos: se superan acertando" 0 test "${FALLOS_Q[*]} $(leer_punto fallos.superados)" = '9 1'
anotar_fallo q.9 1; anotar_fallo r.2 1; guardar fallos.superados 0

# --- Duelo ---
source "$GB_RAIZ/juegos/duelo.sh"
prueba "duelo: abandonar" 1 jugar_duelo < <(printf 'Ana\nLuis\n\nq\n')
prueba "duelo: abandonado no cuenta" 0 test "$(leer_punto duelo)" = 0
RETOS_ANTES=("${RETOS[@]}")
RETOS=('uno' 'echo 1' 'uno' 'echo 1' 'uno' 'echo 1' 'uno' 'echo 1')
SEGUNDOS_POR_RETO=2
# Ana acierta siempre; Luis falla una vez y agota su tiempo en la última ronda.
duelo_guion() {
  printf 'Ana\nLuis\n'
  printf '\necho 1\n\necho 2\necho 1\n'
  printf '\necho 1\n\necho 1\n\necho 1\n\necho 1\n'
  printf '\n'; sleep 3; printf '\necho 1\n'
}
prueba "duelo: completo" 0 jugar_duelo < <(duelo_guion)
cp "$TMPDIR/salida" "$TMPDIR/duelo"
prueba "duelo: gana quien más puntos tiene" 0 grep -q '¡Gana Ana!' "$TMPDIR/duelo"
prueba "duelo: cuenta" 0 test "$(leer_punto duelo)" = 1
RETOS=("${RETOS_ANTES[@]}")

# --- Simulacro de avería ---
source "$GB_RAIZ/juegos/averia.sh"
export GB_JUEGO=averia
prueba "averías: textos completos" 0 test "${#A_NOMBRES[@]} ${#A_PISTAS_A[@]} ${#A_SOLUCIONES[@]} ${#A_LECCIONES[@]}" = '10 10 10 10'
MAL_AVERIA=('' 'printf "#!/usr/bin/env bash\necho listo\n" > tienda/bin/cobrar; chmod +x tienda/bin/cobrar' 'ln -sfn versiones/v1 tienda/actual'
  'sed -i s/80800/9090/ tienda/config/tienda.conf' 'sed -i /\;/d tienda/datos/productos.csv' 'echo "echo hecho" > tienda/arrancar.sh'
  'rm tienda/tienda.pid' 'truncate -s 3M tienda/registros/depuracion.log' 'echo exit > tienda/bin/cobrar' 'tar -xzf tienda/copias/2026-12-14.tar.gz -C tienda')
for ((n = 1; n <= TOTAL_AVERIAS; n++)); do
  export GB_MISION=$n
  crear_partida
  (cd "$GB_DIR" && preparar_averia "$n")
  date +%s > "$GB_ESTADO/empezo"
  prueba "avería $n: no arranca" 1 en_juego 'tienda/arrancar.sh'
  prueba "avería $n: el registro dice por qué" 0 en_juego 'tail -n 1 tienda/registros/tienda.log | grep -q ERROR'
  prueba "avería $n: sin resolver" 1 accion comprobar
  en_juego "${MAL_AVERIA[n]}" > /dev/null 2>&1
  prueba "avería $n: mal resuelta" 1 accion comprobar
  prueba "avería $n: reiniciar" 0 accion reiniciar
  prueba "avería $n: tras reiniciar" 1 accion comprobar
  en_juego "${A_SOLUCIONES[n]}" > /dev/null 2>&1
  sleep 0.1
  prueba "avería $n: arranca" 0 en_juego 'tienda/arrancar.sh'
  prueba "avería $n: resuelta" 10 accion comprobar
  prueba "avería $n: 100 puntos" 0 test "$(leer_estado resultado)" = 100
done
echo $(($(date +%s) - 185)) > "$GB_ESTADO/empezo"
accion pista > /dev/null
prueba "avería: 3 minutos y una pista" 0 test "$(puntos_averia)" = 65
echo $(($(date +%s) - 601)) > "$GB_ESTADO/empezo"
prueba "avería: sin tiempo termina" 10 accion comprobar
prueba "avería: la lista de comandos es la misma siempre" 0 test "$(accion comandos | grep -c .)" -ge 9
terminar_partida
rm -rf "$GB_DATOS"
for ((n = 1; n <= 8; n++)); do guardar "averia.$n" 50; done
elegir_averia
prueba "averías: primero la que falta" 0 test "$GB_MISION" = 9
guardar averia.9 50; guardar averia.ultima 4
for i in {1..30}; do elegir_averia; echo "$GB_MISION"; done > "$TMPDIR/averias"
prueba "averías: no repite la última" 1 grep -qx 4 "$TMPDIR/averias"
rm -rf "$GB_DATOS"

# --- Chuleta, logros y sesión diaria ---
source "$GB_RAIZ/juegos/averia.sh"
source "$GB_RAIZ/juegos/extras.sh"
rm -rf "$GB_DATOS"
prueba "chuleta vacía" 0 test "$(apuntes | wc -c)" -eq 0
guardar mision.4 100; guardar taller.2 60; guardar git.4 100; guardar permisos.2 100
prueba "chuleta: solo lo resuelto" 0 test "$(apuntes | tr -cd '\0' | wc -c)" -eq 4
ver_chuleta XARGS > "$TMPDIR/chuleta"
prueba "chuleta: filtra por palabra" 0 test "$(grep -c 'Idea clave' "$TMPDIR/chuleta")" = 1
calcular_logros
prueba "logros: solo el primero" 0 test "${CUMPLIDOS[*]}" = '1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0'
prueba "logros: se anuncian" 0 test "$(anunciar_logros | grep -c desbloqueado)" = 1
prueba "logros: solo una vez" 0 test "$(anunciar_logros | grep -c desbloqueado)" = 0
for ((i = 1; i <= TOTAL_MISIONES; i++)); do guardar "mision.$i" 100; done
for ((i = 1; i <= TOTAL_TALLER; i++)); do guardar "taller.$i" 100; done
for ((i = 0; i < 20; i++)); do guardar "repaso.$i.caja" 3; done
for ((i = 1; i <= TOTAL_INICIO; i++)); do guardar "inicio.$i" 100; done
for ((i = 1; i <= 12; i++)); do guardar "git.$i" 100; guardar "permisos.$i" 100; guardar "sistemas.$i" 100; guardar "docker.$i" 100; guardar "seguridad.$i" 100; done
guardar historia 1; guardar certificado 1
guardar aventura2 1; guardar duelo 1; guardar autor 1; guardar examen 70; guardar quiz 100; guardar contrarreloj 700; guardar aventura 1; guardar racha.max 7
guardar averia 80; for ((i = 1; i <= 9; i++)); do guardar "averia.$i" 80; done
guardar aventura3 1; guardar reto.hechos 7; guardar fallos.superados 10
calcular_logros
prueba "logros: todos" 0 test "${CUMPLIDOS[*]}" = '1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1 1'
prueba "logros: uno por condición" 0 test "${#LOGROS[@]}" = "${#CUMPLIDOS[@]}"
prueba "diario: abandonar no cuenta" 1 jugar_diario < <(echo q)
prueba "diario: no se marca" 0 test "$(leer_punto diario.ultimo)" = 0

# --- Modo historia ---
source "$GB_RAIZ/juegos/historia.sh"
rm -rf "$GB_DATOS"
prueba "historia: 8 capítulos con texto y pasos" 0 test "${#H_TITULOS[@]} ${#H_TEXTOS[@]} ${#H_PASOS[@]}" = '9 9 9'
for paso in $(printf '%s ' "${H_PASOS[@]}"); do prueba "historia: existe $paso" 0 test -n "$(nombre_paso "$paso")"; done
capitulo_actual
prueba "historia: empieza en el primer paso" 0 test "$H_CAPITULO $H_PROXIMO" = '1 inicio:1'
for ((i = 1; i <= 7; i++)); do guardar "inicio.$i" 80; done
capitulo_actual
prueba "historia: se desbloquea el capítulo 2" 0 test "$H_CAPITULO $H_PROXIMO" = '2 inicio:8'
prueba "historia: no deja saltar capítulos" 0 test "$(jugar_historia < <(printf '5\n0\n') | grep -c 'no válida')" = 1
for paso in $(printf '%s ' "${H_PASOS[@]}"); do
  case $paso in misiones:*) guardar "mision.${paso#*:}" 60 ;; aventura:1) guardar aventura 1 ;; aventura:2) guardar aventura2 1 ;; examen) ;; *) guardar "${paso/:/.}" 60 ;; esac
done
guardar examen 49
capitulo_actual
prueba "historia: falta aprobar el examen" 0 test "$H_CAPITULO $H_PROXIMO" = '8 examen'
guardar examen 50
prueba "historia: final" 0 test "$(jugar_historia < <(echo 0) | grep -c 'Te la has ganado')" = 1
prueba "historia: queda terminada" 0 test "$(leer_punto historia)" = 1
rm -rf "$GB_DATOS"
DOCKER_OK=0
for paso in ${H_PASOS[7]}; do case $paso in misiones:*) guardar "mision.${paso#*:}" 60 ;; aventura:2) guardar aventura2 1 ;; docker:*) ;; *) guardar "${paso/:/.}" 60 ;; esac; done
contar_capitulo 7
prueba "historia: sin Docker se saltan sus pasos" 0 test "$H_HECHOS $H_TOTAL $H_PROXIMO" = '4 4 '

# --- Certificado ---
export XDG_DATA_HOME=$TMPDIR/xdg-cert
mkdir -p "$XDG_DATA_HOME/bashgames" "$TMPDIR/cert"
cert() { (cd "$TMPDIR/cert" && bash "$GB_RAIZ/bashgames.sh" certificado "$@"); }
echo 'examen 49' > "$XDG_DATA_HOME/bashgames/puntos"
prueba "certificado: exige aprobar" 1 cert Ana
echo 'examen 92' > "$XDG_DATA_HOME/bashgames/puntos"
prueba "certificado: exige un nombre" 1 cert < <(echo)
prueba "certificado: se crea" 0 cert 'Ana <b>&' López
prueba "certificado: escapa el nombre" 0 grep -qF 'Ana &lt;b&gt;&amp; López' "$TMPDIR/cert/certificado-bashgames.html"
prueba "certificado: lleva la nota" 0 grep -qF '92/100' "$TMPDIR/cert/certificado-bashgames.html"
prueba "certificado: se puede repetir" 0 cert Ana
echo 'algo mío' > "$TMPDIR/cert/certificado-bashgames.html"
prueba "certificado: no pisa otro archivo" 1 cert Ana
prueba "certificado: el otro archivo sigue igual" 0 grep -qx 'algo mío' "$TMPDIR/cert/certificado-bashgames.html"
unset XDG_DATA_HOME

# --- Puntuación y programa principal ---
rm -rf "$GB_DATOS"
guardar_max quiz 50; guardar_max mision.1 80; guardar_max quiz 30
prueba "conserva el récord" 0 test "$(leer_punto quiz)" = 50
guardar_max quiz 70
prueba "mejora el récord" 0 test "$(leer_punto quiz) $(leer_punto mision.1)" = '70 80'
echo 'aventura $(touch /tmp/no)' >> "$GB_DATOS/puntos"
prueba "ignora valores corruptos" 0 test "$(leer_punto aventura)" = 0
# El programa guarda en XDG_DATA_HOME: así las pruebas no tocan tu progreso.
export XDG_DATA_HOME=$TMPDIR/programa
prueba "--help" 0 bash "$GB_RAIZ/bashgames.sh" --help
prueba "juego desconocido" 2 bash "$GB_RAIZ/bashgames.sh" ajedrez
prueba "chuleta" 0 bash "$GB_RAIZ/bashgames.sh" chuleta
prueba "paso inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root inicio 11
prueba "taller inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root taller 9
prueba "puntos" 0 bash "$GB_RAIZ/bashgames.sh" puntos
prueba "misión inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root misiones 99
if (( EUID == 0 )); then prueba "rechaza root" 1 bash "$GB_RAIZ/bashgames.sh" aventura; fi

prueba "permisos inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root permisos 9
prueba "seguridad inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root seguridad 9
prueba "sistemas inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root sistemas 13
prueba "aventura inexistente" 2 bash "$GB_RAIZ/bashgames.sh" --permitir-root aventura 4
prueba "ajustes: cambia el tema" 0 bash "$GB_RAIZ/bashgames.sh" ajustes < <(printf '2\n0\n')
prueba "ajustes: lo guarda" 0 grep -qx "ajuste.tema 1" "$XDG_DATA_HOME/bashgames/puntos"
# Ascensos: se cargan las funciones del programa sin abrir el menú.
eval "$(sed -n "/^RANGOS=/,/^# La cabecera del inicio/p" "$GB_RAIZ/bashgames.sh")"
calcular_rango() { PUNTOS_TOTALES=$TOTAL_PRUEBA DESDE=300 RANGO=Explorador; if ((TOTAL_PRUEBA < 300)); then DESDE=0 RANGO=Aprendiz; fi; }
TOTAL_PRUEBA=100; guardar rango.visto 0; registrar_rango
prueba "ascenso: nada si no cambia el rango" 0 test -z "$(anunciar_ascenso)"
TOTAL_PRUEBA=300; anunciar_ascenso > "$TMPDIR/ascenso"
prueba "ascenso: se anuncia" 0 grep -q '¡Ascenso! Explorador' "$TMPDIR/ascenso"
prueba "ascenso: solo una vez" 0 test -z "$(anunciar_ascenso)"
prueba "ascenso: una frase por rango" 0 test "${#ELOGIOS[@]}" = "${#RANGOS[@]}"
prueba "menú: abre y sale" 0 bash "$GB_RAIZ/bashgames.sh" < <(echo 0)

# Progreso del nombre anterior (gamebash): se copia una vez y no se toca.
export XDG_DATA_HOME=$TMPDIR/xdg
mkdir -p "$XDG_DATA_HOME/gamebash"
echo 'quiz 80' > "$XDG_DATA_HOME/gamebash/puntos"
prueba "copia el progreso de gamebash" 0 bash "$GB_RAIZ/bashgames.sh" puntos
prueba "el progreso está en los dos sitios" 0 cmp "$XDG_DATA_HOME"/{gamebash,bashgames}/puntos
echo 'quiz 90' > "$XDG_DATA_HOME/bashgames/puntos"
bash "$GB_RAIZ/bashgames.sh" puntos > /dev/null
prueba "no se copia dos veces" 0 grep -qx 'quiz 90' "$XDG_DATA_HOME/bashgames/puntos"

echo "Pruebas: $ok correctas, $ko fallidas"
(( ko == 0 ))
