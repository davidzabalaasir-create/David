# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Quién manda aquí (grupos)'
TEXTO='Quien está en el grupo sudo puede hacerlo todo. Y se puede estar de dos formas:
  - En sistema/etc/group, en la lista del final:  sudo:x:27:ana,luis
  - En sistema/etc/passwd, con el 27 como grupo principal (la 4.ª columna).
La segunda se olvida a menudo, y es donde alguien se escondería.

Guarda en admins.txt los usuarios de sudo, de las dos formas, uno por línea, en
orden alfabético y sin repetir.'
COMANDOS=("grep '^sudo:'|busca la línea del grupo" 'cut -d: -f4|se queda con la cuarta columna' "tr , '\\n'|cambia cada coma por un salto de línea" "awk -F: '\$4 == 27'|filtra por el valor de una columna" 'sort -u|ordena y quita repetidos' '{ a; b; }|junta la salida de varios comandos')
PISTAS=('Saca cada lista por separado y júntalas con { orden1; orden2; } | sort -u'
  "La primera: grep '^sudo:' sistema/etc/group | cut -d: -f4 | tr , '\\n'. La segunda: awk -F: '\$4 == 27 {print \$1}' sistema/etc/passwd")
SOLUCION="{
  grep '^sudo:' sistema/etc/group | cut -d: -f4 | tr , '\\n'
  awk -F: '\$4 == 27 {print \$1}' sistema/etc/passwd
} | sort -u > admins.txt"
LECCION='En un sistema real, id USUARIO muestra todos sus grupos, y sudo -l -U USUARIO lo que puede hacer.'

preparar() {
  local n u=1000 g
  barajar ana bruno carla diego elena fran gema hugo
  mkdir -p sistema/etc
  {
    echo 'root:x:0:0:root:/root:/bin/bash'
    echo 'daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin'
    # 0 y 1: solo en group. 2: solo en passwd. 3: en los dos. El 27 de la 4 es su UID, no su grupo.
    for n in "${!BARAJADO[@]}"; do
      u=$((u + 1)) g=$u
      if ((n == 2 || n == 3)); then g=27; fi
      if ((n == 4)); then echo "${BARAJADO[n]}:x:27:$g::/home/${BARAJADO[n]}:/bin/bash"; continue; fi
      echo "${BARAJADO[n]}:x:$u:$g::/home/${BARAJADO[n]}:/bin/bash"
    done
  } > sistema/etc/passwd
  printf '%s\n' 'root:x:0:' 'adm:x:4:syslog' "sudo:x:27:${BARAJADO[0]},${BARAJADO[3]},${BARAJADO[1]}" \
    "sudoku:x:1100:${BARAJADO[5]},${BARAJADO[6]}" "web:x:1101:${BARAJADO[0]},${BARAJADO[7]}" > sistema/etc/group
  printf '%s\n' "${BARAJADO[@]:0:4}" | sort > "$GB_ESTADO/esperado"
}
comprobar() {
  existe admins.txt || return 1
  [[ $(< admins.txt) == "$(< "$GB_ESTADO/esperado")" ]] || { mal 'admins.txt no es correcto.'; return 1; }
}
