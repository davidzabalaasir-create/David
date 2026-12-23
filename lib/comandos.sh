# shellcheck shell=bash
# Diccionario de comandos: explica los que se usan en cada nivel.

declare -A GLOSARIO=(
  # Archivos y carpetas
  [ls]='lista archivos. -l: detalles y permisos · -a: también los ocultos'
  [cd]='cambia de carpeta. cd .. sube un nivel · cd ~ vuelve al inicio'
  [cat]='muestra un archivo entero. Con > archivo << FIN, lo escribe'
  [cp]='copia archivos. -r: carpetas enteras'
  [mv]='mueve o cambia el nombre'
  [rm]='borra (no hay papelera). -r: carpetas enteras'
  [mkdir]='crea carpetas. -p: también las intermedias'
  [touch]='crea un archivo vacío o actualiza su fecha'
  [ln]='crea enlaces. -s: simbólico · -f: reemplaza el que hubiera'
  [find]='busca archivos por nombre, tipo, tamaño, fecha o permisos'
  [stat]='muestra los datos de un archivo. -c %a: permisos en octal'
  [file]='dice qué contiene de verdad un archivo'
  [du]='calcula lo que ocupa cada carpeta. -s: solo el total · -h: legible'
  [df]='muestra el espacio libre de los discos. -h: legible'
  [tar]='empaqueta carpetas. -c: crear · -x: extraer · -z: con gzip · -f: archivo'
  [zgrep]='como grep, pero también lee archivos comprimidos .gz. -h: sin el nombre del archivo'
  [nano]='editor sencillo. Ctrl+O y Enter: guardar · Ctrl+X: salir'
  [gzip]='comprime un archivo. -d: descomprime · -t: comprueba si es válido'
  [rsync]='copia solo lo que ha cambiado, también entre equipos'
  [mktemp]='crea un archivo temporal con nombre único. -d: una carpeta'
  # Texto
  [grep]='muestra las líneas que coinciden. -E: regex · -v: las que no · -c: cuenta · -r: en carpetas'
  [sed]='edita texto línea a línea. s/a/b/: cambia a por b · -n Np: muestra la línea N'
  [awk]='trabaja por columnas: $1 es la primera, NR la línea. -F: separador'
  [cut]='extrae columnas. -d: separador · -f: qué columnas'
  [sort]='ordena líneas. -n: números · -r: al revés · -k: por columna · -u: sin repetir'
  [uniq]='quita líneas repetidas seguidas. -c: las cuenta'
  [head]='muestra las primeras líneas. -n 3: solo 3'
  [tail]='muestra las últimas líneas. -n 1: solo una · -n +2: desde la 2.ª'
  [wc]='cuenta. -l: líneas · -w: palabras · -c: bytes'
  [tr]='cambia o borra caracteres. tr a-z A-Z: a mayúsculas · -d: borra'
  [tee]='guarda en un archivo y a la vez muestra en pantalla'
  [paste]='junta líneas. -s: todas en una · -d: con qué separador'
  [join]='une dos archivos ordenados por una columna común'
  [comm]='compara dos archivos ordenados. -12: solo lo común'
  [diff]='muestra las diferencias entre dos archivos'
  [tac]='muestra un archivo al revés, de la última línea a la primera'
  [xargs]='pasa lo que recibe como argumentos de otro comando. -0: nombres con espacios'
  [base64]='codifica en base64. -d: decodifica'
  [sha256sum]='calcula la huella de un archivo. -c: comprueba una lista'
  # Permisos
  [chmod]='cambia permisos. 755: en octal · u+x: añade la x al dueño'
  [chown]='cambia el dueño y el grupo de un archivo'
  [umask]='permisos que se quitan a todo lo que se crea. 077: solo para ti'
  # Procesos y red
  [ps]='lista procesos. aux: todos, con su línea de comando'
  [kill]='envía una señal a un proceso (PID). -9: lo mata sin contemplaciones'
  [pkill]='como kill, pero buscando por nombre. -f: en toda la línea de comando'
  [pgrep]='busca procesos por nombre y da su PID. -af: muestra su línea completa'
  [lsof]='lista archivos y puertos abiertos. -iTCP -sTCP:LISTEN: puertos a la escucha · -p: de un PID'
  [ss]='lista conexiones. -tlnp: puertos TCP a la escucha y su proceso'
  [curl]='hace peticiones web. -s: sin ruido · -i: cabeceras · -f: falla si hay error · -d: envía datos'
  [ssh]='abre una terminal en otro equipo. -p: puerto · -i: clave · -F: archivo de configuración · -G: la muestra sin conectar'
  [ssh-keygen]='crea y revisa claves SSH. -t: tipo · -f: archivo · -l: huella · -R: olvida un servidor'
  [ssh-copy-id]='instala tu clave pública en un servidor'
  [iptables]='reglas del cortafuegos. -L: las lista · -A INPUT: añade una para lo que entra · -j: qué hacer'
  [ufw]='cortafuegos sencillo de Ubuntu. allow 443/tcp: abre un puerto · status: muestra las reglas'
  [nohup]='deja un comando en marcha aunque cierres la terminal'
  [timeout]='corta un comando si tarda más de lo indicado'
  [systemctl]='gestiona los servicios del sistema'
  [journalctl]='muestra los registros del sistema. -u: de un servicio · -f: en directo'
  # Bash
  [echo]='escribe un texto'
  [printf]='escribe un texto con formato. \n: salto de línea · %s: hueco para un valor'
  [read]='lee una línea y la guarda en una variable. -r: sin interpretar las \'
  [bash]='ejecuta un script'
  [exit]='termina el script. 0: bien · otro número: error'
  [set]='cambia opciones de Bash. -e: para al primer error · -u: avisa de variables sin definir'
  [trap]='ejecuta algo al recibir una señal o, con EXIT, al terminar'
  [export]='hace que los programas que lances vean una variable'
  [shift]='descarta los primeros argumentos del script'
  [getopts]='interpreta las opciones del script (-n 3, -m...)'
  ['test']='comprueba algo, como si un archivo existe (-e)'
  ['[']='comprueba una condición. -f: existe el archivo · = : textos iguales'
  ['[[']='como [ pero más seguro con espacios, y admite regex con =~'
  ['if']='hace algo solo si se cumple una condición'
  ['for']='repite algo para cada elemento de una lista'
  ['while']='repite algo mientras se cumpla una condición'
  ['case']='elige qué hacer según un valor'
  [seq]='genera números. seq 3: 1, 2 y 3'
  [crontab]='programa tareas. Campos: minuto, hora, día, mes y día de la semana'
  # Git
  ['git init']='convierte la carpeta en un repositorio'
  ['git add']='elige qué cambios irán en el próximo commit. Con un punto, todos'
  ['git commit']='guarda los cambios elegidos. -m: mensaje · -a: incluye lo ya seguido · --amend: rehace el último'
  ['git log']='muestra la historia. --oneline: una línea por commit · --grep: busca en los mensajes'
  ['git status']='muestra qué ha cambiado y en qué rama estás'
  ['git switch']='cambia de rama. -c: la crea antes'
  ['git merge']='trae a tu rama los commits de otra'
  ['git reflog']='lista por dónde ha pasado HEAD, incluidos commits "perdidos"'
  ['git cherry-pick']='copia un solo commit a tu rama'
  ['git revert']='crea un commit que deshace otro, sin borrar la historia'
  ['git reset']='mueve la rama a otro commit. --hard: descarta también tus cambios'
  ['git rebase']='vuelve a aplicar tus commits sobre otra base'
  ['git bisect']='busca por mitades el commit que rompió algo. run: lo hace solo con un script'
  ['git rev-parse']='da el hash completo de un commit o una rama'
  ['git stash']='aparta los cambios sin commit. pop: los recupera'
  ['git clone']='descarga un repositorio entero, con su historia'
  ['git push']='envía tus commits al servidor'
  ['git pull']='trae los commits del servidor y los une a los tuyos. --rebase: pone los tuyos detrás'
  # Docker
  ['docker run']='crea y arranca un contenedor. --name: nombre · -d: en segundo plano · --rm: lo borra al acabar'
  ['docker ps']='lista los contenedores en marcha. -a: también los parados'
  ['docker logs']='muestra lo que ha escrito un contenedor. -f: en directo'
  ['docker stop']='detiene un contenedor sin borrarlo'
  ['docker rm']='borra un contenedor. -f: aunque esté en marcha'
  ['docker exec']='ejecuta algo dentro de un contenedor en marcha. -it NOMBRE sh: abre una terminal'
  ['docker build']='crea una imagen a partir de un Dockerfile. -t: su nombre'
  ['docker images']='lista las imágenes que tienes'
  ['docker inspect']='muestra toda la configuración de un contenedor o una imagen'
  ['docker volume']='gestiona volúmenes, los datos que sobreviven al contenedor. create · ls · rm'
  ['docker compose']='maneja los contenedores descritos en compose.yaml. up -d · ps -a · logs · config · down'
  ['docker network']='gestiona redes entre contenedores. create · connect · ls'
  # Símbolos
  ['|']='pasa la salida de un comando al siguiente'
  ['>']='guarda la salida en un archivo (lo sobrescribe)'
  ['>>']='añade la salida al final de un archivo'
  ['2>']='guarda los errores en un archivo. 2> /dev/null: los descarta'
)

# extraer_comandos TEXTO: deja en COMANDOS_VISTOS los comandos que se ejecutan
# en él, por orden de aparición. Es aproximado: mira qué palabra abre cada orden.
extraer_comandos() {
  local texto=$1 resto='' w clave abre=1 prefijo=0 grupo='' palabras=() s simbolos=() IFS=$' \t\n'
  local -A ya=()
  COMANDOS_VISTOS=()
  # Lo que va entre comillas simples o en una cuenta (( )) no son comandos.
  while [[ $texto == *\'*\'* ]]; do
    resto+="${texto%%\'*}_"
    texto=${texto#*\'}
    texto=${texto#*\'}
  done
  texto=$resto$texto
  while [[ $texto =~ \(\([^\(\)]*(\([^\(\)]*\))?[^\(\)]*\)\) ]]; do texto=${texto/"${BASH_REMATCH[0]}"/_}; done
  [[ $texto =~ [^\|]\|[^\|] ]] && simbolos+=('|')
  [[ $texto =~ (^|[^2\>\"\&])\>[^\>\&] ]] && simbolos+=('>')
  [[ $texto == *'>>'* ]] && simbolos+=('>>')
  [[ $texto =~ 2\>[^\&\>] ]] && simbolos+=('2>')
  for s in '|' ';' '&' '(' ')' '{' '}' '`' '!' $'\n'; do texto=${texto//"$s"/ ; }; done
  read -r -d '' -a palabras <<< "$texto"
  for w in "${palabras[@]}"; do
    if [[ -n $grupo ]]; then
      clave="$grupo $w"
      grupo='' abre=0
    elif [[ $w == ';' || $w == -exec ]]; then abre=1 prefijo=0; continue
    elif ((!abre)); then continue
    elif [[ $w == git || $w == docker ]]; then grupo=$w; continue
    elif [[ $w =~ ^(do|then|else|elif|sudo)$ || $w =~ ^[A-Za-z_][A-Za-z_0-9]*= ]]; then continue
    elif ((prefijo)) && [[ $w == -* ]]; then continue
    else
      clave=$w
      abre=0
      # Tras estas palabras viene otro comando.
      if [[ $w =~ ^(xargs|while|if|until)$ ]]; then abre=1 prefijo=1; fi
    fi
    if [[ -n ${GLOSARIO[$clave]:-} && -z ${ya[$clave]:-} ]]; then
      COMANDOS_VISTOS+=("$clave")
      ya[$clave]=1
    fi
  done
  COMANDOS_VISTOS+=("${simbolos[@]}")
}

linea_comando() { # COMANDO EXPLICACIÓN
  local ancho=$((${ANCHO_COMANDO:-15} - ${#1}))
  ancho=$((ancho > 1 ? ancho : 1))
  printf '  %s%s%s%*s' "$CIAN" "$1" "$FIN" "$ancho" ''
  parrafo $((${ANCHO_COMANDO:-15} + 2)) "$2" $((2 + ${#1} + ancho))
}
# medir_comandos COMANDO...: ajusta la columna al más largo, sin pasarse.
medir_comandos() {
  local c
  ANCHO_COMANDO=15
  for c in "$@"; do if ((${#c} + 2 > ANCHO_COMANDO && ${#c} <= 26)); then ANCHO_COMANDO=$((${#c} + 2)); fi; done
}

# explicar_comandos TEXTO: la lista que acompaña a cada nivel.
explicar_comandos() {
  local c
  # En el examen no hay ayudas.
  if [[ -n ${GB_EXAMEN:-} ]]; then return 0; fi
  extraer_comandos "$1"
  if ((${#COMANDOS_VISTOS[@]} == 0)); then return 0; fi
  medir_comandos "${COMANDOS_VISTOS[@]}"
  insignia 'Comandos que te servirán'
  for c in "${COMANDOS_VISTOS[@]}"; do linea_comando "$c" "${GLOSARIO[$c]}"; done
  echo
}

# explicar_mencionados TEXTO: los comandos que aparecen en una frase del quiz.
explicar_mencionados() {
  local w previa='' vistos=' ' texto
  if [[ -n ${GB_EXAMEN:-} ]]; then return 0; fi
  texto=${1//[^a-z0-9_ -]/ }
  for w in $texto; do
    if [[ $previa == git || $previa == docker ]]; then w="$previa $w"; fi
    previa=$w
    # Palabras que en una frase no suelen ser el comando.
    case $w in for | if | while | case | 'test' | file | 'read') continue ;; esac
    if [[ -z ${GLOSARIO[$w]:-} || $vistos == *" $w "* ]]; then continue; fi
    vistos+="$w "
    linea_comando "$w" "${GLOSARIO[$w]}"
  done
}

ver_comandos() { # [PALABRA]
  local c busca=${1:-} n=0
  titulo "Diccionario de comandos${busca:+ · $busca}"
  while IFS= read -r c; do
    if [[ "${c,,} ${GLOSARIO[$c],,}" != *"${busca,,}"* ]]; then continue; fi
    linea_comando "$c" "${GLOSARIO[$c]}"
    n=$((n + 1))
  done < <(printf '%s\n' "${!GLOSARIO[@]}" | LC_ALL=C sort)
  if ((n == 0)); then echo "No hay nada sobre \"$busca\"."; fi
  printf '\n%sEn una terminal, man COMANDO da el manual completo, y COMANDO --help un resumen.%s\n' "$GRIS" "$FIN"
}
