# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Tu llave (ssh-keygen)'
TEXTO='Entrar con contraseña es cómodo... también para quien la adivine. Una clave SSH son
dos archivos: la PRIVADA, que nunca sale de tu equipo, y la PÚBLICA (.pub), que se
copia en los servidores.

  1. Crea una clave de tipo ed25519 en .ssh/empresa, con el comentario ana@portatil
     y protegida con una frase de paso (la que quieras).
  2. Guarda la huella de la clave en huella.txt.

Usa siempre -f con la ruta: sin ella, ssh-keygen trabaja en tu carpeta .ssh real.'
COMANDOS=('ssh-keygen -t|crea un par de claves del tipo indicado (ed25519 es el recomendado)' '-f|en qué archivo guardarla' '-C|un comentario, para saber de quién es' '-N|la frase de paso; si no la pones, te la pregunta' 'ssh-keygen -lf|muestra la huella: un resumen corto para reconocer la clave' '>|guarda la salida en un archivo')
PISTAS=('Si no pones -N, ssh-keygen te pide la frase dos veces y no la muestra al escribirla.'
  'ssh-keygen -t ed25519 -f .ssh/empresa -C ana@portatil   y después   ssh-keygen -lf .ssh/empresa.pub > huella.txt')
SOLUCION="ssh-keygen -t ed25519 -f .ssh/empresa -C ana@portatil -N 'una frase larga'
ssh-keygen -lf .ssh/empresa.pub > huella.txt"
LECCION='La frase de paso protege la clave si te roban el portátil. Con ssh-agent la escribes una vez por sesión, y ssh-copy-id instala la pública en un servidor.'

preparar() { mkdir .ssh && chmod 700 .ssh; }
comprobar() {
  local copia=$GB_ESTADO/copia suya
  existe .ssh/empresa && existe .ssh/empresa.pub || return 1
  [[ $(awk '{print $1}' .ssh/empresa.pub) == ssh-ed25519 ]] || { mal 'La clave no es de tipo ed25519.'; return 1; }
  [[ $(cut -d' ' -f3- .ssh/empresa.pub) == ana@portatil ]] || { mal 'El comentario no es ana@portatil.'; return 1; }
  # Copiada sin su .pub, la huella sale de la propia clave privada.
  (umask 077; cat .ssh/empresa > "$copia")
  suya=$(huella "$copia")
  if ssh-keygen -y -P '' -f "$copia" > /dev/null 2>&1 < /dev/null; then rm -f "$copia"; mal 'La clave no tiene frase de paso.'; return 1; fi
  rm -f "$copia"
  [[ -n $suya && $suya == "$(huella .ssh/empresa.pub)" ]] || { mal 'La clave pública y la privada no son pareja.'; return 1; }
  existe huella.txt || return 1
  grep -qF -- "$suya" huella.txt || { mal 'huella.txt no tiene la huella de tu clave.'; return 1; }
}
