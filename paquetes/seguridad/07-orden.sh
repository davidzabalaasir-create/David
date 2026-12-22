# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='El orden importa (iptables)'
TEXTO='Un cortafuegos lee sus reglas de arriba abajo y aplica la PRIMERA que coincide. El
archivo reglas.v4 tiene las reglas correctas, pero mal ordenadas, y pasan dos cosas:
  - la dirección bloqueada (la de la regla con -s) todavía puede entrar por SSH
  - la web (puertos 80 y 443) no responde a nadie

Arréglalo solo moviendo líneas: no quites, añadas ni cambies ninguna.
Es un archivo de práctica: no toca el cortafuegos de tu equipo.'
COMANDOS=('nano reglas.v4|edita el archivo: Ctrl+K corta una línea y Ctrl+U la pega' '-A INPUT|regla para lo que ENTRA en el equipo' '-s|de qué dirección viene' '-p tcp --dport|a qué puerto va' '-j ACCEPT|deja pasar' '-j DROP|descarta sin responder' ':INPUT DROP|qué hacer si no coincide ninguna regla')
PISTAS=('Lo más concreto va antes que lo general. ¿Qué regla corta TODO el tráfico tcp?'
  'La regla con -s debe quedar antes que la del puerto 22, y "-p tcp -j DROP" la última, justo antes de COMMIT.')
SOLUCION="bloqueo=\$(grep -e '-s ' reglas.v4)
sed -i -e '/-s /d' -e '/-p tcp -j DROP/d' reglas.v4
sed -i -e \"s|^-A INPUT -i lo.*|\$bloqueo\\n&|\" -e 's|^COMMIT|-A INPUT -p tcp -j DROP\\n&|' reglas.v4"
LECCION='En un equipo real, iptables -L INPUT -n -v --line-numbers muestra el orden y cuántas veces se ha usado cada regla.'

preparar() {
  local malo=203.0.113.$((RANDOM % 200 + 20))
  cat > reglas.v4 << FIN
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -p tcp --dport 22 -j ACCEPT
-A INPUT -p tcp -j DROP
-A INPUT -s $malo -j DROP
-A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
COMMIT
FIN
  echo "$malo" > "$GB_ESTADO/malo"
  limpio reglas.v4 | sort > "$GB_ESTADO/reglas"
}
comprobar() {
  local malo
  malo=$(< "$GB_ESTADO/malo")
  existe reglas.v4 || return 1
  [[ $(limpio reglas.v4 | sort) == "$(< "$GB_ESTADO/reglas")" ]] || { mal 'Las reglas ya no son las mismas: solo hay que moverlas.'; return 1; }
  leer_reglas reglas.v4 || return 1
  prueba_paso no "SSH desde $malo" eth0 tcp "$malo" 22 NEW &&
    prueba_paso no "la web desde $malo" eth0 tcp "$malo" 443 NEW &&
    prueba_paso si 'la web (80)' eth0 tcp 198.51.100.7 80 NEW &&
    prueba_paso si 'la web (443)' eth0 tcp 198.51.100.7 443 NEW &&
    prueba_paso si 'SSH desde otra dirección' eth0 tcp 198.51.100.7 22 NEW &&
    prueba_paso si 'las respuestas a lo que pide el equipo' eth0 tcp 198.51.100.7 40000 ESTABLISHED &&
    prueba_paso si 'lo que el equipo se envía a sí mismo' lo tcp 127.0.0.1 5432 NEW
}
