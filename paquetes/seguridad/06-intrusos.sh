# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Han entrado (auth.log)'
TEXTO='auth.log guarda los intentos de entrar por SSH. Muchas direcciones prueban contraseñas
sin éxito, y a veces un compañero se equivoca una o dos veces. Lo grave es otra cosa:
una dirección que falla muchas veces y al final ACIERTA.

Guarda en intrusos.txt las direcciones IP con más de 10 fallos ("Failed password")
que además han conseguido entrar ("Accepted password"), una por línea.'
COMANDOS=('grep|se queda con las líneas que contienen un texto' "grep -oE 'from [0-9.]+'|muestra solo ese trozo de la línea" 'uniq -c|cuenta las líneas repetidas seguidas (antes, sort)' "awk '\$1 > 10'|elige las líneas cuya primera columna pasa de 10" 'comm -12|muestra solo lo que está en dos listas ordenadas')
PISTAS=('Haz dos listas ordenadas, una con las que fallan mucho y otra con las que han entrado, y mira qué tienen en común.'
  "grep 'Failed password' auth.log | grep -oE 'from [0-9.]+' | sort | uniq -c | awk '\$1 > 10 {print \$3}' | sort > fallan.txt")
SOLUCION="grep 'Failed password' auth.log | grep -oE 'from [0-9.]+' | sort | uniq -c | awk '\$1 > 10 {print \$3}' | sort > fallan.txt
grep 'Accepted password' auth.log | grep -oE 'from [0-9.]+' | cut -d' ' -f2 | sort -u > entran.txt
comm -12 fallan.txt entran.txt > intrusos.txt"
LECCION='fail2ban hace esto solo: bloquea a quien falla demasiado. Pero si alguien ya ha entrado, hay que aislar el equipo y cambiar todas las claves.'

preparar() {
  local i j ip fallos entra lineas=() ips=()
  : > "$GB_ESTADO/intrusos"
  for i in {1..12}; do ips+=("203.0.113.$((i * 20 + RANDOM % 9))"); done
  for i in "${!ips[@]}"; do
    ip=${ips[i]}
    case $((i % 4)) in
      0) fallos=$((25 + RANDOM % 20)) entra=0 ;;
      1) fallos=$((RANDOM % 3)) entra=1 ;;
      2) fallos=$((8 + RANDOM % 3)) entra=1 ;;
      3) fallos=$((12 + RANDOM % 20)) entra=$((i != 7)) ;;
    esac
    if ((fallos > 10 && entra)); then echo "$ip" >> "$GB_ESTADO/intrusos"; fi
    for ((j = 0; j < fallos; j++)); do lineas+=("Failed password for root from $ip port $((RANDOM + 1024)) ssh2"); done
    # Quien no entra también deja otras líneas, que no deben contar.
    if ((entra)); then lineas+=("Accepted password for ana from $ip port $((RANDOM + 1024)) ssh2")
    else lineas+=("Connection closed by authenticating user root $ip port $((RANDOM + 1024)) [preauth]"); fi
  done
  barajar "${lineas[@]}"
  for i in "${!BARAJADO[@]}"; do
    # Los aciertos van al final, como en un ataque real.
    if [[ ${BARAJADO[i]} != Accepted* ]]; then echo "${BARAJADO[i]}"; fi
  done > "$GB_ESTADO/orden"
  printf '%s\n' "${BARAJADO[@]}" | grep '^Accepted' >> "$GB_ESTADO/orden"
  awk '{printf "dic 22 %02d:%02d:%02d srv sshd[%d]: %s\n", NR / 60 + 1, NR % 60, NR * 7 % 60, 2000 + NR, $0}' "$GB_ESTADO/orden" > auth.log
  rm -f "$GB_ESTADO/orden"
}
comprobar() {
  existe intrusos.txt || return 1
  [[ $(awk 'NF {$1 = $1; print}' intrusos.txt | sort) == "$(sort "$GB_ESTADO/intrusos")" ]] || { mal 'intrusos.txt no es correcto: sobran o faltan direcciones.'; return 1; }
}
