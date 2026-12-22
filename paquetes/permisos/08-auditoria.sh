# shellcheck shell=bash disable=SC2034
NOMBRE='Auditoría final (carpetas abiertas)'
TEXTO='En servidor/ hay carpetas donde cualquiera puede escribir. Algunas ya tienen
sticky bit y otras no.

  1. Guarda en abiertas.txt las carpetas en las que pueden escribir otros y que NO
     tienen sticky bit, una por línea (servidor/...).
  2. Añádeles el sticky bit, sin cambiar nada más.'
COMANDOS=('find -perm -0002|que cualquiera pueda escribir'
  '! -perm -1000|que NO tenga sticky bit'
  'chmod +t|añade el sticky bit'
  '>|guarda la salida en un archivo')
PISTAS=('Combina dos condiciones -perm; con ! delante se niega la que va después.'
  'find servidor -type d -perm -0002 ! -perm -1000   (guárdalo ANTES de usar chmod +t)')
SOLUCION='find servidor -type d -perm -0002 ! -perm -1000 > abiertas.txt
find servidor -type d -perm -0002 ! -perm -1000 -exec chmod +t {} +'
LECCION='Es una comprobación clásica de las guías de seguridad: toda carpeta abierta a todos debe tener sticky bit.'

preparar() {
  mkdir -p servidor/{tmp,cache,web,subidas,privado} 'servidor/web/fotos nuevas'
  con_modo 666 servidor/web/abierto.txt
  chmod 755 servidor servidor/web
  chmod 1777 servidor/tmp
  chmod 777 servidor/cache
  chmod 773 servidor/subidas
  chmod 700 servidor/privado
  chmod 2777 'servidor/web/fotos nuevas'
  printf '%s\n' servidor/cache servidor/subidas 'servidor/web/fotos nuevas' > "$GB_ESTADO/esperado"
  foto_modos servidor | sed -e 's/^777 /1777 /' -e 's/^773 /1773 /' -e 's/^2777 /3777 /' > "$GB_ESTADO/modos"
}
comprobar() {
  [[ -f abiertas.txt ]] || { mal 'No encuentro abiertas.txt.'; return 1; }
  [[ $(LC_ALL=C sort abiertas.txt) == "$(< "$GB_ESTADO/esperado")" ]] || { mal 'abiertas.txt no es correcto.'; return 1; }
  [[ $(foto_modos servidor) == "$(< "$GB_ESTADO/modos")" ]] || { mal 'Los permisos de servidor/ no han quedado como se pide.'; return 1; }
}
