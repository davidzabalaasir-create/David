# shellcheck shell=bash disable=SC2016
# Taller: scripts con un error clásico que hay que arreglar. Se valida lo que
# hace el script, no cómo se ha corregido.

TOTAL_TALLER=8
T_NOMBRES=('' 'Espacios traicioneros' 'La suma que siempre da 0' '¿10 es menor que 9?'
  'El archivo que se esfuma' 'Todo va bien (mentira)' 'El 8 maldito' 'La línea perdida' 'Muerte súbita')
T_ARCHIVOS=('' respaldar.sh sumar.sh mayor.sh ordenar.sh copiar.sh siguiente.sh citar.sh contar.sh)

T_TEXTOS=(''
'respaldar.sh DIRECTORIO debe añadir .bak al nombre de cada archivo del
directorio, pero falla si algún nombre (o el directorio) tiene espacios.
Prueba: ./respaldar.sh "mis datos"'
'sumar.sh ARCHIVO debe imprimir la suma de los números del archivo (uno por
línea), pero siempre imprime 0.
Prueba: ./sumar.sh numeros.txt'
'mayor.sh A B debe imprimir el mayor de dos números enteros, pero a veces se
equivoca.
Prueba: ./mayor.sh 10 9'
'ordenar.sh ARCHIVO debe dejar el propio archivo ordenado alfabéticamente, pero
lo deja vacío.
Prueba: ./ordenar.sh nombres.txt   (reiniciar recupera el archivo)'
'copiar.sh ORIGEN DESTINO debe imprimir "Copia terminada" solo si la copia sale
bien. Si falla, no debe decirlo y debe terminar con un código distinto de 0.
Prueba: ./copiar.sh no_existe destino; echo $?'
'siguiente.sh MINUTO debe imprimir el minuto siguiente, sin ceros delante
(05 da 6), pero con 08 y 09 da error.
Prueba: ./siguiente.sh 08'
'citar.sh ARCHIVO debe imprimir cada línea precedida de "> ", sin alterarla.
Pero pierde la última línea si no acaba en salto, y se come los espacios iniciales.
Prueba: ./citar.sh cita.txt'
'contar.sh PATRÓN ARCHIVO debe imprimir "Coincidencias: N" y terminar con código
0, pero si no hay ninguna muere sin decir nada. "set -e" debe seguir en el script.
Prueba: ./contar.sh zzz nombres.txt')

T_ROTOS=(''
'#!/bin/bash
for f in $(ls $1); do
  mv $1/$f $1/$f.bak
done'
'#!/bin/bash
total=0
cat "$1" | while read -r n; do
  total=$((total + n))
done
echo "$total"'
'#!/bin/bash
if [[ $1 > $2 ]]; then
  echo "$1"
else
  echo "$2"
fi'
'#!/bin/bash
sort "$1" > "$1"'
'#!/bin/bash
cp "$1" "$2" 2> /dev/null
echo "Copia terminada"'
'#!/bin/bash
echo $(($1 + 1))'
'#!/bin/bash
while read -r linea; do
  echo "> $linea"
done < "$1"'
'#!/bin/bash
set -e
n=$(grep -c "$1" "$2")
echo "Coincidencias: $n"')

T_SOLUCIONES=(''
'#!/bin/bash
for f in "$1"/*; do
  mv "$f" "$f.bak"
done'
'#!/bin/bash
total=0
while read -r n; do
  total=$((total + n))
done < "$1"
echo "$total"'
'#!/bin/bash
if (($1 > $2)); then
  echo "$1"
else
  echo "$2"
fi'
'#!/bin/bash
sort -o "$1" "$1"'
'#!/bin/bash
cp "$1" "$2" 2> /dev/null || exit 1
echo "Copia terminada"'
'#!/bin/bash
echo $((10#$1 + 1))'
'#!/bin/bash
while IFS= read -r linea || [[ -n $linea ]]; do
  printf "> %s\n" "$linea"
done < "$1"'
'#!/bin/bash
set -e
n=$(grep -c "$1" "$2" || true)
echo "Coincidencias: $n"')

T_PISTAS_A=(''
  'Sin comillas, el shell parte el valor de una variable por los espacios.'
  '¿En qué proceso se ejecuta un while que está detrás de una tubería?'
  'Dentro de [[ ]], > compara textos: "10" va antes que "9".'
  '¿Quién abre primero el archivo: sort o el shell que hace la redirección?'
  'Un script termina con el código de su último comando, y aquí es echo.'
  'Un número que empieza por 0 se interpreta en base 8, y en octal no existe el 8.'
  'read devuelve error si la línea no acaba en salto, aunque sí la haya leído.'
  'grep devuelve 1 si no encuentra nada, y set -e detiene el script ante ese fallo.')
T_PISTAS_B=(''
  'Recorre "$1"/* en vez de la salida de ls, y entrecomilla "$f".'
  'Quita cat y la tubería: pon < "$1" después de done.'
  'Usa (( )), o bien -gt dentro de [[ ]].'
  'sort -o ARCHIVO ARCHIVO lee todo antes de escribir.'
  'Añade || exit 1 justo después de la copia.'
  '10#$1 obliga a leer el número en base 10.'
  'while IFS= read -r linea || [[ -n $linea ]]; do ...'
  'Añade || true dentro del $( ), después de grep.')
T_LECCIONES=(''
  'No recorras la salida de ls: usa un patrón (*) y entrecomilla siempre las variables.'
  'Cada parte de una tubería corre en un subshell, y sus variables se pierden al terminar.'
  'Para números, (( )) o -lt y -gt. Los signos < y > de [[ ]] son para textos.'
  'El shell vacía el destino de > antes de lanzar el comando: nunca leas y escribas el mismo archivo.'
  'Comprueba cada paso que pueda fallar. Un script que oculta errores es peor que uno que se para.'
  'Cuidado con horas, minutos y fechas: 08 y 09 rompen la aritmética de Bash.'
  'La forma segura de leer líneas: while IFS= read -r linea || [[ -n $linea ]].'
  'Con set -e, trata a propósito los comandos cuyo "fallo" es normal, como grep o diff.')

preparar_taller() {
  local f=${T_ARCHIVOS[$1]}
  printf '%s\n' "${T_ROTOS[$1]}" > "$f"
  chmod +x "$f"
  case $1 in
    1) mkdir 'mis datos' && touch 'mis datos/uno dos.txt' 'mis datos/tres.txt' ;;
    2) printf '%s\n' 10 20 12 > numeros.txt ;;
    4 | 8) printf '%s\n' luis ana eva > nombres.txt ;;
    7) printf 'primera\n    con sangría\núltima' > cita.txt ;;
  esac
}

# probar DESCRIPCIÓN SALIDA_ESPERADA CÓDIGO_ESPERADO ARGUMENTOS...
probar() {
  local desc=$1 quiero=$2 codigo=$3 salida real
  shift 3
  salida=$(timeout 5 "./${T_ARCHIVOS[GB_MISION]}" "$@" 2> /dev/null < /dev/null)
  real=$?
  if [[ $salida != "$quiero" ]]; then mal "$desc: no imprime lo esperado."; return 1; fi
  if ((real != codigo)); then mal "$desc: termina con código $real en vez de $codigo."; return 1; fi
}

comprobar_taller() {
  local d="$GB_ESTADO/prue ba" f=${T_ARCHIVOS[GB_MISION]}
  [[ -f $f && -x $f ]] || { mal "No encuentro $f, o no es ejecutable."; return 1; }
  chmod -R u+rwx "$d" 2> /dev/null
  rm -rf "$d"
  mkdir "$d"
  case $GB_MISION in
    1)
      touch "$d/a b.txt" "$d/c.txt" "$d/d  e"
      probar 'Con espacios' '' 0 "$d" || return 1
      [[ $(cd "$d" && printf '%s|' *) == 'a b.txt.bak|c.txt.bak|d  e.bak|' ]] ||
        { mal "Los archivos no han quedado con los nombres esperados."; return 1; }
      ;;
    2)
      printf '%s\n' 5 7 100 > "$d/n"
      probar 'Suma de 5, 7 y 100' 112 0 "$d/n" || return 1
      echo 3 > "$d/n"
      probar 'Un solo número' 3 0 "$d/n" || return 1
      ;;
    3)
      probar 'mayor de 10 y 9' 10 0 10 9 && probar 'mayor de 9 y 100' 100 0 9 100 &&
        probar 'mayor de 3 y 2' 3 0 3 2 && probar 'mayor de -5 y -20' -5 0 -5 -20 || return 1
      ;;
    4)
      printf '%s\n' c a b a > "$d/x y"
      timeout 5 "./$f" "$d/x y" > /dev/null 2>&1 < /dev/null
      [[ $(cat "$d/x y") == $'a\na\nb\nc' ]] || { mal "El archivo no ha quedado ordenado y completo."; return 1; }
      ;;
    5)
      echo hola > "$d/o"
      probar 'Copia correcta' 'Copia terminada' 0 "$d/o" "$d/z" || return 1
      [[ $(cat "$d/z" 2> /dev/null) == hola ]] || { mal "La copia no se ha hecho."; return 1; }
      if [[ -n $(timeout 5 "./$f" "$d/nada" "$d/w" 2> /dev/null < /dev/null) ]]; then
        mal "Si la copia falla, no debe imprimir nada por la salida normal."
        return 1
      fi
      if timeout 5 "./$f" "$d/nada" "$d/w" > /dev/null 2>&1 < /dev/null; then
        mal "Si la copia falla, el código no puede ser 0."
        return 1
      fi
      ;;
    6)
      probar 'Con 08' 9 0 08 && probar 'Con 09' 10 0 09 && probar 'Con 05' 6 0 05 &&
        probar 'Con 10' 11 0 10 && probar 'Con 0' 1 0 0 || return 1
      ;;
    7)
      printf '  dos espacios\na\\tb\n\nfin' > "$d/t"
      probar 'Con espacios, línea vacía y sin salto final' $'>   dos espacios\n> a\\tb\n> \n> fin' 0 "$d/t" || return 1
      printf 'una\n' > "$d/t"
      probar 'Con salto final' '> una' 0 "$d/t" || return 1
      ;;
    8)
      printf '%s\n' ana eva ana > "$d/t"
      grep -qE '^[^#]*set -[a-z]*e' "$f" || { mal '"set -e" debe seguir en el script.'; return 1; }
      probar 'Con 2 coincidencias' 'Coincidencias: 2' 0 ana "$d/t" &&
        probar 'Sin coincidencias' 'Coincidencias: 0' 0 zzz "$d/t" || return 1
      ;;
  esac
}

accion_mision() {
  titulo "Taller $GB_MISION: ${T_NOMBRES[GB_MISION]}"
  printf '%s\n\n%sEl script:%s\n' "${T_TEXTOS[GB_MISION]}" "$NEGRITA" "$FIN"
  sed 's/^/    /' "${T_ARCHIVOS[GB_MISION]}" 2> /dev/null
  echo
  accion_comandos
  aviso "Edítalo con nano o vim. Órdenes: mision · comandos · pista · comprobar · reiniciar · abandonar"
}
accion_comandos() { explicar_comandos "${T_SOLUCIONES[GB_MISION]}"; }
accion_pista() { dar_pista "${T_PISTAS_A[GB_MISION]}" "${T_PISTAS_B[GB_MISION]}"; }
accion_comprobar() {
  comprobar_taller || return 1
  puntos_con_pistas > "$GB_ESTADO/resultado"
  return 10
}
accion_reiniciar() {
  chmod -R u+rwx . 2> /dev/null
  find . -mindepth 1 -delete
  preparar_taller "$GB_MISION"
  bien "Script original restaurado."
}

jugar_arreglo() {
  local p
  export GB_MISION=$1
  crear_partida
  (cd "$GB_DIR" && preparar_taller "$1") || return 1
  abrir_shell taller
  p=$(leer_estado resultado)
  terminar_partida
  ((p > 0)) || { aviso "Script sin arreglar."; return 1; }
  completar_nivel "taller.$1" "$p"
  bien "¡Script arreglado! +$p puntos  $(estrellas "$p")"
  printf '\n'
  mostrar_apunte "${T_NOMBRES[$1]}" "${T_SOLUCIONES[$1]}" "${T_LECCIONES[$1]}"
}

jugar_taller() {
  elegir_nivel Taller taller "$TOTAL_TALLER" T_NOMBRES jugar_arreglo "${1:-}"
}
