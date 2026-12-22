# shellcheck shell=bash disable=SC2034
NOMBRE='A la caza del SUID (find -perm)'
TEXTO='Un programa con SUID se ejecuta con los permisos de su DUEÑO, no con los tuyos.
Así puede passwd cambiar tu contraseña:  ls -l /usr/bin/passwd
Por eso, lo primero en una auditoría es saber qué archivos lo tienen.

Guarda en suid.txt las rutas (sistema/...) de los archivos con SUID, una por línea.
Los que solo tienen SGID no cuentan.'
COMANDOS=('find -type f|encuentra solo archivos'
  '-perm -4000|que tengan al menos el bit SUID (4000)'
  '>|guarda la salida en un archivo')
PISTAS=('En find -perm, un guion delante significa "que tenga al menos estos bits".'
  'find sistema -type f -perm -4000')
SOLUCION='find sistema -type f -perm -4000 > suid.txt'
LECCION='En un sistema real: find / -xdev -type f -perm -4000 2>/dev/null. Compara la lista cada cierto tiempo.'

preparar() {
  local i f
  mkdir -p sistema/bin sistema/opt/app 'sistema/mis cosas'
  for i in {1..20}; do con_modo 755 "sistema/bin/prog$i"; done
  con_modo 2755 sistema/bin/correo sistema/opt/app/juego
  con_modo 744 sistema/bin/suid_falso
  barajar {1..20}
  for i in "${BARAJADO[@]:0:3}"; do chmod 4755 "sistema/bin/prog$i"; done
  con_modo 4711 sistema/opt/app/.ayudante
  con_modo 6755 'sistema/mis cosas/doble permiso'
  con_modo 4644 sistema/opt/app/sin_x
  for f in "${BARAJADO[@]:0:3}"; do echo "sistema/bin/prog$f"; done > "$GB_ESTADO/lista"
  printf '%s\n' sistema/opt/app/.ayudante 'sistema/mis cosas/doble permiso' sistema/opt/app/sin_x >> "$GB_ESTADO/lista"
  sort "$GB_ESTADO/lista" > "$GB_ESTADO/esperado"
}
comprobar() {
  [[ -f suid.txt ]] || { mal 'No encuentro suid.txt.'; return 1; }
  [[ $(sort suid.txt) == "$(< "$GB_ESTADO/esperado")" ]] || { mal 'suid.txt no es correcto: sobran o faltan archivos.'; return 1; }
}
