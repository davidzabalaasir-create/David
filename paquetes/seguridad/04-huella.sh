# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='¿Es quien dice ser? (known_hosts)'
TEXTO='Al conectar con web.punta sale "REMOTE HOST IDENTIFICATION HAS CHANGED!". Puede ser
que lo hayan reinstalado... o que alguien se esté haciendo pasar por él.

Elvira te confirma por teléfono que lo reinstaló, y te dicta la huella de la clave
nueva: está en huella-buena.txt. En claves/ hay tres claves, y solo una es la suya.

  1. Averigua qué archivo de claves/ tiene esa huella.
  2. En known_hosts, borra la clave antigua de web.punta (y ninguna más).
  3. Añade la buena, con este formato:  web.punta ssh-ed25519 AAAA...

Usa siempre -f known_hosts: sin -f, ssh-keygen cambiaría tu archivo real.'
COMANDOS=('ssh-keygen -lf|muestra la huella de una clave' 'ssh-keygen -R|borra de known_hosts las claves de un servidor' '-f|sobre qué archivo trabajar' 'cut -d" " -f1,2|se queda con las dos primeras columnas' '>>|añade al final de un archivo')
PISTAS=('Mira las tres huellas:  for c in claves/*.pub; do echo $c; ssh-keygen -lf $c; done'
  'ssh-keygen -R web.punta -f known_hosts   y después   echo "web.punta $(cut -d" " -f1,2 claves/N.pub)" >> known_hosts')
SOLUCION='for c in claves/*.pub; do if ssh-keygen -lf "$c" | grep -qF "$(cat huella-buena.txt)"; then buena=$c; fi; done
ssh-keygen -R web.punta -f known_hosts
echo "web.punta $(cut -d" " -f1,2 "$buena")" >> known_hosts'
LECCION='Nunca borres la clave antigua sin comprobar antes la nueva por otra vía: ese aviso es justo lo que te protege de un impostor.'

preparar() {
  local i buena=$((RANDOM % 3 + 1)) lineas=()
  mkdir claves
  for i in 1 2 3; do
    ssh-keygen -q -t ed25519 -N '' -C "clave $i" -f "$GB_ESTADO/k$i" < /dev/null || return 1
    mv "$GB_ESTADO/k$i.pub" "claves/$i.pub"
  done
  huella "claves/$buena.pub" > huella-buena.txt
  cut -d' ' -f1,2 "claves/$buena.pub" > "$GB_ESTADO/buena"
  # Claves con formato válido: ssh-keygen avisaría de las inventadas.
  for i in web.punta correo.punta web.punta-norte copias.punta; do
    rm -f "$GB_ESTADO/v" "$GB_ESTADO/v.pub"
    ssh-keygen -q -t ed25519 -N '' -f "$GB_ESTADO/v" < /dev/null || return 1
    lineas+=("$i $(cut -d' ' -f1,2 "$GB_ESTADO/v.pub")")
  done
  rm -f "$GB_ESTADO"/v "$GB_ESTADO"/v.pub "$GB_ESTADO"/k?
  barajar "${lineas[@]}"
  printf '%s\n' "${BARAJADO[@]}" > known_hosts
  { grep -v '^web\.punta ' known_hosts; echo "web.punta $(< "$GB_ESTADO/buena")"; } | sort > "$GB_ESTADO/esperado"
}
comprobar() {
  local suyas
  existe known_hosts || return 1
  suyas=$(awk '$1 == "web.punta" {print $2, $3}' known_hosts)
  [[ -n $suyas ]] || { mal 'known_hosts no tiene ninguna clave de web.punta.'; return 1; }
  [[ $(wc -l <<< "$suyas") -eq 1 ]] || { mal 'web.punta tiene más de una clave: la antigua sigue ahí.'; return 1; }
  [[ $suyas == "$(< "$GB_ESTADO/buena")" ]] || { mal 'La clave de web.punta no es la que confirmó Elvira.'; return 1; }
  [[ $(awk 'NF {print $1, $2, $3}' known_hosts | sort) == "$(< "$GB_ESTADO/esperado")" ]] || { mal 'Han cambiado las claves de otros servidores.'; return 1; }
}
