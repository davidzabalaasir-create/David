# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='La puerta de la web (nginx)'
TEXTO='Tu aplicación escucha en 127.0.0.1:3000. Delante se pone nginx, que atiende a los
visitantes y le pasa las peticiones. Escribe tienda.conf con un bloque server que:
  - escuche en el puerto 80                      (listen)
  - atienda a tienda.example                     (server_name)
  - en location / pase todo a la aplicación      (proxy_pass http://127.0.0.1:3000)
    y le diga qué dominio se pidió               (proxy_set_header Host $host)
  - en location /img/ sirva los archivos él mismo, desde /srv/tienda   (root)
Cada opción termina en punto y coma; cada bloque va entre llaves.'
COMANDOS=('nano tienda.conf|escribe el archivo (o vim, el que prefieras)' 'server { }|una web: puerto, dominio y rutas' 'location /ruta { }|qué hacer con las direcciones que empiezan así' 'proxy_pass|pasa la petición a otro servidor' 'root|carpeta de la que se sirven los archivos')
PISTAS=('Los dos location van dentro de server: server { listen 80; ... location / { ... } location /img/ { ... } }'
  'location / { proxy_pass http://127.0.0.1:3000; proxy_set_header Host $host; }   location /img/ { root /srv/tienda; }')
SOLUCION="cat > tienda.conf << 'FIN'
server {
    listen 80;
    server_name tienda.example;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host \$host;
    }

    location /img/ {
        root /srv/tienda;
    }
}
FIN"
LECCION='Antes de aplicar un cambio: nginx -t lo revisa y systemctl reload nginx lo carga sin cortar a nadie. Con root, /img/a.png se busca en /srv/tienda/img/a.png.'

preparar() { :; }
# Una línea por opción, con los bloques que la contienen delante. Falla si algo está sin cerrar.
leer_nginx() {
  sed 's/#.*//' "$1" | tr '\n\t' '  ' | sed 's/[;{}]/&\n/g' | awk '
    !NF {next}
    {$1 = $1}
    /\{$/ {sub(/ ?\{$/, ""); pila[++n] = $0; next}
    /^\}$/ {if (--n < 0) exit 1; next}
    /;$/ {sub(/ ?;$/, ""); r = ""; for (i = 1; i <= n; i++) r = r pila[i] ">"; print r $0; next}
    {exit 1}
    END {if (n != 0) exit 1}'
}
comprobar() {
  local lista q
  existe tienda.conf || return 1
  lista=$(leer_nginx tienda.conf) || { mal 'Hay una llave sin cerrar o falta un punto y coma.'; return 1; }
  # Escuchar en todas las direcciones se puede escribir de varias formas, y una barra final no cambia nada aquí.
  lista=$(sed -E -e 's/^(server>listen) (0\.0\.0\.0:|\*:)?80( default_server)?$/\1 80/' -e 's/^(server>location \/>proxy_pass .*:3000)\/$/\1/' \
    -e 's/^(server>location \/img\/>root .*[^\/])\/$/\1/' <<< "$lista")
  for q in 'server>listen 80' 'server>server_name tienda.example' 'server>location />proxy_pass http://127.0.0.1:3000' \
    'server>location />proxy_set_header Host $host' 'server>location /img/>root /srv/tienda'; do
    grep -qxF -- "$q" <<< "$lista" || { mal "Falta \"${q##*>}\", o no está en su bloque."; return 1; }
  done
}
