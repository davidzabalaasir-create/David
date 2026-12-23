# shellcheck shell=bash disable=SC2034,SC2016
# Simulacro de avería: una tienda que no arranca por una causa al azar. Hay que
# leer los registros, dar con ella y arreglarla antes de que acabe el tiempo.

MINUTOS_AVERIA=10
TOTAL_AVERIAS=9
A_NOMBRES=('' 'Un programa sin permiso de ejecución' 'Un enlace que no lleva a ninguna parte' 'Un puerto imposible'
  'Una línea mal escrita en los datos' 'Un cerrojo abandonado' 'Otra copia colgada' 'Registros sin control'
  'Un script guardado en Windows' 'Un archivo de datos vacío')
A_PISTAS_A=(''
  'El registro dice qué programa no se puede ejecutar. Mira sus permisos con ls -l.'
  'actual es un enlace simbólico. ¿Existe la carpeta a la que apunta? ls -l lo enseña.'
  'Los puertos llegan hasta 65535. Mira el que hay en config/tienda.conf.'
  'El registro da el número de línea. Compárala con las demás: sed -n 3p ARCHIVO muestra la 3.'
  'tienda.pid guarda el número del proceso que está en marcha. ¿Existe ese proceso? ps -p NÚMERO lo dice.'
  'tienda.pid guarda el número del proceso que está en marcha. ¿Existe ese proceso? ps -p NÚMERO lo dice.'
  '¿Qué archivo ocupa tanto? du -a registros | sort -n lo deja el último.'
  'El nombre del intérprete lleva pegado un carácter que no se ve. cat -A bin/cobrar lo enseña.'
  'En copias/ hay copias de seguridad por fecha. tar -tzf COPIA enseña lo que contienen.')
A_SOLUCIONES=(''
  'chmod +x tienda/bin/cobrar'
  'ln -sfn versiones/v2 tienda/actual'
  "sed -i 's/^puerto=.*/puerto=8080/' tienda/config/tienda.conf"
  "sed -i 's/;/,/g' tienda/datos/productos.csv"
  'ps -p "$(cat tienda/tienda.pid)"
rm tienda/tienda.pid'
  'ps -p "$(cat tienda/tienda.pid)"
kill "$(cat tienda/tienda.pid)"
rm tienda/tienda.pid'
  'du -a tienda/registros | sort -n
rm tienda/registros/depuracion.log'
  "sed -i 's/\\r\$//' tienda/bin/cobrar"
  'ls tienda/copias
tar -xzf tienda/copias/2026-12-21.tar.gz -C tienda')
A_LECCIONES=(''
  'Pasa al copiar programas por medios que no guardan los permisos, como un ZIP o un USB con FAT.'
  'Tras un despliegue a medias, el enlace apunta a una versión que no llegó. readlink -e falla si el destino no existe.'
  'Un cero de más en la configuración basta. Revisa siempre lo último que se cambió: git diff o diff con la copia.'
  'Un solo registro mal escrito puede parar un programa. El número de línea del error es media solución.'
  'Tras un corte de luz, el programa no pudo borrar su cerrojo. Antes de quitarlo, comprueba que el proceso no existe.'
  'Quitar el cerrojo con el proceso vivo dejaría dos copias escribiendo a la vez. Primero se detiene, y luego se quita.'
  'Un registro de depuración olvidado llena el disco. logrotate evita que vuelva a pasar.'
  'Windows termina las líneas con \r\n, y Linux busca un intérprete llamado "bash\r". También lo arregla dos2unix.'
  'Una copia de seguridad solo vale si sabes restaurarla. Elige la más reciente, y comprueba lo que hay dentro.')
# Las mismas para todas: la lista no debe delatar la causa.
A_COMANDOS=('tienda/arrancar.sh|intenta arrancar la tienda' 'tail tienda/registros/tienda.log|las últimas líneas del registro'
  'ls -l|permisos, dueño y destino de los enlaces' 'cat -A ARCHIVO|muestra también los caracteres invisibles'
  'ps -p NÚMERO|dice si ese proceso existe' 'kill NÚMERO|le pide a un proceso que termine' 'du -a CARPETA|lo que ocupa cada archivo'
  "sed -i 's/A/B/' ARCHIVO|cambia A por B dentro del archivo" 'chmod · ln · rm · tar|permisos, enlaces, borrar y copias')

ARRANCAR='#!/usr/bin/env bash
# Arranca la tienda. La avería no está en este archivo.
cd "$(dirname "$0")" || exit 1
anota() { echo "$(date +%H:%M:%S) $*" >> registros/tienda.log; }
falla() {
  anota "ERROR $*"
  echo "✘ La tienda no arranca. El motivo está en tienda/registros/tienda.log"
  exit 1
}
anota "INFO arrancando"
if [[ -e tienda.pid ]]; then falla "existe tienda.pid: parece que ya hay otra copia en marcha"; fi
if (($(du -sk registros | cut -f1) > 2048)); then falla "registros/ ocupa más de 2 MB: no queda sitio"; fi
puerto=$(sed -n "s/^puerto=//p" config/tienda.conf)
if ! [[ $puerto =~ ^[1-9][0-9]{3,4}$ ]] || ((puerto > 65535)); then falla "no puedo escuchar en el puerto \"$puerto\""; fi
if [[ ! -f actual/inicio.html ]]; then falla "no puedo leer actual/inicio.html"; fi
if [[ ! -s datos/productos.csv ]]; then falla "datos/productos.csv no tiene productos"; fi
mala=$(awk -F, "NF != 3 || \$3 !~ /^[0-9]+\$/ {print NR; exit}" datos/productos.csv)
if [[ -n $mala ]]; then falla "datos/productos.csv, línea $mala: formato incorrecto"; fi
salida=$(bin/cobrar 2>&1) || falla "bin/cobrar no funciona: $(head -n 1 <<< "$salida")"
anota "INFO tienda en marcha en el puerto $puerto"
echo "✔ Tienda en marcha en el puerto $puerto"'
COBRAR='#!/usr/bin/env bash
echo "cobros listos"'

preparar_averia() { # NÚMERO
  local i n
  mkdir -p tienda/{bin,config,datos,registros,copias,versiones/v1,versiones/v2}
  printf '%s\n' "$ARRANCAR" > "$GB_ESTADO/arrancar.sh"
  printf '%s\n' "$COBRAR" > "$GB_ESTADO/cobrar"
  # Al reiniciar, los datos son los mismos.
  if [[ ! -f $GB_ESTADO/productos.csv ]]; then
    barajar taza plato cuenco jarra bandeja cesta vela manta
    n=100
    for i in "${BARAJADO[@]}"; do n=$((n + 1)); echo "$n,$i,$((RANDOM % 90 + 5))"; done > "$GB_ESTADO/productos.csv"
  fi
  (
    cd tienda || exit 1
    cp "$GB_ESTADO/arrancar.sh" . && cp "$GB_ESTADO/cobrar" bin/cobrar && chmod +x arrancar.sh bin/cobrar
    cp "$GB_ESTADO/productos.csv" datos/
    printf '%s\n' '# Configuración de la tienda' '# El puerto de siempre es el 8080' 'puerto=8080' 'moneda=EUR' > config/tienda.conf
    echo '<h1>Tienda, versión 1</h1>' > versiones/v1/inicio.html
    echo '<h1>Tienda, versión 2</h1>' > versiones/v2/inicio.html
    ln -s versiones/v2 actual
    # La copia antigua tiene menos productos que la reciente.
    mkdir "$GB_ESTADO/vieja" "$GB_ESTADO/vieja/datos" 2> /dev/null
    head -n 5 datos/productos.csv > "$GB_ESTADO/vieja/datos/productos.csv"
    tar -czf copias/2026-12-14.tar.gz -C "$GB_ESTADO/vieja" datos
    tar -czf copias/2026-12-21.tar.gz datos
    for i in {1..6}; do printf '0%d:00:01 INFO tienda en marcha en el puerto 8080\n0%d:59:58 INFO tienda cerrada\n' "$i" "$i"; done > registros/tienda.log
    rm -f "$GB_ESTADO/colgado"
    case $1 in
      1) chmod -x bin/cobrar ;;
      2) ln -sfn versiones/v3 actual ;;
      3) sed -i 's/^puerto=8080/puerto=80800/' config/tienda.conf ;;
      4) sed -i "$((RANDOM % 6 + 2))s/,/;/g" datos/productos.csv ;;
      5)
        # Un número que tuvo un proceso ya terminado.
        true &
        i=$!
        wait "$i"
        echo "$i" > tienda.pid
        ;;
      6)
        lanzar_orden sleep 3600
        tail -n 1 "$GB_ESTADO/procesos" | tee "$GB_ESTADO/colgado" > tienda.pid
        ;;
      7) yes '03:12:44 DEBUG cesta recalculada sin cambios' | head -c 3500000 > registros/depuracion.log ;;
      8) sed -i 's/$/\r/' bin/cobrar ;;
      9) : > datos/productos.csv ;;
    esac
  )
}

# Se prueba con el arrancar.sh original, y sin que se haya perdido nada.
comprobar_averia() {
  if [[ ! -d tienda/registros || ! -d tienda/datos ]]; then mal 'Falta parte de la tienda. Usa "reiniciar".'; return 1; fi
  if [[ -f $GB_ESTADO/colgado ]] && sigue_vivo "$(< "$GB_ESTADO/colgado")"; then
    mal 'Todavía hay otra copia de la tienda en marcha.'
    return 1
  fi
  cp "$GB_ESTADO/arrancar.sh" tienda/arrancar.sh || return 1
  if ! timeout 10 bash tienda/arrancar.sh < /dev/null; then return 1; fi
  if ! cmp -s "$GB_ESTADO/cobrar" tienda/bin/cobrar; then mal 'Arranca, pero bin/cobrar ya no es el original.'; return 1; fi
  if ! cmp -s "$GB_ESTADO/productos.csv" tienda/datos/productos.csv; then mal 'Arranca, pero en datos/productos.csv faltan o han cambiado productos.'; return 1; fi
  if ! cmp -s tienda/actual/inicio.html <(echo '<h1>Tienda, versión 2</h1>'); then mal 'Arranca, pero no con la versión más reciente.'; return 1; fi
  if ! grep -qx 'puerto=8080' tienda/config/tienda.conf; then mal 'Arranca, pero no en el puerto de siempre.'; return 1; fi
}
# Un proceso terminado que nadie ha recogido (zombi) ya no cuenta.
sigue_vivo() { local e; e=$(ps -o stat= -p "$1" 2> /dev/null) && [[ -n $e && $e != *Z* ]]; }

segundos_averia() { echo $(($(date +%s) - $(leer_estado empezo))); }
puntos_averia() { # Pistas y tiempo: 20 y 5 por minuto completo.
  local p
  p=$(($(puntos_con_pistas) - $(segundos_averia) / 60 * 5))
  echo $((p < 10 ? 10 : p))
}
tiempo_averia() {
  local resta=$((MINUTOS_AVERIA * 60 - $(segundos_averia)))
  if ((resta <= 0)); then return 1; fi
  aviso "Quedan $((resta / 60)) min $((resta % 60)) s."
}
# Código 10: termina la partida, sin resultado.
sin_tiempo() { mal 'Se acabó el tiempo.'; return 10; }

accion_comandos() {
  local c
  medir_comandos "${A_COMANDOS[@]%%|*}"
  insignia 'Comandos que te servirán'
  for c in "${A_COMANDOS[@]}"; do linea_comando "${c%%|*}" "${c#*|}"; done
  echo
}
accion_mision() {
  tiempo_averia || { sin_tiempo; return; }
  titulo 'Simulacro de avería' "$MINUTOS_AVERIA minutos · vale $(puntos_averia)"
  printf '%s\n' 'La tienda ha dejado de funcionar y hay clientes esperando. Está en tienda/.' \
    'Intenta arrancarla, lee por qué falla, encuentra la causa y arréglala.' '' \
    'No se puede perder ningún producto, y debe quedar con la versión más reciente' \
    'y en su puerto de siempre. Cada minuto cuesta 5 puntos; cada pista, 20.' ''
  accion_comandos
  ordenes comprobar "pista -20" comandos mision reiniciar abandonar
}
accion_pista() {
  tiempo_averia || { sin_tiempo; return; }
  dar_pista "${A_PISTAS_A[GB_MISION]}" "Una solución: ${A_SOLUCIONES[GB_MISION]}"
}
accion_comprobar() {
  tiempo_averia || { sin_tiempo; return; }
  comprobar_averia || return 1
  puntos_averia > "$GB_ESTADO/resultado"
  return 10
}
accion_reiniciar() {
  tiempo_averia || { sin_tiempo; return; }
  matar_procesos
  chmod -R u+rwx . 2> /dev/null
  find . -mindepth 1 -delete
  preparar_averia "$GB_MISION" || return 1
  bien 'Todo vuelve a estar averiado. El tiempo sigue corriendo.'
}

contar_averias() { # Deja en REPLY cuántas causas distintas se han resuelto.
  local n t=0
  for ((n = 1; n <= TOTAL_AVERIAS; n++)); do punto "averia.$n"; t=$((t + (REPLY > 0))); done
  REPLY=$t
}
detalle_averia() {
  local hechas
  contar_averias
  hechas=$REPLY
  punto averia
  if ((REPLY > 0)); then detalle_texto "récord $REPLY/100 · $hechas/$TOTAL_AVERIAS causas"; else detalle_texto 'sin jugar'; fi
}

# Primero salen las causas que aún no se han resuelto, y nunca la misma dos veces seguidas.
elegir_averia() {
  local n nuevas=() otras=() ultima
  ultima=$(leer_punto averia.ultima)
  for ((n = 1; n <= TOTAL_AVERIAS; n++)); do
    if ((n == ultima)); then continue; fi
    otras+=("$n")
    if (($(leer_punto "averia.$n") == 0)); then nuevas+=("$n"); fi
  done
  if ((${#nuevas[@]})); then otras=("${nuevas[@]}"); fi
  GB_MISION=${otras[RANDOM % ${#otras[@]}]}
}

jugar_averia() {
  local p anterior
  export GB_MISION
  elegir_averia
  guardar averia.ultima "$GB_MISION"
  crear_partida
  (cd "$GB_DIR" && preparar_averia "$GB_MISION") || return 1
  date +%s > "$GB_ESTADO/empezo"
  abrir_shell averia
  p=$(leer_estado resultado)
  terminar_partida
  if ((p == 0)); then
    # Saber cuál era es parte del simulacro.
    aviso 'Avería sin resolver.'
    mostrar_apunte "Era: ${A_NOMBRES[GB_MISION]}" "${A_SOLUCIONES[GB_MISION]}" "${A_LECCIONES[GB_MISION]}"
    return 1
  fi
  anterior=$(leer_punto averia)
  guardar_max averia "$p"
  guardar_max "averia.$GB_MISION" "$p"
  anotar_racha
  pantalla_nivel '¡Avería resuelta!' "$p" "$anterior" "Causa: ${A_NOMBRES[GB_MISION]}" "${A_SOLUCIONES[GB_MISION]}" "${A_LECCIONES[GB_MISION]}"
  cerrar_partida
}
