# shellcheck shell=bash
# Misiones. Cada una tiene preparar_N (crea los datos), comprobar_N (valida el
# resultado, no el comando), TEXTO y dos pistas.

TOTAL_MISIONES=10
NOMBRES=(''
  'Errores en el log (grep y regex)'
  'Caja registradora (awk)'
  'Cirugía de configuración (sed)'
  'Limpieza selectiva (find y xargs)'
  'Los más repetidos (sort y uniq)'
  'Permisos en orden (chmod)'
  'Cambio de versión (enlaces simbólicos)'
  'Cazador de mineros (procesos y señales)'
  'Copia de seguridad (tar)'
  'Tu propio script (bash)')

TEXTOS=(''
'acceso.log tiene peticiones web. Guarda en ips.txt las IP que recibieron un
error 5xx (500-599), una por línea y sin repetir.
Cuidado: "500" también aparece en rutas y tamaños.'
'ventas.csv tiene las columnas: region,producto,unidades,precio (con cabecera).
Guarda en totales.txt una línea por región: "region total", donde total es la
suma de unidades x precio. El orden da igual.'
'En config.ini:
  - cambia el puerto a 9090 SOLO en la sección [servidor]
  - borra las líneas que empiezan por #
Lo demás debe quedar igual.'
'Dentro de datos/, borra los archivos .tmp de más de 10 KiB.
No toques los .tmp pequeños ni ningún otro archivo. Hay nombres con espacios.'
'historial.txt tiene un comando por línea. Guarda en top3.txt los 3 más usados,
de más a menos, con el formato "veces comando".'
'Dentro de web/, deja estos permisos exactos:
  - directorios: 755
  - archivos: 644
  - excepto los .sh: 750'
'  - Haz que el enlace "actual" apunte a versiones/v2 (ruta relativa).
  - En enlaces/, borra solo los enlaces rotos.
No borres ninguna versión.'
'Hay varios procesos minero.sh consumiendo recursos: termínalos todos.
guardian.sh es legítimo y debe seguir vivo. Algún minero se resiste a morir.
Si te equivocas, usa "reiniciar".'
'Crea copia.tar.gz con la carpeta proyecto/, pero sin la carpeta node_modules
ni los archivos .log.'
'Escribe un script ejecutable contar.sh que:
  - reciba un directorio e imprima cuántos archivos .txt contiene, incluidas
    las subcarpetas (solo el número; los directorios no cuentan)
  - sin argumentos, termine con código de salida 2
Puedes probarlo con muestras/. Editores: nano, vim o cat > contar.sh')

PISTAS_A=(''
  'El código de estado va justo después de las comillas de cierre: " 5xx'
  "awk -F, separa por comas, y un array asociativo acumula: t[\$1] += ..."
  'sed puede limitar una orden a un rango: /inicio/,/fin/ s/a/b/'
  'find filtra por nombre (-name) y tamaño (-size +10k).'
  'uniq -c cuenta repeticiones, pero solo si están juntas: ordena antes.'
  'find -type d y find -type f te dejan tratar cada caso por separado.'
  'ln -sfn reemplaza un enlace a un directorio sin entrar en él.'
  'pgrep -f minero.sh te da los PID. kill envía TERM, que un proceso puede ignorar.'
  'tar tiene la opción --exclude, que puedes repetir.'
  "\$# es el número de argumentos; find -type f -name '*.txt' busca los archivos.")

PISTAS_B=(''
  "grep -E '\" 5[0-9]{2} ' acceso.log | cut -d' ' -f1 | sort -u"
  "awk -F, 'NR>1 {t[\$1]+=\$3*\$4} END {for (r in t) print r, t[r]}' ventas.csv"
  "sed -i -e '/^\\[servidor\\]/,/^\\[/ s/^puerto=.*/puerto=9090/' -e '/^#/d' config.ini"
  "find datos -type f -name '*.tmp' -size +10k -print0 | xargs -0 rm"
  "sort | uniq -c | sort -rn | head -3  (los espacios iniciales no importan)"
  "find web -type f ! -name '*.sh' -exec chmod 644 {} +   (y así con los demás)"
  "find enlaces -type l ! -exec test -e {} \\; -print   muestra los rotos"
  'kill -9 (KILL) no se puede ignorar: pkill -9 -f minero.sh'
  "tar -czf copia.tar.gz --exclude=node_modules --exclude='*.log' proyecto"
  "[ \$# -eq 0 ] && exit 2; find \"\$1\" -type f -name '*.txt' | wc -l   (y chmod +x)")

# --- Preparación (en la carpeta de la partida) ---

preparar_1() {
  local i cod ips=()
  for i in {1..12}; do ips+=("10.0.$((RANDOM % 200)).$((i * 7))"); done
  for i in {0..149}; do
    # Las 5 primeras IP reciben errores 5xx; el resto, solo señuelos.
    if (( i % 12 < 5 && i % 5 == 0 )); then cod=50$((i % 4)); else cod=$((i % 3 ? 200 : 404)); fi
    printf '%s - - [22/Dec/2026:10:%02d:%02d +0000] "GET /item/%d HTTP/1.1" %d %d\n' \
      "${ips[i % 12]}" $((i / 60)) $((i % 60)) $((500 + i % 7)) "$cod" $((i % 4 ? 1200 + i : 500 + i % 90))
  done > acceso.log
  awk '$9 >= 500 && $9 <= 599 {print $1}' acceso.log | sort -u > "$GB_ESTADO/esperado"
}
preparar_2() {
  local i regiones=(norte sur este oeste) prod=(raton teclado monitor cable)
  { echo 'region,producto,unidades,precio'
    for i in {0..59}; do
      echo "${regiones[i % 4]},${prod[RANDOM % 4]},$((RANDOM % 9 + 1)),$((RANDOM % 90 + 10))"
    done; } > ventas.csv
  awk -F, 'NR > 1 {t[$1] += $3 * $4} END {for (r in t) print r, t[r]}' ventas.csv | sort > "$GB_ESTADO/esperado"
}
preparar_3() {
  printf '%s\n' '# Configuración general' '[cache]' 'puerto=8080' 'activo=si' '' \
    '[servidor]' '# puerto público' 'host=localhost' 'puerto=8080' 'color=#ff0000' '' \
    '[panel]' 'puerto=8080' '# fin' > config.ini
  printf '%s\n' '[cache]' 'puerto=8080' 'activo=si' '' \
    '[servidor]' 'host=localhost' 'puerto=9090' 'color=#ff0000' '' \
    '[panel]' 'puerto=8080' > "$GB_ESTADO/esperado"
}
preparar_4() {
  local d
  for d in datos 'datos/informes 2026' datos/cache/viejo; do
    mkdir -p "$d"
    head -c 20480 /dev/zero > "$d/grande.tmp"
    head -c 30720 /dev/zero > "$d/copia de trabajo.tmp"
    head -c 2048 /dev/zero > "$d/chico.tmp"
    head -c 20480 /dev/zero > "$d/informe final.dat"
  done
  find datos -type f ! -name 'grande.tmp' ! -name 'copia de trabajo.tmp' | sort > "$GB_ESTADO/esperado"
}
preparar_5() {
  local i j n cmds
  barajar git ls cd vim grep docker ssh
  cmds=("${BARAJADO[@]}")
  local lineas=()
  for i in "${!cmds[@]}"; do
    n=$((40 - i * 5))
    for ((j = 0; j < n; j++)); do lineas+=("${cmds[i]}"); done
  done
  barajar "${lineas[@]}"
  printf '%s\n' "${BARAJADO[@]}" > historial.txt
  printf '%s\n' "40 ${cmds[0]}" "35 ${cmds[1]}" "30 ${cmds[2]}" > "$GB_ESTADO/esperado"
}
preparar_6() {
  mkdir -p web/css 'web/mis fotos' web/bin
  touch web/index.html web/css/estilo.css 'web/mis fotos/playa 1.jpg' web/bin/desplegar.sh web/limpiar.sh
  chmod 777 web/index.html web/css/estilo.css
  chmod 600 'web/mis fotos/playa 1.jpg' web/bin/desplegar.sh
  chmod 644 web/limpiar.sh
  chmod 700 web/css web/bin
  chmod 777 web 'web/mis fotos'
  find web | sort > "$GB_ESTADO/esperado"
}
preparar_7() {
  mkdir -p versiones/v1 versiones/v2 enlaces
  echo 1 > versiones/v1/VERSION
  echo 2 > versiones/v2/VERSION
  ln -s versiones/v1 actual
  ln -s ../versiones/v1/VERSION enlaces/uno
  ln -s ../versiones/v2/VERSION enlaces/dos
  ln -s ../versiones/v0/VERSION enlaces/cero
  ln -s /no/existe enlaces/perdido
}
preparar_8() {
  mkdir bin
  printf '%s\n' 'while :; do sleep 1; done' > bin/guardian.sh
  printf '%s\n' '[ "$1" = duro ] && trap "" TERM' 'while :; do sleep 1; done' > bin/minero.sh
  lanzar "$GB_DIR/bin/guardian.sh"
  lanzar "$GB_DIR/bin/minero.sh" a
  lanzar "$GB_DIR/bin/minero.sh" b
  lanzar "$GB_DIR/bin/minero.sh" duro
}
preparar_9() {
  mkdir -p proyecto/src proyecto/node_modules/lib proyecto/docs
  echo 'print("hola")' > proyecto/src/main.py
  echo 'log' | tee proyecto/debug.log > proyecto/src/error.log
  echo 'x' > proyecto/node_modules/lib/index.js
  echo 'Manual' > proyecto/docs/manual.txt
  echo 'Leer' > proyecto/README
  printf '%s\n' proyecto/README proyecto/docs/manual.txt proyecto/src/main.py > "$GB_ESTADO/esperado"
}
preparar_10() {
  mkdir -p 'muestras/sub carpeta' muestras/falso.txt
  touch muestras/a.txt 'muestras/b c.txt' 'muestras/sub carpeta/d.txt' muestras/e.md muestras/ftxt
}

# --- Comprobación: explica el primer fallo y devuelve 1 ---

fallo() { mal "$1"; return 1; }
existe() { [[ -f $1 ]] || fallo "No encuentro el archivo $1."; }
# Quita espacios sobrantes y líneas vacías.
normal() { awk 'NF {$1 = $1; print}' "$1"; }

comprobar_1() {
  existe ips.txt || return 1
  [[ $(normal ips.txt | sort) == "$(< "$GB_ESTADO/esperado")" ]] ||
    fallo "ips.txt no es correcto: sobran, faltan o se repiten IP."
}
comprobar_2() {
  existe totales.txt || return 1
  [[ $(normal totales.txt | sort) == "$(< "$GB_ESTADO/esperado")" ]] || fallo "Los totales no cuadran."
}
comprobar_3() {
  existe config.ini || return 1
  cmp -s config.ini "$GB_ESTADO/esperado" || fallo "config.ini todavía no está como se pide."
}
comprobar_4() {
  local ahora
  ahora=$(find datos -type f 2> /dev/null | sort)
  [[ $ahora == "$(< "$GB_ESTADO/esperado")" ]] && return 0
  if [[ -n $(comm -13 <(printf '%s\n' "$ahora") "$GB_ESTADO/esperado") ]]; then
    fallo 'Has borrado algo que debía quedarse. Usa "reiniciar".'
  else
    fallo "Aún quedan .tmp grandes."
  fi
}
comprobar_5() {
  existe top3.txt || return 1
  [[ $(normal top3.txt) == "$(< "$GB_ESTADO/esperado")" ]] || fallo "top3.txt no es correcto (revisa orden y formato)."
}
comprobar_6() {
  local f quiero
  [[ $(find web 2> /dev/null | sort) == "$(< "$GB_ESTADO/esperado")" ]] ||
    { fallo 'Faltan o sobran archivos en web/. Usa "reiniciar".'; return 1; }
  while IFS= read -r f; do
    if [[ -d $f ]]; then quiero=755; elif [[ $f == *.sh ]]; then quiero=750; else quiero=644; fi
    [[ $(modo "$f") == "$quiero" ]] || { fallo "$f tiene $(modo "$f") y debería tener $quiero."; return 1; }
  done < "$GB_ESTADO/esperado"
}
comprobar_7() {
  local destino
  destino=$(readlink actual)
  destino=${destino#./}
  [[ ${destino%/} == versiones/v2 ]] || { fallo '"actual" no apunta a versiones/v2.'; return 1; }
  [[ -f versiones/v1/VERSION && -f versiones/v2/VERSION ]] || { fallo 'Falta una versión. Usa "reiniciar".'; return 1; }
  [[ ! -L enlaces/cero && ! -L enlaces/perdido ]] || { fallo "Quedan enlaces rotos."; return 1; }
  [[ -L enlaces/uno && -L enlaces/dos ]] || fallo 'Has borrado un enlace bueno. Usa "reiniciar".'
}
comprobar_8() {
  local pids n=0 i
  mapfile -t pids < "$GB_ESTADO/procesos"
  vivo "${pids[0]}" || { fallo 'guardian.sh ha muerto. Usa "reiniciar".'; return 1; }
  for i in 1 2 3; do if vivo "${pids[i]}"; then n=$((n + 1)); fi; done
  (( n == 0 )) || fallo "Mineros vivos: $n."
}
comprobar_9() {
  local lista
  existe copia.tar.gz || return 1
  gzip -t copia.tar.gz 2> /dev/null || { fallo "copia.tar.gz no está comprimido con gzip."; return 1; }
  lista=$(tar -tzf copia.tar.gz 2> /dev/null) || { fallo "No puedo leer copia.tar.gz."; return 1; }
  [[ $lista != *node_modules* ]] || { fallo "La copia incluye node_modules."; return 1; }
  [[ $(printf '%s\n' "$lista" | sed 's|^\./||' | grep -v '/$' | LC_ALL=C sort) == "$(< "$GB_ESTADO/esperado")" ]] ||
    fallo "El contenido no es el pedido (¿sobran .log o faltan archivos?)."
}
comprobar_10() {
  local d=$GB_ESTADO/prueba salida codigo
  existe contar.sh || return 1
  [[ -x contar.sh ]] || { fallo "contar.sh no es ejecutable."; return 1; }
  timeout 5 ./contar.sh > /dev/null 2>&1 < /dev/null
  codigo=$?
  (( codigo == 2 )) || { fallo "Sin argumentos devuelve $codigo en vez de 2."; return 1; }
  # Se prueba con una carpeta distinta para que no valga un número fijo.
  rm -rf "$d"
  mkdir -p "$d/con espacios/x" "$d/dir.txt" "$d/vacio"
  touch "$d/1.txt" "$d/con espacios/2 2.txt" "$d/con espacios/x/3.txt" "$d/.4.txt" "$d/dir.txt/5.txt" "$d/no.md"
  salida=$(timeout 5 ./contar.sh "$d/con espacios" 2> /dev/null < /dev/null)
  [[ ${salida//[[:space:]]/} == 2 ]] || { fallo "En una carpeta con 2 archivos .txt imprime: '$salida'."; return 1; }
  salida=$(timeout 5 ./contar.sh "$d" 2> /dev/null < /dev/null)
  [[ ${salida//[[:space:]]/} == 5 ]] || { fallo "En una carpeta con 5 archivos .txt imprime: '$salida'."; return 1; }
  salida=$(timeout 5 ./contar.sh "$d/vacio" 2> /dev/null < /dev/null)
  [[ ${salida//[[:space:]]/} == 0 ]] || fallo "En una carpeta vacía imprime: '$salida'."
}

# --- Órdenes de la partida ---

accion_mision() {
  titulo "Misión $GB_MISION: ${NOMBRES[GB_MISION]}"
  printf '%s\n\n' "${TEXTOS[GB_MISION]}"
  aviso "Órdenes: mision · pista · comprobar · reiniciar · abandonar"
}
accion_pista() { dar_pista "${PISTAS_A[GB_MISION]}" "${PISTAS_B[GB_MISION]}"; }
accion_comprobar() {
  "comprobar_$GB_MISION" || return 1
  puntos_con_pistas > "$GB_ESTADO/resultado"
  return 10
}
accion_reiniciar() {
  matar_procesos
  chmod -R u+rwx . 2> /dev/null
  find . -mindepth 1 -delete
  "preparar_$GB_MISION"
  bien "Nivel reiniciado."
}

# --- Menú ---

jugar_mision() {
  local p
  export GB_MISION=$1
  crear_partida
  (cd "$GB_DIR" && "preparar_$1") || return 1
  abrir_shell misiones
  p=$(leer_estado resultado)
  terminar_partida
  (( p > 0 )) || { aviso "Misión sin completar."; return 1; }
  guardar_max "mision.$1" "$p"
  bien "¡Misión $1 completada! +$p puntos"
}

jugar_misiones() {
  local n p op siguiente=${1:-}
  if [[ -n $siguiente ]]; then
    [[ $siguiente =~ ^[1-9][0-9]?$ ]] && (( siguiente <= TOTAL_MISIONES )) ||
      { mal "La misión debe ser un número del 1 al $TOTAL_MISIONES."; return 2; }
    jugar_mision "$siguiente"
    return
  fi
  while true; do
    titulo "Misiones"
    siguiente=''
    for ((n = 1; n <= TOTAL_MISIONES; n++)); do
      p=$(leer_punto "mision.$n")
      if (( p > 0 )); then
        printf '%s%2d) %s [%d]%s\n' "$VERDE" "$n" "${NOMBRES[n]}" "$p" "$FIN"
      else
        printf '%2d) %s\n' "$n" "${NOMBRES[n]}"
        siguiente=${siguiente:-$n}
      fi
    done
    echo ' 0) Volver'
    read -r -p "Elige${siguiente:+ [Enter = $siguiente]}: " op || { echo; return 0; }
    op=${op:-${siguiente:-0}}
    if [[ $op == 0 ]]; then return 0; fi
    if [[ $op =~ ^[1-9][0-9]?$ ]] && (( op <= TOTAL_MISIONES )); then
      jugar_mision "$op"
    else
      mal "Opción no válida."
    fi
  done
}
