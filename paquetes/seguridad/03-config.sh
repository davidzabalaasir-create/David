# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Atajos y saltos (ssh config)'
TEXTO='Estás harto de escribir  ssh -p 2222 -i ~/.ssh/empresa deploy@10.0.0.5 . En el archivo
de configuración puedes ponerle un nombre corto a cada servidor.

Escribe .ssh/config con dos:
  - tienda     10.0.0.5, usuario deploy, puerto 2222 y clave ~/.ssh/empresa
  - interno    192.168.50.7, usuario ana, puerto normal. No se llega directamente:
               hay que saltar a través de tienda (ProxyJump)

Para probarlo sin conectarte:  ssh -F .ssh/config -G tienda'
COMANDOS=('nano .ssh/config|escribe el archivo (o vim, el que prefieras)' 'Host NOMBRE|empieza el bloque de un servidor; debajo van sus opciones' 'HostName|la dirección real' 'User · Port|usuario y puerto' 'IdentityFile|qué clave privada usar' 'ProxyJump|a través de qué servidor llegar' 'ssh -F|usa ese archivo de configuración' 'ssh -G|muestra la configuración resultante, sin conectar')
PISTAS=('Cada bloque empieza por Host y el nombre corto. Debajo: HostName, User, Port, IdentityFile...'
  'El segundo bloque: Host interno, HostName 192.168.50.7, User ana, ProxyJump tienda (una opción por línea).')
SOLUCION="cat > .ssh/config << 'FIN'
Host tienda
    HostName 10.0.0.5
    User deploy
    Port 2222
    IdentityFile ~/.ssh/empresa

Host interno
    HostName 192.168.50.7
    User ana
    ProxyJump tienda
FIN
ssh -F .ssh/config -G tienda"
LECCION='Con esto basta escribir ssh tienda, y también vale para scp, rsync y git. Gana el primer valor que aparece: deja Host * para el final.'

preparar() { mkdir .ssh && chmod 700 .ssh; }
comprobar() {
  local caso host opcion valor salida
  existe .ssh/config || return 1
  for caso in 'tienda hostname 10.0.0.5' 'tienda user deploy' 'tienda port 2222' 'tienda identityfile /.ssh/empresa' \
    'interno hostname 192.168.50.7' 'interno user ana' 'interno port 22' 'interno proxyjump tienda'; do
    read -r host opcion valor <<< "$caso"
    # Lo interpreta el propio ssh: vale cualquier forma de escribirlo.
    salida=$(ssh -F "$PWD/.ssh/config" -G "$host" 2>&1 < /dev/null) || { mal "ssh no entiende el archivo: ${salida%%$'\n'*}"; return 1; }
    salida=$(awk -v o="$opcion" '$1 == o {print $2}' <<< "$salida")
    if [[ $opcion == identityfile ]]; then grep -q "$valor\$" <<< "$salida" && continue; fi
    [[ $salida == "$valor" ]] || { mal "En $host, $opcion no es lo que se pide (ahora: ${salida:-nada})."; return 1; }
  done
}
