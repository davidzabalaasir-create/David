# shellcheck shell=bash disable=SC2034
NOMBRE='La carpeta del equipo (SGID)'
TEXTO='Un equipo comparte equipo/. Con SGID en una carpeta, lo que se crea dentro
hereda el grupo de la carpeta, y no el de quien lo crea.

En equipo/ y en todas sus subcarpetas:
  - dueño y grupo: todos los permisos
  - otros: ninguno
  - SGID activado
No cambies los permisos de los archivos.'
COMANDOS=('find -type d|encuentra solo carpetas'
  '-exec ... {} +|ejecuta un comando sobre todo lo encontrado'
  'chmod 2770|el 2 es SGID; 770, todo para dueño y grupo'
  'chmod g+s|añade solo SGID')
PISTAS=('SGID es la cifra 2, delante. Y find -type d encuentra solo carpetas.'
  'find equipo -type d -exec chmod 2770 {} +')
SOLUCION='find equipo -type d -exec chmod 2770 {} +'
LECCION='Las subcarpetas nuevas heredan también el SGID, pero las que ya existían no: por eso hace falta find.'

preparar() {
  mkdir -p equipo/docs/2026 'equipo/mis planos'
  con_modo 640 equipo/leeme.txt equipo/docs/acta.txt
  find equipo -type d -exec chmod 755 {} +
}
comprobar() {
  local d
  for d in equipo equipo/docs equipo/docs/2026 'equipo/mis planos'; do tiene_modo "$d" 2770 || return 1; done
  for d in equipo/leeme.txt equipo/docs/acta.txt; do tiene_modo "$d" 640 || return 1; done
}
