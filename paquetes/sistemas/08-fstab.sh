# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Un disco nuevo (fstab)'
TEXTO='Han conectado un disco y hay que montarlo en cada arranque. discos.txt es la salida
de blkid, y sistema/etc/fstab tiene una línea por disco, con 6 campos:
    dispositivo  carpeta  tipo  opciones  dump  orden-de-revisión

Añade al final de sistema/etc/fstab el disco con la etiqueta (LABEL) "datos":
  - identificado por su UUID:  UUID=...   (sin comillas)
  - montado en /datos, con el tipo que indica discos.txt
  - opciones defaults,nofail  y después 0 y 2
No cambies las líneas que ya hay.'
COMANDOS=('cat|muestra los dos archivos' 'grep|encuentra la línea del disco "datos"' '>>|añade al FINAL de un archivo; con > lo borrarías' 'tail|muestra el final, para comprobarlo')
PISTAS=('Ojo: PARTUUID y UUID son distintos. Copia el que va tras UUID=, sin las comillas.'
  "echo 'UUID=EL_UUID /datos TIPO defaults,nofail 0 2' >> sistema/etc/fstab")
SOLUCION="linea=\$(grep 'LABEL=\"datos\"' discos.txt)
uuid=\$(sed 's/.* UUID=\"\\([^\"]*\\)\".*/\\1/' <<< \"\$linea\")
tipo=\$(sed 's/.* TYPE=\"\\([^\"]*\\)\".*/\\1/' <<< \"\$linea\")
echo \"UUID=\$uuid /datos \$tipo defaults,nofail 0 2\" >> sistema/etc/fstab"
LECCION='Sin nofail, un disco ausente puede impedir el arranque. Antes de reiniciar, prueba con mount -a (o findmnt --verify).'

id() { printf '%04x%04x-%04x-%04x' $RANDOM $RANDOM $RANDOM $RANDOM; }
preparar() {
  local uuid tipos=(ext4 xfs btrfs) tipo lineas=()
  mkdir -p sistema/etc
  uuid=$(id) tipo=${tipos[RANDOM % 3]}
  lineas=("/dev/sda1: LABEL=\"raiz\" UUID=\"$(id)\" TYPE=\"ext4\" PARTUUID=\"$(id)\""
    "/dev/sdb1: LABEL=\"datos\" UUID=\"$uuid\" TYPE=\"$tipo\" PARTUUID=\"$(id)\""
    "/dev/sdc1: LABEL=\"datos-viejos\" UUID=\"$(id)\" TYPE=\"ext3\" PARTUUID=\"$(id)\"")
  barajar "${lineas[@]}"
  printf '%s\n' "${BARAJADO[@]}" > discos.txt
  printf '# dispositivo carpeta tipo opciones dump revisión\nUUID=%s / ext4 defaults 0 1\n/swap.img none swap sw 0 0\n' "$(id)" > sistema/etc/fstab
  cp sistema/etc/fstab "$GB_ESTADO/fstab"
  echo "UUID=$uuid /datos $tipo defaults,nofail 0 2" > "$GB_ESTADO/linea"
}
comprobar() {
  local n
  n=$(wc -l < "$GB_ESTADO/fstab")
  existe sistema/etc/fstab || return 1
  cmp -s <(head -n "$n" sistema/etc/fstab) "$GB_ESTADO/fstab" || { mal 'Han cambiado las líneas que ya había. Usa "reiniciar".'; return 1; }
  [[ $(tail -n "+$((n + 1))" sistema/etc/fstab | awk 'NF {$1 = $1; print}') == "$(< "$GB_ESTADO/linea")" ]] || { mal 'La línea nueva no es correcta.'; return 1; }
}
