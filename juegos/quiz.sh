# shellcheck shell=bash disable=SC2016
# Quiz. Cada pregunta ocupa 6 elementos: enunciado, respuesta correcta,
# tres incorrectas y explicación. Las opciones se barajan al mostrarlas.
# El progreso se guarda por posición: añade preguntas nuevas solo al final.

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
'¿Qué hace "set -u" en un script?' 'Da error al usar una variable no definida' 'Hace únicas las variables' 'Ejecuta el script como otro usuario' 'Convierte las variables en globales' 'Detecta erratas en los nombres de variables. Se suele usar junto a -e y -o pipefail.'
'¿Qué vale ${x:-hola} si x está vacía?' 'hola, sin modificar x' 'hola, y además asigna x' 'Una cadena vacía' 'Da error' ':- solo da un valor por defecto; := además lo asigna.'
'¿Qué vale ${#s} si s=linux?' '5' 'linux' '1' 'x' '# delante del nombre devuelve la longitud del valor.'
'¿Qué imprime echo $((7 / 2)) en Bash?' '3' '3.5' '4' '1' 'La aritmética de Bash es entera. Para decimales usa bc o awk.'
'¿Qué diferencia hay entre [ ] y [[ ]] en Bash?' '[[ ]] no divide en palabras y admite =~' '[ ] admite =~ y [[ ]] no' '[[ ]] solo compara números' 'Ninguna' '[[ ]] es sintaxis propia de Bash; [ ] es un comando POSIX.'
'¿Qué hace "exec cmd" en un shell?' 'Sustituye el proceso del shell por cmd' 'Ejecuta cmd en segundo plano' 'Ejecuta cmd en un subshell' 'Da permiso de ejecución a cmd' 'No se crea otro proceso: se conserva el PID y lo que venga después no se ejecuta.'
'¿Qué pasa con las variables cambiadas dentro de ( ... )?' 'Los cambios se pierden al salir' 'Los cambios se conservan' 'Se exportan al sistema' 'Pasan a ser de solo lectura' 'Los paréntesis crean un subshell; { ...; } usa el shell actual.'
'¿Para qué sirve "export VAR"?' 'Para que la hereden los procesos hijos' 'Para guardarla de forma permanente' 'Para que la vea el proceso padre' 'Para que la vean otros usuarios' 'Un hijo recibe una copia: nunca puede cambiar el entorno de su padre.'
'¿Qué diferencia hay entre "source f.sh" y "bash f.sh"?' 'source lo ejecuta en el shell actual' 'source lo ejecuta en un proceso nuevo' 'bash conserva los cambios de variables' 'Ninguna' 'Por eso source permite cargar variables y funciones en tu sesión.'
'¿Qué código de salida indica "comando no encontrado"?' '127' '126' '1' '255' '126 significa que existe, pero no se puede ejecutar.'
'Un proceso termina con código 137. ¿Qué indica normalmente?' 'Que lo mató SIGKILL' 'Que no tenía permisos' 'Que no existía el comando' 'Que terminó bien' 'El shell suma 128 al número de señal: 137 - 128 = 9. A menudo es falta de memoria.'
'¿Qué es un proceso zombi?' 'Uno terminado cuyo padre no ha recogido su estado' 'Uno que ignora todas las señales' 'Uno que consume toda la CPU' 'Uno sin terminal asociada' 'No se puede matar porque ya terminó. Desaparece cuando el padre hace wait o muere.'
'¿Qué hace Ctrl+Z en la terminal?' 'Suspende el proceso en primer plano' 'Termina el proceso' 'Cierra la entrada estándar' 'Deshace el último comando' 'Envía SIGTSTP. Con fg o bg lo reanudas.'
'¿Quién puede asignar un valor nice negativo por defecto?' 'root' 'Cualquier usuario' 'Solo el dueño del proceso' 'Nadie' 'Un valor negativo da más prioridad. Un usuario normal solo puede ceder la suya.'
'¿Qué muestra lsof -i :80?' 'Los procesos que usan el puerto 80' 'Los 80 archivos más grandes' 'Los paquetes que pasan por el puerto 80' 'Los usuarios con UID 80' 'Sin privilegios quizá solo veas tus propios procesos.'
'df dice que hay espacio, pero sale "No space left on device". ¿Qué revisas?' 'Los inodos, con df -i' 'La memoria, con free -h' 'La carga, con uptime' 'Los permisos, con ls -l' 'Muchos archivos pequeños pueden agotar los inodos antes que el espacio.'
'Borras un log enorme y el disco no se libera. ¿Por qué suele ser?' 'Un proceso lo mantiene abierto' 'Hay que reiniciar siempre' 'rm no borra archivos grandes' 'El archivo pasa a la papelera' 'El espacio se libera al cerrarse el último descriptor. Búscalo con lsof +L1.'
'¿Qué limitación tienen los enlaces duros?' 'No pueden cruzar sistemas de archivos' 'No pueden apuntar a archivos de texto' 'Solo los crea root' 'Se rompen al mover el original' 'Un número de inodo solo tiene sentido dentro de su sistema de archivos.'
'¿Qué hace la X mayúscula en chmod -R u=rwX,go=rX dir?' 'Da x a directorios y a lo que ya era ejecutable' 'Da x a todos los archivos' 'Quita x a todo' 'Activa el sticky bit' 'Permite arreglar un árbol entero sin volver ejecutables los archivos normales.'
'¿Qué hace rsync -a origen/ destino (con barra final en origen)?' 'Copia el contenido de origen dentro de destino' 'Crea destino/origen' 'Borra origen al terminar' 'Copia solo los directorios' 'Sin la barra se copia la propia carpeta: destino/origen.'
'¿Qué opción de rsync muestra qué haría sin hacerlo?' '-n (--dry-run)' '-z' '-a' '-P' 'Úsala siempre antes de combinar rsync con --delete.'
'¿Qué significa la línea de cron "*/15 * * * * cmd"?' 'Ejecutar cmd cada 15 minutos' 'Ejecutar cmd cada 15 horas' 'Ejecutar cmd el día 15' 'Ejecutar cmd 15 veces' 'El orden es: minuto, hora, día del mes, mes y día de la semana.'
'¿Qué muestra journalctl -u nginx -f?' 'El registro de nginx, en directo' 'Solo los fallos de nginx' 'El archivo de configuración de nginx' 'Los usuarios de nginx' '-u filtra por unidad y -f sigue las líneas nuevas, como tail -f.'
'¿Qué diferencia hay entre systemctl enable y start?' 'enable lo activa en el arranque; start lo inicia ahora' 'enable lo inicia ahora; start lo activa en el arranque' 'Ninguna' 'enable instala el servicio y start lo actualiza' 'systemctl enable --now hace las dos cosas.'
'¿Qué hace ssh -L 8080:localhost:80 servidor?' 'Lleva tu puerto 8080 al 80 del servidor' 'Abre el puerto 8080 del servidor hacia tu puerto 80' 'Conecta por SSH usando el puerto 8080' 'Copia el puerto 80 en un log' '-L es un túnel local; -R hace el camino inverso.'
'¿Qué coincide con la regex extendida ^(ab)+$?' 'abab' 'aabb' 'aba' 'La línea vacía' '+ exige repetir el grupo entero una o más veces.'
'¿Qué hace sed "s/a/b/" con la línea "aaa"?' 'La deja en "baa"' 'La deja en "bbb"' 'La deja en "aab"' 'La borra' 'Sin la g final solo se sustituye la primera coincidencia de cada línea.'
'¿Qué imprime echo "a:b:c" | cut -d: -f2-?' 'b:c' 'b' 'a:b' 'c' '-f2- significa desde el campo 2 hasta el final.'
'¿Qué hace "sort f > f"?' 'Deja f vacío' 'Ordena f correctamente' 'Duplica el contenido de f' 'Da error y no toca f' 'El shell vacía f antes de que sort lo lea. Usa sort -o f f.'
'¿Por qué falla "sudo echo x > /etc/archivo"?' 'La redirección la hace tu shell, sin sudo' 'echo no funciona con sudo' 'sudo no admite argumentos' '/etc es siempre de solo lectura' 'Solución habitual: echo x | sudo tee /etc/archivo'
'¿Qué hace "cmd1 && cmd2"?' 'Ejecuta cmd2 solo si cmd1 termina bien' 'Ejecuta los dos a la vez' 'Ejecuta cmd2 solo si cmd1 falla' 'Pasa la salida de cmd1 a cmd2' '&& depende del éxito (código 0), || del fallo, y ; no depende de nada.'
'¿Qué vale ${s/a/o} si s=banana?' 'bonana' 'bonono' 'banano' 'banana' 'Con una sola barra cambia la primera coincidencia; con // las cambia todas.'
'¿Qué vale ${s^^} si s=linux?' 'LINUX' 'Linux' 'linuX' 'linux^^' '^^ pasa todo a mayúsculas, ^ solo la primera letra, y ,, pasa a minúsculas.'
'¿Qué vale ${s:1:3} si s=servidor?' 'erv' 'ser' 'ervi' 'rvi' 'El formato es ${var:inicio:longitud}, y se empieza a contar en 0.'
'¿Cuántos elementos muestra echo {01..10}?' '10, con ceros a la izquierda' '10, sin ceros' '9' '2' 'Si un extremo lleva ceros delante, Bash iguala el ancho: 01 02 ... 10.'
'En un array de Bash, ¿qué devuelve ${#a[@]}?' 'El número de elementos' 'El último elemento' 'Los índices' 'La longitud del primer elemento' '${!a[@]} da los índices y ${#a[0]}, la longitud del primer elemento.'
'¿Cómo se declara un array asociativo en Bash?' 'declare -A mapa' 'declare -a mapa' 'array mapa' 'let mapa' 'Con -a es un array indexado. Los asociativos necesitan Bash 4 o superior.'
'¿Qué hace "read -r linea"?' 'Lee una línea sin interpretar las barras invertidas' 'Lee la línea al revés' 'Lee un archivo completo' 'Lee sin mostrar lo escrito' 'Para no mostrar lo escrito, como en una contraseña, se usa -s.'
'¿Qué hace "local x=1" dentro de una función de Bash?' 'Limita x a esa función y a las que esta llame' 'Hace x de solo lectura' 'Exporta x a los procesos hijos' 'Crea x en el shell padre' 'Sin local, una variable creada en una función es global.'
'¿Qué hace un here-doc con el delimitador entre comillas (<<"FIN")?' 'No expande variables dentro del texto' 'Expande variables dentro del texto' 'Quita las líneas vacías' 'Guarda el texto en un archivo llamado FIN' 'Sin comillas, $var y $(cmd) sí se expanden dentro del texto.'
'¿Qué hace "cmd <<< texto"?' 'Pasa texto por la entrada estándar de cmd' 'Lee el archivo texto' 'Añade texto al final de cmd' 'Compara la salida de cmd con texto' 'Se llama here-string y evita escribir echo texto | cmd.'
'¿Qué hace "2>/dev/null"?' 'Descarta los mensajes de error' 'Descarta la salida normal' 'Descarta los dos últimos comandos' 'Guarda los errores en un archivo temporal' 'El descriptor 2 es stderr; la salida normal es el 1.'
'¿Qué imprime seq 2 3 10?' '2 5 8 (uno por línea)' '2 3 10 (uno por línea)' '2 4 6 8 10 (uno por línea)' '3 6 9 (uno por línea)' 'El formato es seq INICIO PASO FIN.'
'¿Qué hace xargs -n1?' 'Ejecuta el comando con un argumento cada vez' 'Usa solo el primer argumento' 'Ejecuta un solo proceso en total' 'Numera los argumentos' 'Con -P N, además, ejecuta hasta N procesos en paralelo.'
'¿Qué hace comm -12 a b, con a y b ordenados?' 'Muestra las líneas comunes a los dos' 'Muestra solo las líneas de a' 'Muestra las líneas 1 a 12' 'Muestra las líneas distintas' 'comm tiene 3 columnas, y cada número oculta la suya: queda la 3, las comunes.'
'¿Qué hace tr -d "0-9"?' 'Borra todos los dígitos' 'Deja solo los dígitos' 'Duplica los dígitos' 'Suma los dígitos' 'Añadiendo -c se invierte el conjunto: borraría todo menos los dígitos.'
'¿Qué hace tr -s " "?' 'Reduce los espacios seguidos a uno solo' 'Borra todos los espacios' 'Separa las palabras en líneas' 'Ordena las palabras' 'Muy útil antes de cut -d" ", que no agrupa separadores.'
'¿Qué hace grep -c?' 'Cuenta las líneas que coinciden' 'Cuenta todas las coincidencias, aunque haya varias por línea' 'Muestra las coincidencias en color' 'Copia las líneas que coinciden' 'Para contar cada coincidencia: grep -o patrón | wc -l.'
'¿Qué hace grep -A 2 patrón f?' 'Muestra cada coincidencia y las 2 líneas siguientes' 'Muestra las 2 primeras coincidencias' 'Muestra cada coincidencia y las 2 líneas anteriores' 'Busca en 2 archivos' '-A es después (after), -B antes (before) y -C ambos lados.'
'¿Qué hace grep -F?' 'Busca texto literal, sin regex' 'Busca solo en archivos normales' 'Fuerza la búsqueda en binarios' 'Muestra solo el nombre del archivo' 'Con -F un punto es un punto. Para ver solo los nombres se usa -l.'
'En una regex, ¿qué diferencia hay entre * y +?' '* admite cero repeticiones y + exige al menos una' '+ admite cero repeticiones y * exige al menos una' '* es para letras y + para números' 'Ninguna' 'En regex básica (grep sin -E), GNU usa \+ con ese significado.'
'¿Qué hace awk "END {print NR}" f?' 'Muestra el número de líneas de f' 'Muestra la última línea de f' 'Muestra el número de campos' 'Muestra f al revés' 'END se ejecuta al terminar la entrada, cuando NR ya vale el total.'
'¿Qué hace awk "!v[\$0]++" f?' 'Quita líneas repetidas sin cambiar el orden' 'Muestra solo las líneas repetidas' 'Ordena las líneas' 'Cuenta las líneas distintas' 'Solo imprime una línea la primera vez que aparece. No hace falta ordenar.'
'¿Qué diferencia hay entre > y >>?' '> sobrescribe el archivo y >> añade al final' '> añade al final y >> sobrescribe' '>> redirige solo los errores' 'Ninguna si el archivo existe' 'Con set -o noclobber, > se niega a sobrescribir un archivo que ya existe.'
'¿Qué hace "wait" en un script?' 'Espera a que acaben los procesos en segundo plano' 'Pausa el script un segundo' 'Espera a que se pulse una tecla' 'Detiene los procesos en segundo plano' 'wait PID espera a uno concreto y devuelve su código de salida.'
'¿Qué hace kill -0 PID?' 'Comprueba si el proceso existe, sin enviarle nada' 'Lo mata de inmediato' 'Lo reinicia' 'Pone su prioridad a 0' 'Falla si el proceso no existe o si no tienes permiso para enviarle señales.'
'¿Qué contiene /proc/PID/environ?' 'Las variables de entorno con las que arrancó el proceso' 'Los archivos que tiene abiertos' 'Su línea de comando' 'Su consumo de memoria' 'Los campos van separados por NUL. La línea de comando está en cmdline.'
'¿Qué hace truncate -s 0 app.log?' 'Vacía el archivo sin borrarlo' 'Borra el archivo' 'Corta la primera línea' 'Muestra su tamaño' 'Conserva el inodo, así que un proceso que lo tenga abierto puede seguir usándolo.'
'¿Dónde se guardan los hashes de las contraseñas en Linux?' '/etc/shadow' '/etc/passwd' '/etc/group' '/etc/login.defs' '/etc/passwd lo puede leer cualquiera, por eso los hashes están aparte.'
'¿Qué hace "usermod -aG docker ana"?' 'Añade a ana al grupo docker y conserva los demás' 'Deja a ana solo en el grupo docker' 'Crea el grupo docker' 'Cambia el dueño de docker a ana' 'Sin la -a, ana perdería el resto de sus grupos secundarios.'
'¿Qué valor octal tiene -rwsr-xr-x?' '4755' '2755' '1755' '7755' 'El SUID es un 4 delante. La s sustituye a la x del dueño.'
'¿Qué indica la S mayúscula en -rwSr--r--?' 'Hay SUID, pero al dueño le falta la x' 'Hay SUID y sticky bit a la vez' 'El archivo es del sistema' 'El SUID afecta también al grupo' 'Con s minúscula hay SUID y x. La misma regla vale para la T del sticky bit.'
'¿Con qué permisos se ejecuta un programa con SUID?' 'Con los del dueño del archivo' 'Con los de quien lo ejecuta' 'Siempre con los de root' 'Con los del grupo del archivo' 'Solo es root si el dueño es root, como en passwd.'
'¿Qué busca find / -type f -perm -4000?' 'Archivos con el bit SUID' 'Archivos con permisos 4000 exactos' 'Archivos con el sticky bit' 'Archivos de más de 4000 bytes' 'El guion significa "al menos estos bits". Sin guion, los permisos deben ser exactos.'
'En find, ¿qué diferencia hay entre -perm /6000 y -perm -6000?' '/ pide alguno de los bits; -, todos' '/ pide todos los bits; -, alguno' '/ busca carpetas; -, archivos' 'Ninguna' '/6000 encuentra SUID o SGID; -6000, solo los que tienen los dos.'
'¿Cómo activas el sticky bit en una carpeta sin cambiar el resto?' 'chmod +t carpeta' 'chmod +s carpeta' 'chmod 1000 carpeta' 'chmod u+t,g+s carpeta' 'chmod 1000 también lo activa, pero quita todos los demás permisos.'
'¿Qué ocurre en Linux con el SUID de un script de Bash?' 'El núcleo lo ignora' 'Se ejecuta como root' 'Se ejecuta como el dueño del script' 'Da error al ejecutarlo' 'Solo funciona en binarios, por seguridad. Para scripts se usa sudo.'
'Un archivo tiene permisos 4755 y ejecutas chmod 755 sobre él. ¿Qué pasa con el SUID?' 'Se quita' 'Se conserva' 'chmod da error' 'Se convierte en SGID' 'En archivos, el modo numérico lo sustituye todo. En carpetas, GNU chmod conserva SUID y SGID.'
'Con umask 077, ¿qué permisos tiene una carpeta nueva?' '700' '600' '077' '755' 'Las carpetas parten de 777 y los archivos de 666; umask quita sus bits.'
'¿Cómo quitas el SGID de una carpeta?' 'chmod g-s carpeta' 'chmod 755 carpeta' 'chmod -t carpeta' 'chmod o-s carpeta' 'En carpetas, GNU chmod 755 lo conserva: hay que quitarlo con g-s (o con 00755).'
'¿Qué diferencia hay entre una imagen y un contenedor de Docker?' 'La imagen es la plantilla; el contenedor nace de ella' 'El contenedor es la plantilla; la imagen nace de él' 'Ninguna: son dos nombres para lo mismo' 'La imagen está en marcha y el contenedor parado' 'De una misma imagen puedes arrancar muchos contenedores.'
'¿Qué muestra "docker ps -a"?' 'Todos los contenedores, también los parados' 'Solo los contenedores en marcha' 'Todas las imágenes' 'Los procesos de un contenedor' 'Sin -a solo salen los que están en marcha.'
'¿Qué hace la opción -p 8080:80 de docker run?' 'El puerto 8080 de tu equipo lleva al 80 del contenedor' 'El puerto 80 de tu equipo lleva al 8080 del contenedor' 'Abre los puertos del 80 al 8080' 'Limita el contenedor a 8080 conexiones' 'El orden es siempre equipo:contenedor.'
'Un contenedor escribe en un volumen con nombre y lo borras con docker rm. ¿Qué pasa con los datos?' 'Siguen en el volumen' 'Se borran con el contenedor' 'Pasan a la imagen' 'Se guardan en la papelera de Docker' 'Los volúmenes viven aparte. Los borra docker volume rm.'
'¿Qué hace "docker exec -it web sh"?' 'Abre una terminal en el contenedor web, ya en marcha' 'Crea un contenedor a partir de la imagen web' 'Reinicia el contenedor web' 'Copia un script dentro del contenedor web' 'exec trabaja sobre un contenedor en marcha; run crea uno nuevo.'
'En un Dockerfile, ¿qué diferencia hay entre RUN y CMD?' 'RUN actúa al construir la imagen; CMD, al arrancar el contenedor' 'RUN actúa al arrancar el contenedor; CMD, al construir la imagen' 'Ninguna' 'RUN es para Linux y CMD para Windows' 'Puede haber muchos RUN, pero solo cuenta el último CMD.'
'Un Dockerfile copia una contraseña con COPY y luego la borra con RUN rm. ¿Es seguro?' 'No: sigue en una capa anterior de la imagen' 'Sí: ya no está en la imagen' 'Sí, si se construye como root' 'No, porque RUN rm no funciona en Docker' 'Lo correcto es no copiarla: ponla en .dockerignore.'
'¿Dónde se encuentran por su nombre dos contenedores de Docker?' 'En una red creada con docker network create' 'En la red bridge por defecto' 'En cualquier red' 'Solo si comparten volumen' 'En la red por defecto solo se ven por su IP.'
'¿Qué hace "docker stop"?' 'Envía SIGTERM y, si no termina a tiempo, SIGKILL' 'Envía SIGKILL directamente' 'Congela el contenedor sin terminarlo' 'Detiene el contenedor y lo borra' 'El margen por defecto es de 10 segundos. docker kill no espera.'
'¿Para qué sirve la opción --rm de docker run?' 'Borra el contenedor cuando termina' 'Borra la imagen cuando termina' 'Borra un contenedor anterior con el mismo nombre' 'Impide que el contenedor borre archivos' 'Evita acumular contenedores parados al hacer pruebas.'
'En cron, ¿cuándo se ejecuta "30 2 * * 1"?' 'Los lunes a las 2:30' 'El día 1 de cada mes a las 2:30' 'Todos los días a las 2:30' 'Los lunes a las 14:30' 'Orden: minuto, hora, día del mes, mes y día de la semana.'
'En cron, ¿qué significa "*/10 * * * *"?' 'Cada 10 minutos' 'Cada 10 horas' 'En el minuto 10 de cada hora' 'Todos los días a las 10' 'El primer campo son los minutos, y */10 es de 10 en 10.'
'Un script funciona a mano pero falla en cron. ¿Cuál es la causa más típica?' 'Cron usa un PATH mínimo' 'Cron no puede ejecutar Bash' 'Cron solo ejecuta programas de root' 'Cron borra el script al terminar' 'Usa rutas completas y guarda la salida en un archivo para ver el error.'
'¿Qué diferencia hay entre "systemctl enable" y "systemctl start"?' 'enable lo activa para los próximos arranques; start lo inicia ahora' 'start lo activa para los próximos arranques; enable lo inicia ahora' 'Ninguna' 'enable instala el servicio y start lo desinstala' 'systemctl enable --now hace las dos cosas.'
'Cambias un archivo .service. ¿Qué orden hace que systemd lo vuelva a leer?' 'systemctl daemon-reload' 'systemctl enable' 'systemctl status' 'journalctl --rotate' 'Después hay que reiniciar el servicio para aplicar el cambio.'
'¿Qué muestra "journalctl -u nginx -f"?' 'Los registros de nginx, en directo' 'Los registros del usuario nginx' 'Solo los errores de nginx' 'Los archivos que usa nginx' '-u elige el servicio y -f sigue mostrando lo nuevo.'
'En /etc/shadow, ¿qué indica un ! en el campo de la contraseña?' 'No se puede entrar con contraseña' 'La cuenta no tiene contraseña' 'La contraseña ha caducado' 'El usuario es administrador' 'La cuenta puede seguir entrando por otras vías, como una clave SSH.'
'¿Por qué conviene editar sudoers con visudo?' 'Comprueba la sintaxis antes de guardar' 'Cifra el archivo' 'Es el único editor que puede abrirlo' 'Da permisos de root a tu usuario' 'Un error de sintaxis en sudoers te puede dejar sin sudo.'
'En /etc/fstab, ¿para qué sirve la opción nofail?' 'El arranque sigue aunque falte ese disco' 'Repara el disco si falla' 'Impide que el disco se llene' 'Monta el disco en solo lectura' 'Muy útil para discos externos o de red.'
'En logrotate, ¿qué significa "rotate 7"?' 'Conserva 7 copias antiguas' 'Rota cada 7 días' 'Rota al llegar a 7 MB' 'Divide el registro en 7 partes' 'La frecuencia va aparte: daily, weekly, monthly...'
'Para entrar por SSH con clave, ¿qué copias al servidor?' 'La clave pública (.pub)' 'La clave privada' 'Las dos claves' 'La frase de paso' 'La privada no sale nunca de tu equipo.'
'¿Qué permisos debe tener tu clave privada SSH?' '600' '644' '755' '666' 'Si otros pueden leerla, ssh se niega a usarla.'
'¿Qué hace "ssh-copy-id ana@srv"?' 'Añade tu clave pública a authorized_keys en srv' 'Copia tu clave privada a srv' 'Descarga las claves de srv' 'Crea el usuario ana en srv' 'También deja bien los permisos de la carpeta .ssh.'
'Al conectar por SSH sale "REMOTE HOST IDENTIFICATION HAS CHANGED!". ¿Qué haces primero?' 'Comprobar la huella nueva por otra vía' 'Borrar la clave antigua y entrar' 'Crear otra clave para tu usuario' 'Desactivar StrictHostKeyChecking' 'Puede ser una reinstalación o alguien que se hace pasar por el servidor.'
'¿Qué hace "ssh -J puente interno"?' 'Llega a interno pasando por puente' 'Copia los archivos de puente a interno' 'Conecta a los dos equipos a la vez' 'Entra en puente con el usuario interno' 'En el archivo de configuración se llama ProxyJump.'
'¿Qué hace "ssh -L 8080:localhost:80 srv"?' 'Tu puerto 8080 lleva al puerto 80 de srv' 'El puerto 8080 de srv lleva a tu puerto 80' 'Se conecta a srv por el puerto 8080' 'Limita la conexión a 8080 KB/s' 'Es un túnel: sirve para llegar a una web que solo escucha dentro de srv.'
'Si una opción se repite en la parte general de sshd_config, ¿cuál vale?' 'La primera' 'La última' 'Ninguna: da error' 'La más restrictiva' 'Por eso añadir la opción al final puede no servir de nada.'
'En iptables, ¿qué regla se aplica si varias coinciden con un paquete?' 'La primera que lo acepta o lo descarta' 'La última' 'La más concreta' 'Todas a la vez' 'Por eso las excepciones van antes que las reglas generales.'
'En un cortafuegos, ¿qué diferencia hay entre DROP y REJECT?' 'DROP descarta en silencio; REJECT responde que no' 'REJECT descarta en silencio; DROP responde que no' 'DROP solo vale para TCP' 'Ninguna' 'Con DROP, quien llama se queda esperando hasta agotar el tiempo.'
'¿Qué direcciones abarca 10.0.0.0/24?' 'De 10.0.0.0 a 10.0.0.255' 'De 10.0.0.0 a 10.0.0.24' 'De 10.0.0.0 a 10.255.255.255' 'De 10.0.0.0 a 10.0.255.255' '/24 fija los 24 primeros bits: los tres primeros números.'
'En nginx, ¿qué hace proxy_pass?' 'Pasa la petición a otro servidor' 'Guarda la respuesta en caché' 'Pide usuario y contraseña' 'Redirige al visitante a otra dirección' 'El visitante no lo nota: con una redirección sí vería cambiar la dirección.'
'¿Qué haces antes de aplicar un cambio en nginx?' 'nginx -t, para revisar la configuración' 'Reiniciar el equipo' 'Borrar los registros' 'nginx -s stop, para pararlo antes' 'Si está bien, systemctl reload nginx lo aplica sin cortar a nadie.'
'nginx tiene "location /img/ { root /srv/web; }". ¿Qué archivo sirve para /img/a.png?' '/srv/web/img/a.png' '/srv/web/a.png' '/img/a.png' '/srv/web/root/a.png' 'root añade la ruta entera. Con alias se sustituiría la parte de /img/.'
'nginx responde "502 Bad Gateway". ¿Qué suele pasar?' 'La aplicación que hay detrás no responde' 'El archivo pedido no existe' 'Falta la contraseña' 'El disco del visitante está lleno' 'nginx funciona, pero no puede hablar con lo que indica proxy_pass.'
'En un temporizador de systemd, ¿qué hace Persistent=true?' 'Lanza al encender lo que tocaba con el equipo apagado' 'Repite la tarea sin parar' 'Reinicia el servicio si falla' 'Guarda la salida de la tarea' 'cron, en cambio, se salta esa ejecución.'
'¿Qué servicio lanza copia.timer si no se indica otro?' 'copia.service' 'timers.target' 'cron.service' 'Todos los que se llamen copia' 'Se puede cambiar con Unit= en la sección [Timer].'
'¿Qué comando dice cuándo se lanzará cada temporizador de systemd?' 'systemctl list-timers' 'crontab -l' 'systemctl --failed' 'timedatectl' 'Muestra la próxima vez, la última y el servicio que lanza.'
'¿Qué hace el OOM killer de Linux?' 'Mata un proceso cuando no queda memoria' 'Libera espacio en el disco' 'Cierra los procesos sin usar' 'Limita la CPU de cada proceso' 'Queda escrito en dmesg o en journalctl -k.'
'Un proceso tiene mucha VSZ y poca RSS. ¿Cuánta memoria ocupa de verdad?' 'La que dice RSS' 'La que dice VSZ' 'La suma de las dos' 'La diferencia entre las dos' 'VSZ cuenta también lo reservado que nunca se ha usado.'
'En free -h, ¿qué columna dice cuánta memoria pueden usar programas nuevos?' 'available' 'free' 'shared' 'buff/cache' 'free es menor: no cuenta la caché, que Linux suelta cuando hace falta.'
'¿Qué hace git rebase main desde tu rama?' 'Vuelve a aplicar tus commits sobre lo último de main' 'Borra main y pone tu rama' 'Crea un commit que une las dos ramas' 'Descarta tus commits' 'La historia queda recta, pero tus commits cambian de hash.'
'¿Cuándo conviene NO usar git rebase ni git commit --amend?' 'Con commits que ya has compartido' 'Con commits de hoy' 'Si la rama tiene más de un commit' 'Si no hay conexión' 'Cambian los hashes, y quien ya los tenía se encuentra con dos historias.'
'git push dice "rejected (fetch first)". ¿Qué haces?' 'git pull, y después git push' 'git push --force' 'git init' 'Borrar la carpeta y empezar de nuevo' 'Alguien ha enviado antes que tú. Con --force borrarías su trabajo.'
'En Docker Compose, ¿qué espera depends_on con "condition: service_healthy"?' 'A que el otro servicio pase su healthcheck' 'A que el otro servicio termine' 'A que se descargue la imagen' 'A que el contenedor arranque' 'Sin condition solo espera a que arranque, que no es lo mismo que estar listo.'
'¿Qué añade -v a "docker compose down"?' 'Borra también los volúmenes' 'Muestra más detalles' 'Conserva los volúmenes' 'Comprueba la versión' 'Es decir, los datos. Sin -v se conservan.'
)
PREGUNTAS_POR_PARTIDA=10


anotar_respuesta() { programar_repaso "repaso.$1" "$2"; } # PREGUNTA ACERTADA(1/0)

# Llena PENDIENTES, NUEVAS y ADELANTADAS (vistas, pero aún no toca repasarlas).
clasificar_preguntas() {
  local i dia total=$((${#PREGUNTAS[@]} / 6))
  dia=$(hoy)
  PENDIENTES=() NUEVAS=() ADELANTADAS=()
  for ((i = 0; i < total; i++)); do
    if (( $(leer_punto "repaso.$i.caja") == 0 )); then NUEVAS+=("$i")
    elif (( $(leer_punto "repaso.$i.dia") <= dia )); then PENDIENTES+=("$i")
    else ADELANTADAS+=("$i"); fi
  done
}

# Lee a, b, c o d y deja 0-3 en LETRA. Devuelve 1 si el jugador sale.
leer_letra() {
  while true; do
    read -r -p 'Respuesta (a-d): ' LETRA || { echo; return 1; }
    case ${LETRA,,} in
      a) LETRA=0 ;; b) LETRA=1 ;; c) LETRA=2 ;; d) LETRA=3 ;;
      q) return 1 ;;
      *) mal "Escribe a, b, c o d."; continue ;;
    esac
    return 0
  done
}

# Muestra una pregunta y deja 1 o 0 en ACIERTO. Devuelve 1 si el jugador sale.
preguntar() { # PREGUNTA
  local b=$(($1 * 6)) resp opciones largo=0 letras=(a b c d)
  barajar "${PREGUNTAS[@]:b + 1:4}"
  opciones=("${BARAJADO[@]}")
  printf '\n%s%s%s\n\n' "$NEGRITA" "${PREGUNTAS[b]}" "$FIN"
  medir_pantalla
  for resp in "${opciones[@]}"; do if ((${#resp} > largo)); then largo=${#resp}; fi; done
  # Con flechas solo si cada respuesta cabe en una línea: ninguna debe verse cortada.
  if es_interactivo && ((largo < COLUMNAS - 12)); then
    nuevo_menu
    for resp in 0 1 2 3; do agregar "${letras[resp]}" "${opciones[resp]}"; done
    agregar q "${GRIS}Salir$FIN"
    # Sin nada marcado al empezar: Enter no responde por accidente.
    elegir '' || return 1
    if [[ $ELEGIDA == q ]]; then return 1; fi
    case $ELEGIDA in a) resp=0 ;; b) resp=1 ;; c) resp=2 ;; d) resp=3 ;; esac
  else
    printf '  a) %s\n  b) %s\n  c) %s\n  d) %s\n' "${opciones[@]}"
    leer_letra || return 1
    resp=$LETRA
  fi
  if [[ ${opciones[resp]} == "${PREGUNTAS[b + 1]}" ]]; then
    ACIERTO=1
    bien "¡Correcto!"
  else
    ACIERTO=0
    mal "Era: ${PREGUNTAS[b + 1]}"
  fi
  anotar_fallo "q.$1" "$ACIERTO"
  parrafo 2 "${PREGUNTAS[b + 5]}"
  explicar_mencionados "${PREGUNTAS[b]} ${PREGUNTAS[b + 1]}"
}

jugar_quiz() {
  local indices=() cola=() i n=0 puntos=0 historial=''
  # Primero lo que toca repasar, luego lo nuevo y, si falta, lo ya aprendido.
  clasificar_preguntas
  barajar "${PENDIENTES[@]}"; indices+=("${BARAJADO[@]}")
  barajar "${NUEVAS[@]}"; indices+=("${BARAJADO[@]}")
  barajar "${ADELANTADAS[@]}"; indices+=("${BARAJADO[@]}")
  indices=("${indices[@]:0:PREGUNTAS_POR_PARTIDA}")

  titulo "Quiz de comandos" "${#NUEVAS[@]} sin ver"
  echo "$PREGUNTAS_POR_PARTIDA preguntas, 10 puntos cada una. Escribe q para salir."
  echo "Para repasar hoy: ${#PENDIENTES[@]} · Nuevas: ${#NUEVAS[@]}"
  for i in "${indices[@]}"; do
    n=$((n + 1))
    marcador "Pregunta $n/$PREGUNTAS_POR_PARTIDA" "$puntos" "$historial" "$PREGUNTAS_POR_PARTIDA"
    preguntar "$i" || { aviso "Quiz abandonado."; return 1; }
    # Acertar antes de tiempo no alarga la espera: aún no demuestra memoria.
    if (( ! ACIERTO )) || [[ " ${ADELANTADAS[*]} " != *" $i "* ]]; then anotar_respuesta "$i" "$ACIERTO"; fi
    if (( ACIERTO )); then puntos=$((puntos + 10)); else cola+=("$i"); fi
    historial+="$ACIERTO"
  done
  if [[ -z ${SIN_RECORD:-} ]]; then
    pantalla_final Resultado "$puntos" $((PREGUNTAS_POR_PARTIDA * 10)) "$(leer_punto quiz)"
    guardar_max quiz "$puntos"
  else
    pantalla_final Resultado "$puntos" $((PREGUNTAS_POR_PARTIDA * 10))
  fi
  anotar_racha

  if (( ${#cola[@]} )); then echo; aviso "Ahora, tus fallos otra vez hasta que los aciertes (sin puntos)."; fi
  while (( ${#cola[@]} )); do
    i=${cola[0]}
    cola=("${cola[@]:1}")
    printf '\n%sRepaso de fallos · quedan %d%s\n' "$MAGENTA" $((${#cola[@]} + 1)) "$FIN"
    # Acertarla justo después de ver la respuesta no borra el fallo.
    SIN_FALLOS=1 preguntar "$i" || { aviso "Los fallos que quedan volverán en el próximo quiz."; return 0; }
    if (( ACIERTO )); then anotar_respuesta "$i" 1; else cola+=("$i"); fi
  done
  cerrar_partida
}
