# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Cerrar la puerta (sshd_config)'
TEXTO='sshd_config es la configuración del SERVIDOR SSH. Cámbiala para que:
  - root no pueda entrar                      PermitRootLogin no
  - no se admitan contraseñas, solo claves    PasswordAuthentication no
  - solo puedan entrar ana y eva              AllowUsers ana eva

Dos trampas: si una opción se repite, vale la PRIMERA; y lo que va después de una línea
Match solo se aplica a ese caso. No cambies el bloque Match del final.'
COMANDOS=('cat|muestra el archivo' 'nano sshd_config|edítalo (o vim, el que prefieras)' "sed -i 's/^A.*/B/'|cambia la línea que empieza por A" "sed -i '1i TEXTO'|inserta una línea al principio" 'sshd -t -f|en un servidor, comprueba la sintaxis del archivo')
PISTAS=('Una línea que empieza por # es un comentario: no cuenta. Y añadir al final no sirve: caería dentro de Match.'
  "sed -i -e 's/^PermitRootLogin.*/PermitRootLogin no/' -e '1i AllowUsers ana eva' sshd_config   y lo mismo con las contraseñas.")
SOLUCION="sed -i -e 's/^PermitRootLogin.*/PermitRootLogin no/' -e 's/^PasswordAuthentication.*/PasswordAuthentication no/' sshd_config
sed -i '1i AllowUsers ana eva' sshd_config"
LECCION='Al aplicarlo: sshd -t, luego systemctl reload ssh, y prueba a entrar desde OTRA terminal antes de cerrar la que tienes abierta.'

preparar() {
  cat > sshd_config << 'FIN'
# Configuración del servidor SSH
Port 22
#PermitRootLogin no
PermitRootLogin yes
#PasswordAuthentication no
PasswordAuthentication yes
X11Forwarding no
Subsystem sftp internal-sftp

# Las copias de seguridad solo pueden usar sftp
Match User copias
    ForceCommand internal-sftp
    PermitTTY no
FIN
  limpio sshd_config | sed -n '/^Match/,$p' > "$GB_ESTADO/match"
}
comprobar() {
  local general o suyo
  existe sshd_config || return 1
  # "Opción=valor" y mayúsculas distintas también valen en SSH.
  general=$(limpio sshd_config | sed -e '/^[Mm][Aa][Tt][Cc][Hh][ =]/,$d' -e 's/ *= */ /')
  for o in 'permitrootlogin no' 'passwordauthentication no' 'port 22' 'x11forwarding no' 'subsystem sftp internal-sftp'; do
    suyo=$(awk -v o="${o%% *}" 'tolower($1) == o {$1 = ""; print substr($0, 2); exit}' <<< "$general" | tr -d '"')
    [[ $suyo == "${o#* }" ]] || { mal "Fuera de Match, ${o%% *} vale \"${suyo:-nada}\" y debería ser \"${o#* }\"."; return 1; }
  done
  suyo=$(awk 'tolower($1) == "allowusers" {for (i = 2; i <= NF; i++) print $i}' <<< "$general" | sort -u | tr '\n' ' ')
  [[ $suyo == 'ana eva ' ]] || { mal "AllowUsers debe permitir solo a ana y eva (ahora: ${suyo:-nadie en la parte general})."; return 1; }
  [[ $(limpio sshd_config | sed -n '/^Match/,$p') == "$(< "$GB_ESTADO/match")" ]] || { mal 'El bloque Match ha cambiado.'; return 1; }
}
