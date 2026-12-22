# shellcheck shell=bash disable=SC2034
NOMBRE='SUID peligrosos (chmod u-s)'
TEXTO='Un archivo con SUID o SGID que otros pueden MODIFICAR es un regalo para un
atacante: podría meter en él su propio código.

En sistema/, quita SUID y SGID a los archivos que los tengan Y que pueda escribir
el grupo o cualquiera. No cambies ningún otro permiso, ni toques los demás archivos.'
COMANDOS=('find -perm /6000|que tengan SUID o SGID, alguno de los dos'
  'find -perm /022|que pueda escribir el grupo o cualquiera'
  'chmod u-s,g-s|quita SUID y SGID sin tocar lo demás')
PISTAS=('En find -perm, una barra delante significa "que tenga alguno de estos bits".'
  'find sistema -type f -perm /6000 -perm /022   y después chmod ug-s')
SOLUCION='find sistema -type f -perm /6000 -perm /022 -exec chmod ug-s {} +'
LECCION='-perm -022 exige los dos bits; -perm /022, al menos uno. Confundirlos deja agujeros sin ver.'

preparar() {
  mkdir -p sistema/bin
  con_modo 4755 sistema/bin/seguro1
  con_modo 2755 sistema/bin/seguro2
  con_modo 777 sistema/bin/normal
  con_modo 4777 sistema/bin/peligro1
  con_modo 2775 'sistema/bin/peligro 2'
  con_modo 6757 sistema/bin/peligro3
  chmod 755 sistema sistema/bin
  foto_modos sistema | sed -e 's/^4777 /777 /' -e 's/^2775 /775 /' -e 's/^6757 /757 /' > "$GB_ESTADO/esperado"
}
comprobar() {
  local linea ruta
  while IFS= read -r linea; do
    ruta=${linea#* }
    [[ -e $ruta ]] || { mal "Falta $ruta. Usa \"reiniciar\"."; return 1; }
    [[ $(modo "$ruta") == "${linea%% *}" ]] || { mal "$ruta tiene $(modo "$ruta"): no es lo que se pide."; return 1; }
  done < "$GB_ESTADO/esperado"
}
