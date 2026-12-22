# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='El permiso justo (sudoers)'
TEXTO='Ana solo necesita reiniciar nginx, no ser root para todo. Las reglas de sudo son:
    usuario  equipos=(como quién)  opciones: comando con su ruta completa

Escribe sudoers-ana para que ana, en cualquier equipo (ALL) y como root, pueda
ejecutar SOLO este comando sin que le pida contraseña (NOPASSWD):
    /usr/bin/systemctl restart nginx
Además, el archivo debe tener permisos 440.'
COMANDOS=('echo ... > sudoers-ana|escribe la regla en el archivo' 'chmod 440|solo lectura para el dueño y el grupo' 'visudo -cf|comprueba la sintaxis de un archivo de sudo')
PISTAS=('La regla empieza por ana ALL=(root) y sigue con NOPASSWD:'
  'ana ALL=(root) NOPASSWD: /usr/bin/systemctl restart nginx')
SOLUCION="echo 'ana ALL=(root) NOPASSWD: /usr/bin/systemctl restart nginx' > sudoers-ana
chmod 440 sudoers-ana"
LECCION='Edita siempre con visudo: un error de sintaxis te puede dejar sin sudo. Y evita comandos que abren un shell (vim, less).'

preparar() { :; }
comprobar() {
  local regla
  existe sudoers-ana || return 1
  regla=$(limpio sudoers-ana | sed -e 's/ *\([=:]\) */\1/g' -e 's/( *root *)/(root)/' -e 's/) */)/')
  [[ $regla == 'ana ALL=(root)NOPASSWD:/usr/bin/systemctl restart nginx' ]] || { mal 'La regla no es exactamente la que se pide.'; return 1; }
  [[ $(modo sudoers-ana) == 440 ]] || { mal "sudoers-ana tiene permisos $(modo sudoers-ana), no 440."; return 1; }
}
