# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Quién tiene llave (authorized_keys)'
TEXTO='En el servidor, .ssh/authorized_keys tiene una clave pública por línea: quien esté
ahí puede entrar. Hoy hay cambios en el equipo:

  1. Eva empieza hoy: añade su clave, que está en eva.pub.
  2. luis@taller se ha ido: quita su clave. Las demás deben seguir.
  3. Los permisos están mal, y SSH ignora el archivo por seguridad. Deben ser
     700 en .ssh y 600 en .ssh/authorized_keys.'
COMANDOS=('cat >>|añade el contenido de un archivo al FINAL de otro; con > lo borrarías' "sed -i '/texto/d'|borra del archivo las líneas que contienen el texto" 'chmod 700|carpeta en la que solo entra su dueño' 'chmod 600|archivo que solo lee y escribe su dueño' 'ls -la|muestra los permisos, también de lo oculto')
PISTAS=('Cuidado: hay nombres parecidos. Busca el comentario entero, luis@taller, al final de la línea.'
  "sed -i '/ luis@taller\$/d' .ssh/authorized_keys   y   cat eva.pub >> .ssh/authorized_keys")
SOLUCION="sed -i '/ luis@taller\$/d' .ssh/authorized_keys
cat eva.pub >> .ssh/authorized_keys
chmod 700 .ssh
chmod 600 .ssh/authorized_keys"
LECCION='Si SSH te pide contraseña aunque tengas la clave puesta, lo primero que hay que mirar son estos permisos.'

preparar() {
  local n lineas=()
  mkdir .ssh
  for n in ana@portatil luis@taller luisa@oficina copias@nas luis@taller-norte; do lineas+=("$(clave_falsa "$n")"); done
  barajar "${lineas[@]}"
  printf '%s\n' "${BARAJADO[@]}" > .ssh/authorized_keys
  clave_falsa eva@casa > eva.pub
  { grep -v ' luis@taller$' .ssh/authorized_keys; cat eva.pub; } | sort > "$GB_ESTADO/claves"
  chmod 775 .ssh
  chmod 664 .ssh/authorized_keys
}
comprobar() {
  local f=.ssh/authorized_keys
  existe $f || return 1
  if grep -q ' luis@taller$' $f; then mal 'luis@taller todavía puede entrar.'; return 1; fi
  grep -qxF -- "$(< eva.pub)" $f || { mal 'La clave de Eva no está, o no está entera en su propia línea.'; return 1; }
  [[ $(grep . $f | sort) == "$(< "$GB_ESTADO/claves")" ]] || { mal 'Sobra o falta alguna otra clave.'; return 1; }
  [[ $(modo .ssh) == 700 ]] || { mal ".ssh tiene permisos $(modo .ssh), no 700."; return 1; }
  [[ $(modo $f) == 600 ]] || { mal "authorized_keys tiene permisos $(modo $f), no 600."; return 1; }
}
