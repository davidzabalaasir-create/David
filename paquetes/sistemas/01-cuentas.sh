# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='¿Quién puede entrar? (passwd)'
TEXTO='sistema/etc/passwd tiene una cuenta por línea, con 7 campos separados por ":":
    nombre:x:UID:GID:comentario:carpeta:shell
Las personas tienen UID 1000 o mayor. Y quien tiene como shell /usr/sbin/nologin
o /bin/false no puede abrir una sesión.

Guarda en personas.txt los nombres de las personas que SÍ pueden entrar, uno por
línea.'
COMANDOS=('awk -F:|separa por dos puntos: $1 es el nombre, $3 el UID y $7 el shell' '&&|en awk, exige que se cumplan las dos condiciones' '!~|en awk, "no coincide con esta expresión"' '>|guarda la salida en un archivo')
PISTAS=('En awk puedes comparar un campo como número: $3 >= 1000.'
  "awk -F: '\$3 >= 1000 && \$7 !~ /nologin|false/ {print \$1}' sistema/etc/passwd")
SOLUCION="awk -F: '\$3 >= 1000 && \$7 !~ /(nologin|false)\$/ {print \$1}' sistema/etc/passwd > personas.txt"
LECCION='En un sistema real usa getent passwd: incluye también las cuentas de red (LDAP), que no están en el archivo.'

preparar() {
  local n uid lineas=() shells=(/bin/bash /bin/zsh /bin/sh)
  mkdir -p sistema/etc
  lineas=('daemon:x:1:1::/usr/sbin:/usr/sbin/nologin' 'www-data:x:33:33::/var/www:/usr/sbin/nologin' 'postgres:x:113:1000:nologin:/var/lib/postgresql:/bin/bash')
  uid=1000
  for n in ana luis eva marta hugo ines pablo sara; do
    case $((uid % 4)) in
      1) lineas+=("$n:x:$uid:100:$n:/home/$n:/usr/sbin/nologin") ;;
      3) lineas+=("$n:x:$uid:100:$n:/home/$n:/bin/false") ;;
      *) lineas+=("$n:x:$uid:100:Usa nologin:/home/$n:${shells[RANDOM % 3]}"); echo "$n" ;;
    esac
    uid=$((uid + 1))
  done > "$GB_ESTADO/personas"
  barajar "${lineas[@]}"
  printf '%s\n' 'root:x:0:0:root:/root:/bin/bash' "${BARAJADO[@]}" > sistema/etc/passwd
}
comprobar() {
  existe personas.txt || return 1
  [[ $(sort personas.txt) == "$(sort "$GB_ESTADO/personas")" ]] || { mal 'personas.txt no es correcto: sobran o faltan nombres.'; return 1; }
}
