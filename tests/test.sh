#!/usr/bin/env bash
# Pruebas de gamebash: bash tests/test.sh
# shellcheck disable=SC2016,SC1091,SC2034

GB_RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
TMPDIR=$(mktemp -d)
GB_DATOS=$TMPDIR/datos
GB_TMP=''
export GB_RAIZ GB_DATOS TMPDIR
source "$GB_RAIZ/lib/comun.sh"
trap 'terminar_partida; rm -rf "$TMPDIR"' EXIT

ok=0 ko=0
prueba() { # prueba DESCRIPCIÓN CÓDIGO_ESPERADO COMANDO...
  local desc=$1 quiero=$2 cod
  shift 2
  "$@" > "$TMPDIR/salida" 2>&1
  cod=$?
  if (( cod == quiero )); then ok=$((ok + 1)); else
    ko=$((ko + 1))
    echo "FALLO: $desc (código $cod, esperado $quiero)"
    sed 's/^/    /' "$TMPDIR/salida"
  fi
}
accion() { bash "$GB_RAIZ/lib/accion.sh" "$@"; }
en_juego() { (cd "$GB_DIR" && bash -c "$1"); }

for f in "$GB_RAIZ"/{gamebash.sh,lib/*,juegos/*.sh,tests/*.sh}; do prueba "sintaxis de $f" 0 bash -n "$f"; done

# --- Misiones: sin resolver falla, con la solución pasa ---
source "$GB_RAIZ/juegos/misiones.sh"
SOL=(''
  "grep -E '\" 5[0-9]{2} ' acceso.log | cut -d' ' -f1 | sort -u > ips.txt"
  "awk -F, 'NR>1 {t[\$1]+=\$3*\$4} END {for (r in t) print r, t[r]}' ventas.csv > totales.txt"
  "sed -e '/^\\[servidor\\]/,/^\\[/ s/^puerto=.*/puerto=9090/' -e '/^#/d' config.ini > n && mv n config.ini"
  "find datos -type f -name '*.tmp' -size +10k -print0 | xargs -0 rm"
  'sort historial.txt | uniq -c | sort -rn | head -3 > top3.txt'
  "find web -type d -exec chmod 755 {} +; find web -type f ! -name '*.sh' -exec chmod 644 {} +; find web -name '*.sh' -exec chmod 750 {} +"
  'ln -sfn versiones/v2 actual; find enlaces -type l ! -exec test -e {} \; -exec rm {} \;'
  'kill -9 $(sed 1d "$GB_ESTADO/procesos"); sleep 0.3'
  "tar -czf copia.tar.gz --exclude=node_modules --exclude='*.log' proyecto"
  "printf '%s\n' '#!/bin/bash' '[ \$# -eq 0 ] && exit 2' 'find \"\$1\" -type f -name \"*.txt\" | wc -l' > contar.sh; chmod +x contar.sh")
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
  "printf '%s\n' '#!/bin/bash' '[ \$# -eq 0 ] && exit 2' 'echo 3' > contar.sh; chmod +x contar.sh")
export GB_JUEGO=misiones GB_MISION
for ((GB_MISION = 1; GB_MISION <= TOTAL_MISIONES; GB_MISION++)); do
  crear_partida
  (cd "$GB_DIR" && "preparar_$GB_MISION")
  prueba "misión $GB_MISION sin resolver" 1 accion comprobar
  en_juego "${MAL[GB_MISION]}" > /dev/null 2>&1
  prueba "misión $GB_MISION mal resuelta" 1 accion comprobar
  prueba "misión $GB_MISION reiniciar" 0 accion reiniciar
  prueba "misión $GB_MISION tras reiniciar" 1 accion comprobar
  en_juego "${SOL[GB_MISION]}"
  prueba "misión $GB_MISION resuelta" 10 accion comprobar
  prueba "misión $GB_MISION da 100 puntos" 0 test "$(leer_estado resultado)" = 100
  mapfile -t pids < <(cat "$GB_ESTADO/procesos" 2> /dev/null)
  dir=$GB_TMP
  terminar_partida
  sleep 0.1
  prueba "misión $GB_MISION borra su carpeta" 1 test -e "$dir"
  for pid in "${pids[@]}"; do prueba "misión $GB_MISION sin proceso $pid" 1 vivo "$pid"; done
done

# --- Pistas ---
GB_MISION=1
crear_partida
accion pista > /dev/null; accion pista > /dev/null; accion pista > /dev/null
prueba "dos pistas dejan 60 puntos" 0 test "$(puntos_con_pistas)" = 60

# --- Quiz ---
source "$GB_RAIZ/juegos/quiz.sh"
prueba "quiz: 30 preguntas de 6 elementos" 0 test "${#PREGUNTAS[@]}" = 180
for ((i = 0; i < ${#PREGUNTAS[@]}; i += 6)); do
  distintas=$(printf '%s\n' "${PREGUNTAS[@]:i + 1:4}" | sort -u | grep -c .)
  prueba "quiz: opciones de «${PREGUNTAS[i]}»" 0 test "$distintas" = 4
  prueba "quiz: enunciado y explicación $i" 0 test -n "${PREGUNTAS[i]}" -a -n "${PREGUNTAS[i + 5]}"
done
prueba "quiz: partida completa" 0 jugar_quiz < <(yes a | head -10)
cp "$TMPDIR/salida" "$TMPDIR/quiz"
prueba "quiz: muestra el resultado" 0 grep -q 'Resultado: ' "$TMPDIR/quiz"

# --- Contrarreloj ---
source "$GB_RAIZ/juegos/contrarreloj.sh"
crear_partida
(cd "$GB_DIR" && preparar_contrarreloj)
ESPERADO=(3 'ana luis nginx eva' 1155 '10:03 ERROR disco db1 10:04 INFO login web1 10:05 ERROR red web2'
  'alquiler 700 comida 310 luz 80 internet 40 agua 25' 'azul negro rojo verde' rojo 3
  'ROJO AZUL VERDE ROJO NEGRO AZUL ROJO' 'web1 web2 db1 web1 web2 db1 web3 web1' 'ana eva'
  '10:01 INFO inicio web1 10:03 ERROR disco db1 10:04 INFO login web1 10:05 ERROR red web2 10:07 ERROR memoria web3 10:08 INFO fin web1')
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
  'ps -ww -o args= -p "$(cat "$GB_ESTADO/procesos")" | sed "s/.*--canal=//"')
for c in 1 2 3 4 5; do
  prueba "capítulo $c: clave falsa" 1 accion resolver nada
  clave=$(en_juego "${PISTA_REAL[c]}")
  if (( c == 5 )); then
    prueba "capítulo 5: fantasma vivo" 1 accion resolver "$clave"
    kill "$(< "$GB_ESTADO/procesos")"; sleep 0.3
    prueba "capítulo 5: clave falsa y fantasma muerto" 1 accion resolver nada
    pid=$(< "$GB_ESTADO/procesos")
    prueba "capítulo 5: el fantasma resucita" 0 vivo "$pid"
    kill "$pid"; sleep 0.3
    prueba "capítulo 5: resuelto" 10 accion resolver "$clave"
  else
    prueba "capítulo $c: resuelto" 0 accion resolver "$clave"
  fi
done
prueba "aventura: 500 puntos" 0 test "$(leer_estado resultado)" = 500

# --- Puntuación y programa principal ---
rm -rf "$GB_DATOS"
guardar_max quiz 50; guardar_max mision.1 80; guardar_max quiz 30
prueba "conserva el récord" 0 test "$(leer_punto quiz)" = 50
guardar_max quiz 70
prueba "mejora el récord" 0 test "$(leer_punto quiz) $(leer_punto mision.1)" = '70 80'
echo 'aventura $(touch /tmp/no)' >> "$GB_DATOS/puntos"
prueba "ignora valores corruptos" 0 test "$(leer_punto aventura)" = 0
prueba "--help" 0 bash "$GB_RAIZ/gamebash.sh" --help
prueba "juego desconocido" 2 bash "$GB_RAIZ/gamebash.sh" ajedrez
prueba "misión inexistente" 2 bash "$GB_RAIZ/gamebash.sh" --permitir-root misiones 99
if (( EUID == 0 )); then prueba "rechaza root" 1 bash "$GB_RAIZ/gamebash.sh" aventura; fi

echo "Pruebas: $ok correctas, $ko fallidas"
(( ko == 0 ))
