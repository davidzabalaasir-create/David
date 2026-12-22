# shellcheck shell=bash disable=SC2034
NOMBRE='Leer los permisos especiales'
TEXTO='Además de rwx hay tres permisos especiales, y en octal van en una cifra DELANTE:
    4  SUID    el programa se ejecuta con los permisos de su dueño    -rws
    2  SGID    lo mismo con el grupo; en carpetas, se hereda el grupo drwxrws
    1  sticky  en una carpeta, solo el dueño de un archivo lo borra   drwxrwxrwt
En ls, la letra sustituye a la x. Si es MAYÚSCULA (S, T), debajo no hay x.

modos.txt tiene 6 permisos en formato ls. Guarda en octal.txt su valor en octal
con 4 cifras, uno por línea y en el mismo orden. Ejemplo: -rwsr-xr-x es 4755.'
COMANDOS=('ls -l|lista archivos con sus permisos'
  'stat -c %a|da los permisos de un archivo en octal'
  'printf|escribe un texto con formato'
  'nano|editor de texto sencillo (o vim, el que prefieras)')
PISTAS=('Suma por separado: los especiales (4, 2, 1) y después dueño, grupo y otros. s y t cuentan también como x.'
  'S y T suman el permiso especial, pero no la x: -rwSr--r-- es 4644.')
SOLUCION="printf '%s\n' 4755 2775 1777 4644 2751 3770 > octal.txt"
LECCION='stat -c "%a %n" archivo te da el octal directamente, sin tener que descifrar las letras.'

preparar() {
  printf '%s\n' -rwsr-xr-x drwxrwsr-x drwxrwxrwt -rwSr--r-- -rwxr-s--x drwxrws--T > modos.txt
}
comprobar() {
  local bien_=(4755 2775 1777 4644 2751 3770) modos suyo i
  [[ -f octal.txt ]] || { mal 'No encuentro octal.txt.'; return 1; }
  mapfile -t modos < modos.txt
  mapfile -t suyo < <(awk 'NF {print $1}' octal.txt)
  ((${#suyo[@]} == 6)) || { mal "octal.txt debe tener 6 líneas y tiene ${#suyo[@]}."; return 1; }
  for i in "${!bien_[@]}"; do
    [[ ${suyo[i]} == "${bien_[i]}" ]] || { mal "La línea $((i + 1)) (${modos[i]}) no es ${suyo[i]}."; return 1; }
  done
}
