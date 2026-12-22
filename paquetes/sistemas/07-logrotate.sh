# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Registros bajo control (logrotate)'
TEXTO='Sin control, los registros llenan el disco. logrotate los archiva y borra los viejos.
Su configuración es una ruta y, entre llaves, una opción por línea.

Escribe tienda.rotate para /var/log/tienda/*.log con estas opciones:
  - rotar cada día               daily
  - guardar 7 copias             rotate 7
  - comprimirlas                 compress
  - no fallar si falta alguno    missingok
  - no rotar los vacíos          notifempty'
COMANDOS=('nano tienda.rotate|escribe el archivo (o vim, el que prefieras)' '/ruta/*.log { ... }|a qué archivos afecta y sus opciones' 'cat|muestra el archivo para repasarlo')
PISTAS=('La primera línea es la ruta seguida de {, y la última, }.'
  '/var/log/tienda/*.log {  y debajo, en líneas separadas: daily, rotate 7, compress, missingok, notifempty y }')
SOLUCION="cat > tienda.rotate << 'FIN'
/var/log/tienda/*.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
}
FIN"
LECCION='Se instala en /etc/logrotate.d. Pruébalo sin riesgo con logrotate -d ARCHIVO: dice qué haría, sin hacerlo.'

preparar() { :; }
comprobar() {
  local todo o
  existe tienda.rotate || return 1
  todo=$(limpio tienda.rotate | sed 's/{/ {\n/' | awk 'NF {$1 = $1; print}')
  [[ $(tr -d '"' <<< "$todo" | tr '\n' ' ') == '/var/log/tienda/*.log {'* ]] || { mal 'Debe empezar por /var/log/tienda/*.log {'; return 1; }
  [[ $(tail -n 1 <<< "$todo") == '}' ]] || { mal 'Falta la llave de cierre en su propia línea.'; return 1; }
  for o in daily 'rotate 7' compress missingok notifempty; do
    grep -qxF -- "$o" <<< "$todo" || { mal "Falta la opción $o en su propia línea."; return 1; }
  done
  if grep -qxE 'weekly|monthly|hourly|yearly|nocompress|nomissingok|ifempty|rotate [^7].*' <<< "$todo"; then mal 'Hay una opción que contradice lo que se pide.'; return 1; fi
}
