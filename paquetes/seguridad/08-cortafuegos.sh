# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Tu cortafuegos, desde cero (iptables)'
TEXTO='Regla de oro: se cierra todo y se abre solo lo necesario. Escribe reglas.v4 para que
al equipo le llegue únicamente:
  - lo que se envía a sí mismo              (interfaz lo)
  - las respuestas a lo que él ha pedido    (estados ESTABLISHED,RELATED)
  - SSH, puerto 22, solo desde la oficina   (10.0.0.0/24)
  - la web, puertos 80 y 443, desde cualquier sitio

Tu archivo debe tener esta forma, con las reglas entre medias:
    *filter
    :INPUT DROP [0:0]
    -A INPUT ...
    COMMIT
Se comprueba simulando conexiones: no toca el cortafuegos de tu equipo.'
COMANDOS=('nano reglas.v4|escribe el archivo (o vim, el que prefieras)' ':INPUT DROP|la política: lo que no coincida con ninguna regla, se descarta' '-i lo|lo que entra por la interfaz interna' '-m conntrack --ctstate|según el estado de la conexión' '-p tcp --dport 22|tráfico tcp hacia el puerto 22' '-s 10.0.0.0/24|desde cualquier dirección que empiece por 10.0.0' '-j ACCEPT|deja pasar')
PISTAS=('Con la política en DROP solo necesitas reglas ACCEPT, una por cada cosa que dejas pasar.'
  '-A INPUT -i lo -j ACCEPT   ·   -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT'
  '-A INPUT -p tcp -s 10.0.0.0/24 --dport 22 -j ACCEPT   ·   -A INPUT -p tcp --dport 80 -j ACCEPT (y otra para el 443)')
SOLUCION="cat > reglas.v4 << 'FIN'
*filter
:INPUT DROP [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
-A INPUT -p tcp -s 10.0.0.0/24 --dport 22 -j ACCEPT
-A INPUT -p tcp --dport 80 -j ACCEPT
-A INPUT -p tcp --dport 443 -j ACCEPT
COMMIT
FIN"
LECCION='En Ubuntu lo mismo se hace con ufw: ufw allow from 10.0.0.0/24 to any port 22, ufw allow 80,443/tcp y ufw enable. Permite SSH ANTES de activarlo, o te quedarás fuera.'

preparar() { :; }
comprobar() {
  existe reglas.v4 || return 1
  leer_reglas reglas.v4 || return 1
  prueba_paso si 'lo que el equipo se envía a sí mismo' lo tcp 127.0.0.1 5432 NEW &&
    prueba_paso si 'las respuestas a lo que pide el equipo' eth0 tcp 198.51.100.7 40000 ESTABLISHED &&
    prueba_paso si 'las respuestas DNS (udp)' eth0 udp 198.51.100.7 40000 ESTABLISHED &&
    prueba_paso si 'los avisos relacionados con lo que pide el equipo' eth0 icmp 198.51.100.7 0 RELATED &&
    prueba_paso si 'SSH desde la oficina (10.0.0.1)' eth0 tcp 10.0.0.1 22 NEW &&
    prueba_paso si 'SSH desde la oficina (10.0.0.250)' eth0 tcp 10.0.0.250 22 NEW &&
    prueba_paso no 'SSH desde fuera' eth0 tcp 198.51.100.7 22 NEW &&
    prueba_paso no 'SSH desde 10.0.1.5, que no es la oficina' eth0 tcp 10.0.1.5 22 NEW &&
    prueba_paso si 'la web (80)' eth0 tcp 198.51.100.7 80 NEW &&
    prueba_paso si 'la web (443)' eth0 tcp 198.51.100.7 443 NEW &&
    prueba_paso no 'el puerto 81' eth0 tcp 198.51.100.7 81 NEW &&
    prueba_paso no 'la base de datos (3306)' eth0 tcp 198.51.100.7 3306 NEW &&
    prueba_paso no 'la base de datos, incluso desde la oficina' eth0 tcp 10.0.0.5 3306 NEW &&
    prueba_paso no 'el puerto 443 por udp' eth0 udp 198.51.100.7 443 NEW &&
    prueba_paso no 'conexiones nuevas a un puerto alto' eth0 tcp 198.51.100.7 40000 NEW
}
