# shellcheck shell=bash disable=SC2034
NOMBRE='El buzón de todos (sticky bit)'
TEXTO='En una carpeta donde todos pueden escribir, cualquiera puede borrar los archivos
de los demás. El sticky bit lo impide: solo borra el dueño del archivo (o el de
la carpeta, o root). Es lo que protege /tmp: míralo con  ls -ld /tmp

Haz que buzon/ permita leer, escribir y entrar a todo el mundo, con sticky bit.'
COMANDOS=('ls -ld|muestra los permisos de una carpeta, no los de su contenido'
  'chmod 1777|el 1 es el sticky bit; 777, todos los permisos para todos'
  'chmod +t|añade solo el sticky bit')
PISTAS=('Todos los permisos son 777. El sticky bit es la cifra 1, delante.'
  'chmod 1777 buzon   (o chmod a=rwx,+t buzon)')
SOLUCION='chmod 1777 buzon'
LECCION='Una carpeta con 777 y sin sticky bit es casi siempre un error: cualquiera puede borrar lo de otros.'

preparar() { mkdir buzon && chmod 755 buzon; }
comprobar() { tiene_modo buzon 1777; }
