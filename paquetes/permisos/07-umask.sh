# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Nacer con los permisos justos (umask)'
TEXTO='guardar.sh escribe una clave en un archivo y DESPUÉS le quita permisos con chmod.
Durante un instante, cualquiera puede leerla.

Cambia guardar.sh para que el archivo nazca ya con permisos 600, sin usar chmod.
Uso: ./guardar.sh ARCHIVO'
COMANDOS=('umask 077|lo que se cree después nace solo para ti'
  'chmod 600|lectura y escritura solo para el dueño'
  'stat -c %a|da los permisos en octal, para comprobarlo')
PISTAS=('umask indica qué permisos se QUITAN a lo que se crea. Los archivos parten de 666.'
  'Sustituye el chmod por  umask 077  antes de escribir el archivo.')
SOLUCION='cat > guardar.sh << "FIN"
#!/bin/bash
umask 077
echo "clave secreta" > "$1"
FIN'
LECCION='Pon umask 077 al principio de cualquier script que maneje secretos. mktemp ya crea sus archivos con 600.'

preparar() {
  printf '%s\n' '#!/bin/bash' 'echo "clave secreta" > "$1"' 'chmod 600 "$1"' > guardar.sh
  chmod 755 guardar.sh
}
comprobar() {
  local f=$GB_ESTADO/clave
  [[ -x guardar.sh ]] || { mal 'guardar.sh no existe o no es ejecutable.'; return 1; }
  if grep -vE '^[[:space:]]*#' guardar.sh | grep -q chmod; then mal 'guardar.sh todavía usa chmod.'; return 1; fi
  rm -f "$f"
  (umask 022; timeout 5 ./guardar.sh "$f" > /dev/null 2>&1 < /dev/null)
  [[ $(cat "$f" 2> /dev/null) == 'clave secreta' ]] || { mal 'guardar.sh ya no guarda la clave.'; return 1; }
  [[ $(modo "$f") == 600 ]] || { mal "El archivo nace con permisos $(modo "$f"), no 600."; return 1; }
}
