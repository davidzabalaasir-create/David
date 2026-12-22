# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='El servicio que no aguanta (registros)'
TEXTO='registro.txt es lo que ha dado journalctl. Cuando un servicio se cae, aparece:
    ... systemd[1]: NOMBRE.service: Failed with result exit-code.
Otros mensajes también dicen "Failed", pero no son caídas.

Guarda en caidas.txt los servicios que se han caído, con el número de veces delante
y de más a menos. Ejemplo de línea:  4 correo.service'
COMANDOS=('grep -oE|muestra solo la parte que coincide con la expresión' 'cut -d: -f1|se queda con lo que hay antes de los dos puntos' 'sort|junta las líneas iguales' 'uniq -c|cuenta las repetidas seguidas' 'sort -rn|ordena por número, de mayor a menor')
PISTAS=('Quédate solo con el nombre del servicio en esas líneas y cuéntalos con sort | uniq -c | sort -rn.'
  "grep -oE '[a-z-]+\\.service: Failed with result' registro.txt | cut -d: -f1 | sort | uniq -c | sort -rn")
SOLUCION="grep -oE '[a-z-]+\\.service: Failed with result' registro.txt | cut -d: -f1 | sort | uniq -c | sort -rn > caidas.txt"
LECCION='En directo: systemctl --failed lista los caídos, y journalctl -u NOMBRE -p err --since today muestra sus errores.'
TEXTO=${TEXTO//exit-code/\'exit-code\'}

preparar() {
  local s i n=0 lineas=() veces
  : > "$GB_ESTADO/esperado"
  barajar pagos correo buscador copias-nube informes
  for s in "${BARAJADO[@]:0:4}"; do
    veces=$((9 - 2 * n))
    n=$((n + 1))
    echo "$veces $s.service" >> "$GB_ESTADO/esperado"
    for ((i = 0; i < veces; i++)); do lineas+=("systemd[1]: $s.service: Failed with result 'exit-code'."); done
  done
  for i in {1..15}; do lineas+=("systemd[1]: Failed to start ${BARAJADO[4]}.service." "${BARAJADO[4]}[$RANDOM]: Failed with result code 7"); done
  for i in {1..40}; do lineas+=("sshd[$RANDOM]: Failed password for root" "systemd[1]: Started ${BARAJADO[i % 5]}.service."); done
  barajar "${lineas[@]}"
  for i in "${!BARAJADO[@]}"; do printf 'dic 22 %02d:%02d:00 srv %s\n' $((i / 60)) $((i % 60)) "${BARAJADO[i]}"; done > registro.txt
}
comprobar() {
  existe caidas.txt || return 1
  [[ $(awk 'NF {$1 = $1; print}' caidas.txt) == "$(< "$GB_ESTADO/esperado")" ]] || { mal 'caidas.txt no es correcto.'; return 1; }
}
