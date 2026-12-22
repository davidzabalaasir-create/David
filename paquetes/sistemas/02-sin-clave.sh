# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Cuentas sin contraseña (shadow)'
TEXTO='sistema/etc/shadow guarda las contraseñas cifradas en el 2.º campo (separado por ":"):
    nada     sin contraseña: ¡entra cualquiera!
    ! o *    bloqueada: no se puede entrar con contraseña
    $y$...   contraseña cifrada

  1. Guarda en abiertas.txt los nombres de las cuentas SIN contraseña.
  2. Bloquéalas en sistema/etc/shadow poniendo ! en ese campo. No cambies nada más.'
COMANDOS=("awk -F: '\$2 == \"\"'|elige las líneas con el 2.º campo vacío" 'sed -i|edita el propio archivo' 'sed s/::/:!:/|cambia la primera aparición de :: por :!:' '>|guarda la salida en un archivo')
PISTAS=('Con el 2.º campo vacío, la línea empieza por nombre::. Haz primero la lista y después el cambio.'
  "sed -i 's/^\\([^:]*\\)::/\\1:!:/' sistema/etc/shadow")
SOLUCION="awk -F: '\$2 == \"\" {print \$1}' sistema/etc/shadow > abiertas.txt
sed -i 's/^\\([^:]*\\)::/\\1:!:/' sistema/etc/shadow"
LECCION='En un sistema real nunca edites shadow a mano: passwd -l USUARIO bloquea la cuenta, y passwd -S muestra su estado.'

preparar() {
  local n i=0 clave
  mkdir -p sistema/etc
  : > "$GB_ESTADO/abiertas"
  barajar ana luis eva marta hugo ines pablo sara copias web
  for n in root "${BARAJADO[@]}"; do
    case $((i % 5)) in
      0 | 3) clave="\$y\$j9T\$$RANDOM$RANDOM\$$RANDOM" ;;
      1) clave='!' ;;
      2) clave=''; echo "$n" >> "$GB_ESTADO/abiertas" ;;
      4) clave='*' ;;
    esac
    # Otros campos vacíos (::) son normales y no deben tocarse.
    echo "$n:$clave:19$((RANDOM % 900 + 100)):0:99999:7:::"
    i=$((i + 1))
  done > sistema/etc/shadow
  awk -F: -v OFS=: '$2 == "" {$2 = "!"} {print}' sistema/etc/shadow > "$GB_ESTADO/shadow"
}
comprobar() {
  existe abiertas.txt || return 1
  [[ $(sort abiertas.txt) == "$(sort "$GB_ESTADO/abiertas")" ]] || { mal 'abiertas.txt no es correcto.'; return 1; }
  cmp -s sistema/etc/shadow "$GB_ESTADO/shadow" || { mal 'sistema/etc/shadow no ha quedado como se pide.'; return 1; }
}
