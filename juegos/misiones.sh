# shellcheck shell=bash
# Misiones. Cada una tiene preparar_N (crea los datos), comprobar_N (valida el
# resultado, no el comando), texto, dos pistas, solución y lección.

TOTAL_MISIONES=16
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
  'Tu propio script (bash)'
  'Archivos corruptos (sha256sum)'
  'Cruce de datos (join)'
  'Cada cosa en su sitio (redirecciones)'
  'Renombrado masivo (bucles y expansiones)'
  'Doble o nada (duplicados por contenido)'
  'Rotación de logs (script avanzado)')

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
Puedes probarlo con muestras/. Editores: nano, vim o cat > contar.sh'
'SHA256SUMS guarda las huellas originales de los archivos de datos/, y algunos
se han corrompido. Guarda en corruptos.txt sus rutas (datos/...), una por línea.'
'empleados.txt tiene "id nombre" y salarios.txt "id salario", ambos desordenados.
Guarda en nomina.txt una línea "nombre salario" por cada id que esté en LOS DOS.
El orden da igual.'
'Ejecuta programa.sh (con bash) y guarda por separado:
  - su salida estándar en salida.txt
  - su salida de error en errores.txt
  - su código de salida en codigo.txt'
'En fotos/, renombra los archivos:
  - la extensión .JPEG pasa a ser .jpg
  - los espacios pasan a ser guiones bajos (_), en todos los archivos
Ejemplo: "dia uno.JPEG" pasa a "dia_uno.jpg". No pierdas ninguno.'
'En fotos/ hay archivos con el mismo contenido y distinto nombre. Deja
exactamente una copia de cada contenido (da igual cuál).
Cuidado: tener el mismo tamaño no significa ser iguales.'
'Escribe un script ejecutable rotar.sh que reciba la ruta de un log y:
  - pase log.2 a log.3, log.1 a log.2 y log a log.1 (los que existan)
  - deje log creado y vacío; nunca debe haber más de 3 copias antiguas
  - si el log no existe, termine con código 1
Puedes probarlo con app.log. La ruta puede tener espacios.')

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
  "\$# es el número de argumentos; find -type f -name '*.txt' busca los archivos."
  'sha256sum -c compara cada archivo con su huella.'
  'join une dos archivos por una columna, pero ambos deben estar ordenados por ella.'
  '> redirige la salida estándar (1) y 2> la de error. $? guarda el código.'
  "En un bucle for, \${f%.JPEG} quita el final y \${f// /_} sustituye los espacios."
  'Dos archivos iguales tienen la misma huella: sha256sum y ordena.'
  'Mueve de atrás hacia delante: primero .2 a .3, luego .1 a .2...')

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
  "[ \$# -eq 0 ] && exit 2; find \"\$1\" -type f -name '*.txt' | wc -l   (y chmod +x)"
  "LC_ALL=C sha256sum -c SHA256SUMS 2>/dev/null | grep FAILED   (falta quitar el final)"
  'join <(sort empleados.txt) <(sort salarios.txt)   (y quédate con las columnas 2 y 3)'
  'bash programa.sh > salida.txt 2> errores.txt; y justo después, echo $?'
  "for f in fotos/*; do n=\${f// /_}; ... mv \"\$f\" \"\$n\"; done   (evita mover un archivo sobre sí mismo)"
  "awk 'visto[\$1]++' sobre la salida de sha256sum deja solo las copias sobrantes"
  "for i in 2 1; do [ -e \"\$1.\$i\" ] && mv \"\$1.\$i\" \"\$1.\$((i + 1))\"; done")

# Una solución por misión: se muestra al completarla y la usan las pruebas.
SOLUCIONES=(''
  "grep -E '\" 5[0-9]{2} ' acceso.log | cut -d' ' -f1 | sort -u > ips.txt"
  "awk -F, 'NR>1 {t[\$1]+=\$3*\$4} END {for (r in t) print r, t[r]}' ventas.csv > totales.txt"
  "sed -i -e '/^\\[servidor\\]/,/^\\[/ s/^puerto=.*/puerto=9090/' -e '/^#/d' config.ini"
  "find datos -type f -name '*.tmp' -size +10k -print0 | xargs -0 rm"
  'sort historial.txt | uniq -c | sort -rn | head -3 > top3.txt'
  "find web -type d -exec chmod 755 {} +
find web -type f ! -name '*.sh' -exec chmod 644 {} +
find web -type f -name '*.sh' -exec chmod 750 {} +"
  'ln -sfn versiones/v2 actual
find enlaces -type l ! -exec test -e {} \; -exec rm {} \;'
  'pkill -9 -f minero.sh'
  "tar -czf copia.tar.gz --exclude=node_modules --exclude='*.log' proyecto"
  "cat > contar.sh << 'FIN'
#!/bin/bash
[ \$# -eq 0 ] && exit 2
find \"\$1\" -type f -name '*.txt' | wc -l
FIN
chmod +x contar.sh"
  "LC_ALL=C sha256sum -c SHA256SUMS 2> /dev/null | sed -n 's/: FAILED\$//p' > corruptos.txt"
  "join <(sort empleados.txt) <(sort salarios.txt) | cut -d' ' -f2,3 > nomina.txt"
  'bash programa.sh > salida.txt 2> errores.txt
echo $? > codigo.txt'
  'for f in fotos/*; do
  n=${f// /_}
  n=${n/%.JPEG/.jpg}
  [ "$f" = "$n" ] || mv "$f" "$n"
done'
  "sha256sum fotos/* | awk 'visto[\$1]++ {print substr(\$0, 67)}' | tr '\\n' '\\0' | xargs -0 rm"
  "cat > rotar.sh << 'FIN'
#!/bin/bash
[ -f \"\$1\" ] || exit 1
for i in 2 1; do
  [ -e \"\$1.\$i\" ] && mv \"\$1.\$i\" \"\$1.\$((i + 1))\"
done
mv \"\$1\" \"\$1.1\"
: > \"\$1\"
FIN
chmod +x rotar.sh")

LECCIONES=(''
  'Ancla la regex a algo que rodee al dato (aquí, las comillas): evita falsos positivos.'
  'Un array asociativo de awk agrupa y suma en una sola pasada, sin ordenar antes.'
  'Un rango /inicio/,/fin/ limita sed a una sección. Prueba siempre sin -i primero.'
  'La pareja -print0 y -0 es la forma segura de pasar nombres de archivo por una tubería.'
  'sort | uniq -c | sort -rn responde a casi cualquier "¿qué se repite más?".'
  'El bit x en un directorio permite atravesarlo: por eso lleva 755 y sus archivos 644.'
  'Cambiar un enlace permite publicar o volver atrás una versión casi al instante.'
  'Prueba siempre TERM antes que KILL: con KILL el proceso no puede guardar ni limpiar.'
  'Comprueba tus copias con tar -tzf: una copia sin verificar no es una copia.'
  'Entrecomilla siempre "$1", y usa códigos de salida para que otros scripts detecten errores.'
  'Una huella detecta cualquier cambio en un archivo, aunque conserve tamaño y fecha.'
  '<(comando) evita archivos temporales. join es el JOIN de SQL para archivos de texto.'
  '$? cambia con cada comando: guárdalo justo después del que te interesa.'
  '${var//a/b} sustituye y ${var%fin} recorta sin lanzar otros procesos. Prueba antes con echo.'
  'Compara por contenido, no por nombre ni tamaño. Lista lo que vas a borrar antes de borrarlo.'
  'Al desplazar archivos, empieza por el final o pisarás los que aún no has movido.')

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

preparar_11() {
  local i f rotos
  mkdir datos
  for i in {1..12}; do echo "registro $i $RANDOM" > "datos/lote $i.dat"; done
  sha256sum datos/* > SHA256SUMS
  barajar {1..12}
  rotos=("${BARAJADO[@]:0:3}")
  for i in "${rotos[@]}"; do
    f="datos/lote $i.dat"
    tr r R < "$f" > "$GB_ESTADO/roto" && cat "$GB_ESTADO/roto" > "$f"
    echo "$f"
  done | sort > "$GB_ESTADO/esperado"
}
preparar_12() {
  local i nombres=(ana luis eva hugo sara ivan nora leo ines raul)
  : > "$GB_ESTADO/esperado"
  for i in {0..9}; do
    if (( i != 3 )); then echo "$((i * 13 + 5)) ${nombres[i]}" >> e; fi
    if (( i != 6 )); then echo "$((i * 13 + 5)) $((1500 + i * 110))" >> s; fi
    if (( i != 3 && i != 6 )); then echo "${nombres[i]} $((1500 + i * 110))" >> "$GB_ESTADO/esperado"; fi
  done
  sort -k2 e > empleados.txt
  sort -k2,2nr s > salarios.txt
  rm e s
  sort -o "$GB_ESTADO/esperado" "$GB_ESTADO/esperado"
}
preparar_13() {
  local i cod=$((RANDOM % 90 + 3))
  : > "$GB_ESTADO/salida"
  : > "$GB_ESTADO/errores"
  for i in 1 2 3 4; do
    echo "dato $i: $RANDOM" >> "$GB_ESTADO/salida"
    echo "aviso $i: $RANDOM" >> "$GB_ESTADO/errores"
    printf 'echo "%s"\necho "%s" >&2\n' "$(tail -n 1 "$GB_ESTADO/salida")" "$(tail -n 1 "$GB_ESTADO/errores")"
  done > programa.sh
  echo "exit $cod" >> programa.sh
  echo "$cod" > "$GB_ESTADO/codigo"
}
preparar_14() {
  local f n
  mkdir fotos
  for f in 'dia uno.JPEG' 'dia dos.JPEG' playa.JPEG 'la gran cena.png' logo.png 'mi JPEG viejo.txt'; do
    echo "contenido de $f" > "fotos/$f"
    n=${f// /_}
    echo "fotos/${n/%.JPEG/.jpg}:contenido de $f"
  done | sort > "$GB_ESTADO/esperado"
}
preparar_15() {
  mkdir fotos
  echo 'paisaje A' | tee fotos/playa.jpg fotos/IMG_001.jpg > 'fotos/copia de playa.jpg'
  echo 'paisaje B' | tee fotos/monte.jpg > 'fotos/monte (1).jpg'
  echo 'paisaje C' > fotos/IMG_002.jpg
  echo 'retrato' | tee fotos/ana.jpg > fotos/perfil.jpg
  echo 'gato' > 'fotos/el gato.jpg'
  cat fotos/* | sort -u > "$GB_ESTADO/esperado"
}
preparar_16() { printf '%s\n' 'linea 1' 'linea 2' > app.log; }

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

comprobar_11() {
  existe corruptos.txt || return 1
  [[ $(normal corruptos.txt | sort) == "$(< "$GB_ESTADO/esperado")" ]] || fallo "corruptos.txt no es correcto."
}
comprobar_12() {
  existe nomina.txt || return 1
  [[ $(normal nomina.txt | sort) == "$(< "$GB_ESTADO/esperado")" ]] || fallo "nomina.txt no es correcto."
}
comprobar_13() {
  local f
  for f in salida errores; do
    existe "$f.txt" || return 1
    cmp -s "$f.txt" "$GB_ESTADO/$f" || { fallo "$f.txt no contiene lo que debería."; return 1; }
  done
  existe codigo.txt || return 1
  [[ $(normal codigo.txt) == "$(< "$GB_ESTADO/codigo")" ]] || fallo "codigo.txt no tiene el código de salida del programa."
}
comprobar_14() {
  local f
  [[ $(for f in fotos/*; do echo "$f:$(cat "$f" 2> /dev/null)"; done | sort) == "$(< "$GB_ESTADO/esperado")" ]] ||
    fallo 'Los nombres aún no son los pedidos. Si has perdido algún archivo, usa "reiniciar".'
}
comprobar_15() {
  local todo
  todo=$(cat fotos/* 2> /dev/null | sort)
  [[ $(sort -u <<< "$todo") == "$(< "$GB_ESTADO/esperado")" ]] ||
    { fallo 'Has perdido algún contenido único. Usa "reiniciar".'; return 1; }
  [[ $todo == "$(< "$GB_ESTADO/esperado")" ]] || fallo "Todavía hay duplicados."
}
comprobar_16() {
  local d=$GB_ESTADO/prueba log i
  existe rotar.sh || return 1
  [[ -x rotar.sh ]] || { fallo "rotar.sh no es ejecutable."; return 1; }
  rm -rf "$d"
  mkdir -p "$d/con espacios"
  log="$d/con espacios/mi app.log"
  timeout 5 ./rotar.sh "$log" > /dev/null 2>&1 < /dev/null
  i=$?
  (( i == 1 )) || { fallo "Si el log no existe devuelve $i en vez de 1."; return 1; }
  [[ -z $(ls -A "$d/con espacios") ]] || { fallo "Si el log no existe, no debe crear nada."; return 1; }
  for i in 1 2 3 4 5; do
    echo "vuelta $i" > "$log"
    timeout 5 ./rotar.sh "$log" > /dev/null 2>&1 < /dev/null
    [[ -f $log && ! -s $log ]] || { fallo "Tras rotar, el log debe existir y estar vacío."; return 1; }
    [[ $(cat "$log.1" 2> /dev/null) == "vuelta $i" ]] || { fallo "log.1 no tiene el contenido más reciente (rotación $i)."; return 1; }
  done
  [[ $(cat "$log.2" "$log.3" 2> /dev/null) == $'vuelta 4\nvuelta 3' ]] || { fallo "log.2 y log.3 no tienen las copias anteriores en orden."; return 1; }
  [[ $(find "$d" -type f | wc -l) -eq 4 ]] || fallo "Tras varias rotaciones debe haber solo log, log.1, log.2 y log.3."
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
  anotar_racha
  bien "¡Misión $1 completada! +$p puntos"
  printf '\n%sUna solución:%s\n' "$NEGRITA" "$FIN"
  printf '%s\n' "${SOLUCIONES[$1]}" | sed 's/^/    /'
  printf '%sIdea clave:%s %s\n' "$NEGRITA" "$FIN" "${LECCIONES[$1]}"
}

# Primera misión sin completar (vacío si no queda ninguna).
mision_pendiente() {
  local n
  for ((n = 1; n <= TOTAL_MISIONES; n++)); do
    if (( $(leer_punto "mision.$n") == 0 )); then echo "$n"; return; fi
  done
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
