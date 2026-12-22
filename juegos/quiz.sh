# shellcheck shell=bash disable=SC2016
# Quiz. Cada pregunta ocupa 6 elementos: enunciado, respuesta correcta,
# tres incorrectas y explicación. Las opciones se barajan al mostrarlas.

PREGUNTAS=(
'¿Qué hace "set -o pipefail"?' 'La tubería falla si falla cualquiera de sus comandos' 'Detiene el script ante cualquier error' 'Oculta los errores de la tubería' 'Ejecuta la tubería en segundo plano' 'Sin pipefail, el código de salida es solo el del último comando.'
'¿Qué redirección envía stdout y stderr a salida.log?' 'cmd > salida.log 2>&1' 'cmd 2>&1 > salida.log' 'cmd 1>&2 > salida.log' 'cmd < salida.log 2>&1' 'El orden importa: primero se redirige stdout y luego stderr se copia de él.'
'¿Qué imprime awk con $NF?' 'El último campo de la línea' 'El número de campos' 'El número de línea' 'El nombre del archivo' 'NF es la cantidad de campos; $NF es el campo en esa posición.'
'En awk, ¿qué es NR?' 'El número de registro (línea) actual' 'El número de campos' 'El separador de registros' 'El número de archivos leídos' 'NR sigue contando entre archivos; FNR vuelve a 1 en cada uno.'
'¿Qué hace sed -n "5,10p" f?' 'Muestra solo las líneas 5 a 10' 'Borra las líneas 5 a 10' 'Muestra todo y repite las líneas 5 a 10' 'Numera las líneas 5 a 10' '-n quita la salida automática y p imprime el rango.'
'¿Qué señal NO puede capturar ni ignorar un proceso?' 'SIGKILL' 'SIGTERM' 'SIGINT' 'SIGHUP' 'SIGKILL (9) y SIGSTOP las aplica directamente el kernel.'
'¿Qué señal envía kill si no indicas ninguna?' 'SIGTERM' 'SIGKILL' 'SIGINT' 'SIGQUIT' 'SIGTERM (15) permite al proceso cerrar ordenadamente.'
'¿Qué representa $? en Bash?' 'El código de salida del último comando' 'El PID del shell' 'El número de argumentos' 'El último argumento usado' 'Vale 0 si fue bien. $$ es el PID y $# el número de argumentos.'
'¿Qué contiene $! en Bash?' 'El PID del último proceso en segundo plano' 'El último código de error' 'El PID del shell' 'El último comando del historial' 'Útil para hacer wait o kill de ese proceso.'
'¿Qué diferencia hay entre "$@" y "$*"?' '"$@" conserva cada argumento por separado' '"$*" conserva cada argumento por separado' 'Ninguna' '"$@" excluye el primer argumento' '"$*" une todo en una sola cadena.'
'¿Por qué usar find -print0 | xargs -0?' 'Para soportar nombres con espacios o saltos de línea' 'Para que vaya más rápido' 'Para limitar la profundidad a 0' 'Para ignorar archivos vacíos' 'Separa con el byte NUL, el único que no puede aparecer en una ruta (junto a / en un nombre).'
'¿Qué busca find . -mtime -7?' 'Lo modificado hace menos de 7 días' 'Lo modificado hace más de 7 días' 'Lo modificado hace exactamente 7 días' 'Lo creado hace 7 minutos' '-7 es menos de, +7 es más de y 7 es exactamente.'
'¿Qué hace find . -exec cmd {} + frente a \;?' 'Pasa muchos archivos en cada ejecución' 'Ejecuta cmd una vez por archivo' 'Ejecuta en paralelo' 'Pide confirmación' 'Con \; se lanza un proceso por archivo; con + se agrupan.'
'¿Qué permisos son 640?' 'rw-r-----' 'rwxr-----' 'rw-rw----' 'rw-r--r--' '6 = rw para el dueño, 4 = r para el grupo, 0 = nada para otros.'
'¿Qué efecto tiene el sticky bit en /tmp?' 'Solo el dueño puede borrar sus archivos' 'Los archivos no se pueden ejecutar' 'Los archivos se borran al reiniciar' 'Los archivos heredan el grupo' 'También pueden el dueño del directorio y root. Se ve como una t final.'
'¿Qué hace el bit setgid en un directorio?' 'Los archivos nuevos heredan su grupo' 'Los archivos nuevos heredan su dueño' 'Impide borrar archivos' 'Permite entrar solo al grupo' 'Muy usado en carpetas compartidas: chmod g+s dir.'
'Con umask 027, ¿qué permisos tiene un archivo nuevo normal?' '640' '750' '027' '644' 'Se parte de 666 y se quitan los bits de la máscara.'
'¿Qué permiso hace falta para entrar (cd) en un directorio?' 'x' 'r' 'w' 'rw' 'r permite listar los nombres; x permite atravesarlo.'
'¿Qué pasa con un enlace duro si borras el archivo original?' 'El contenido sigue accesible' 'Queda roto' 'Se borra también' 'Pasa a ser simbólico' 'Ambos nombres apuntan al mismo inodo.'
'¿Qué coincide con la regex ^$?' 'Las líneas vacías' 'Todas las líneas' 'Las líneas con un $' 'Las líneas con espacios' '^ es el inicio y $ el final, sin nada en medio.'
'¿Qué hace grep -v?' 'Muestra las líneas que NO coinciden' 'Muestra la versión' 'Distingue mayúsculas' 'Muestra solo la parte que coincide' '-o muestra solo la coincidencia e -i ignora mayúsculas.'
'¿Por qué se pone sort antes de uniq?' 'uniq solo detecta repetidas consecutivas' 'uniq exige entrada numérica' 'Para que uniq vaya más rápido' 'uniq invierte el orden' 'Si no están juntas, las repetidas no se eliminan.'
'¿Qué hace sort -t: -k3 -n?' 'Ordena por el tercer campo, como número, separando por :' 'Muestra 3 líneas por cada :' 'Ordena por los 3 primeros caracteres' 'Ordena el tercer archivo' 'Útil con /etc/passwd para ordenar por UID.'
'¿Qué hace nohup cmd &?' 'cmd sigue aunque cierres la terminal' 'cmd corre con prioridad baja' 'cmd se ejecuta al reiniciar' 'cmd no puede recibir señales' 'nohup ignora SIGHUP. Para la prioridad está nice.'
'¿Qué hace <(cmd) en Bash?' 'Ofrece la salida de cmd como si fuera un archivo' 'Envía un archivo a cmd' 'Ejecuta cmd en segundo plano sin salida' 'Guarda la salida en una variable' 'Sustitución de procesos: diff <(sort a) <(sort b).'
'¿Qué vale ${ruta##*/} si ruta=/a/b/c.txt?' 'c.txt' '/a/b' 'a/b/c.txt' 'txt' '## quita por delante la coincidencia más larga, como basename.'
'¿Qué vale ${f%.txt} si f=nota.txt?' 'nota' 'nota.txt' '.txt' 'txt' '% quita un sufijo; # quita un prefijo.'
'¿Qué hace trap "rm -f $tmp" EXIT?' 'Ejecuta el borrado cuando termina el script' 'Impide que el script termine' 'Borra el archivo de inmediato' 'Borra el archivo solo si hay error' 'EXIT se dispara tanto al terminar bien como con exit.'
'¿Qué comando muestra los puertos TCP a la escucha?' 'ss -tln' 'ps -tln' 'df -h' 'ip route' '-t TCP, -l a la escucha, -n sin resolver nombres.'
'¿Qué hace tee?' 'Escribe en un archivo y también en la salida' 'Divide un archivo en partes' 'Une dos archivos' 'Mide el tiempo de un comando' 'Con -a añade al final en vez de sobrescribir.'
)
PREGUNTAS_POR_PARTIDA=10

jugar_quiz() {
  local total=$((${#PREGUNTAS[@]} / 6)) indices=() i n b resp correcta opciones puntos=0
  for ((i = 0; i < total; i++)); do indices+=("$i"); done
  barajar "${indices[@]}"
  indices=("${BARAJADO[@]:0:PREGUNTAS_POR_PARTIDA}")

  titulo "Quiz de comandos"
  echo "$PREGUNTAS_POR_PARTIDA preguntas, 10 puntos cada una. Escribe q para salir."
  n=0
  for i in "${indices[@]}"; do
    b=$((i * 6))
    n=$((n + 1))
    correcta=${PREGUNTAS[b + 1]}
    barajar "${PREGUNTAS[@]:b + 1:4}"
    opciones=("${BARAJADO[@]}")
    printf '\n%s%d. %s%s\n' "$NEGRITA" "$n" "${PREGUNTAS[b]}" "$FIN"
    printf '  a) %s\n  b) %s\n  c) %s\n  d) %s\n' "${opciones[@]}"
    while true; do
      read -r -p 'Respuesta (a-d): ' resp || { echo; return 0; }
      case ${resp,,} in
        a) resp=0 ;; b) resp=1 ;; c) resp=2 ;; d) resp=3 ;;
        q) aviso "Quiz abandonado."; return 0 ;;
        *) mal "Escribe a, b, c o d."; continue ;;
      esac
      break
    done
    if [[ ${opciones[resp]} == "$correcta" ]]; then
      bien "¡Correcto!"
      puntos=$((puntos + 10))
    else
      mal "Era: $correcta"
    fi
    printf '  %s\n' "${PREGUNTAS[b + 5]}"
  done
  titulo "Resultado: $puntos/100"
  if (( puntos > $(leer_punto quiz) )); then bien "¡Nuevo récord!"; fi
  guardar_max quiz "$puntos"
}
