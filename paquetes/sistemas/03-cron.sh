# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='A su hora (cron)'
TEXTO='Cada línea de un crontab dice cuándo y qué ejecutar:
    minuto  hora  día-del-mes  mes  día-de-la-semana  comando
Un * es "todos", */5 "cada 5", 1-5 "del 1 al 5" y 1,15 "el 1 y el 15".

Escribe tareas.cron con estas tres tareas:
  - /opt/copia.sh     todos los días a las 2:30
  - /opt/revisa.sh    cada 15 minutos, de lunes a viernes
  - /opt/informe.sh   el día 1 de cada mes a las 8:00'
COMANDOS=('nano tareas.cron|escribe el archivo (o vim, el que prefieras)' '*/15|en cron, cada 15' '1-5|en cron, de lunes a viernes (0 y 7 son domingo)' 'cat|muestra el archivo para repasarlo')
PISTAS=('El primer campo son los MINUTOS. Las 2:30 se escriben 30 2.'
  '30 2 * * * /opt/copia.sh   ·   */15 * * * 1-5 /opt/revisa.sh   ·   0 8 1 * * /opt/informe.sh')
SOLUCION="cat > tareas.cron << 'FIN'
30 2 * * * /opt/copia.sh
*/15 * * * 1-5 /opt/revisa.sh
0 8 1 * * /opt/informe.sh
FIN"
LECCION='crontab -e edita el tuyo y crontab -l lo muestra. Cron usa un PATH mínimo: pon siempre rutas completas.'

preparar() { :; }
# campo TEXTO MÍNIMO MÁXIMO: los valores que cubre, para aceptar cualquier forma equivalente.
campo() {
  local t=${1,,} min=$2 max=$3 parte paso a b i n=0 dias=(sun mon tue wed thu fri sat) partes salida=()
  for i in "${dias[@]}"; do t=${t//$i/$n}; n=$((n + 1)); done
  IFS=, read -r -a partes <<< "$t"
  for parte in "${partes[@]}"; do
    paso=1
    if [[ $parte == */* ]]; then paso=${parte#*/} parte=${parte%/*}; fi
    case $parte in
      '*') a=$min b=$max ;;
      *-*) a=${parte%-*} b=${parte#*-} ;;
      *) a=$parte b=$parte ;;
    esac
    [[ $a$b$paso =~ ^[0-9]+$ ]] && ((10#$paso > 0 && 10#$b <= max + 1)) || { echo mal; return; }
    for ((i = 10#$a; i <= 10#$b; i += 10#$paso)); do salida+=("$((max == 6 && i == 7 ? 0 : i))"); done
  done
  printf '%s\n' "${salida[@]}" | sort -nu | tr '\n' ' '
}
cuando() { campo "$1" 0 59; echo -n '|'; campo "$2" 0 23; echo -n '|'; campo "$3" 1 31; echo -n '|'; campo "$4" 1 12; echo -n '|'; campo "$5" 0 6; }
comprobar() {
  local tarea guion quiero suyo
  existe tareas.cron || return 1
  [[ $(limpio tareas.cron | grep -c .) == 3 ]] || { mal 'tareas.cron debe tener 3 tareas.'; return 1; }
  for tarea in 'copia 30 2 * * *' 'revisa */15 * * * 1-5' 'informe 0 8 1 * *'; do
    guion=/opt/${tarea%% *}.sh
    read -r -a suyo < <(limpio tareas.cron | awk -v g="$guion" '$6 == g && NF == 6')
    ((${#suyo[@]} == 6)) || { mal "No encuentro una línea correcta para $guion."; return 1; }
    read -r -a quiero <<< "${tarea#* }"
    [[ $(cuando "${suyo[@]:0:5}") == "$(cuando "${quiero[@]}")" ]] || { mal "$guion no se ejecuta cuando se pide."; return 1; }
  done
}
