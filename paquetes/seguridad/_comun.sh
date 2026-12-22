# shellcheck shell=bash
# Funciones comunes de las misiones de SSH y cortafuegos.
existe() { [[ -f $1 ]] || { mal "No encuentro $1."; return 1; }; }
limpio() { sed -e 's/#.*//' "$1" | awk 'NF {$1 = $1; print}'; }
huella() { ssh-keygen -lf "$1" 2> /dev/null < /dev/null | awk '{print $2}'; }
# Una clave pública con el aspecto de las de verdad, para las misiones que solo mueven texto.
clave_falsa() { echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAI$(head -c 60 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 43) $1"; }

# --- Simulador de cortafuegos ---
# Recorre las reglas de INPUT como lo haría iptables: gana la primera que coincide,
# y si no coincide ninguna, la política. No toca el cortafuegos del equipo.

ip_a_numero() {
  local a b c d
  IFS=. read -r a b c d <<< "$1"
  REPLY=$(((10#$a << 24) + (10#$b << 16) + (10#$c << 8) + 10#$d))
}
ip_en_red() { # IP RED[/BITS]
  local ip bits=32 mascara
  if [[ $2 == */* ]]; then bits=${2#*/}; fi
  mascara=$(((0xFFFFFFFF << (32 - bits)) & 0xFFFFFFFF))
  ip_a_numero "$1"; ip=$REPLY
  ip_a_numero "${2%/*}"
  (((ip & mascara) == (REPLY & mascara)))
}
puerto_en_lista() { # PUERTO LISTA (22 · 80,443 · 8000:8010)
  local p partes
  IFS=, read -r -a partes <<< "$2"
  for p in "${partes[@]}"; do
    if ((10#$1 >= 10#${p%:*} && 10#$1 <= 10#${p#*:})); then return 0; fi
  done
  return 1
}

# leer_reglas ARCHIVO: deja POLITICA y REGLAS (interfaz|protocolo|origen|puertos|estados|destino).
leer_reglas() {
  local linea t i cadena inter proto red puertos estados destino modulos v fase=0
  local red_re='^([0-9]{1,3}\.){3}[0-9]{1,3}(/([0-9]|[12][0-9]|3[0-2]))?$'
  POLITICA='' REGLAS=()
  while IFS= read -r linea; do
    if ((fase == 2)); then mal "Después de COMMIT no puede haber nada."; return 1; fi
    case $linea in
      '*filter') fase=1; continue ;;
      COMMIT) if ((fase == 0)); then break; fi; fase=2; continue ;;
    esac
    if ((fase == 0)); then break; fi
    read -r -a t <<< "$linea"
    if [[ ${t[0]} =~ ^:(INPUT|FORWARD|OUTPUT)$ ]]; then
      if [[ ! ${t[1]:-} =~ ^(ACCEPT|DROP)$ ]]; then mal "La política debe ser ACCEPT o DROP: $linea"; return 1; fi
      if [[ ${t[0]} == :INPUT ]]; then POLITICA=${t[1]}; fi
      continue
    fi
    cadena='' inter='' proto='' red='' puertos='' estados='' destino='' modulos=' '
    for ((i = 0; i < ${#t[@]}; i += 2)); do
      v=${t[i + 1]:-}
      case ${t[i]} in
        -A | --append) cadena=$v; [[ $v =~ ^(INPUT|FORWARD|OUTPUT)$ ]] ;;
        -i | --in-interface) inter=$v; [[ -n $v ]] ;;
        -p | --protocol) proto=$v; [[ $v =~ ^(tcp|udp|icmp|all)$ ]] ;;
        -s | --source | --src) red=$v; [[ $v =~ $red_re ]] ;;
        -m | --match) modulos+="$v "; [[ $v =~ ^(tcp|udp|conntrack|state|multiport)$ ]] ;;
        --dport | --destination-port) puertos=$v; [[ $proto =~ ^(tcp|udp)$ && $v =~ ^[0-9]+(:[0-9]+)?$ ]] ;;
        --dports | --destination-ports) puertos=$v; [[ $proto =~ ^(tcp|udp)$ && $modulos == *' multiport '* && $v =~ ^[0-9]+(:[0-9]+)?(,[0-9]+(:[0-9]+)?)*$ ]] ;;
        --ctstate) estados=$v; [[ $modulos == *' conntrack '* && $v =~ ^(NEW|ESTABLISHED|RELATED|INVALID)(,(NEW|ESTABLISHED|RELATED|INVALID))*$ ]] ;;
        --state) estados=$v; [[ $modulos == *' state '* && $v =~ ^(NEW|ESTABLISHED|RELATED|INVALID)(,(NEW|ESTABLISHED|RELATED|INVALID))*$ ]] ;;
        -j | --jump) destino=$v; [[ $v =~ ^(ACCEPT|DROP|REJECT)$ ]] ;;
        --reject-with) [[ $destino == REJECT && -n $v ]] ;;
        *) false ;;
      esac || { mal "No entiendo \"${t[i]}${v:+ $v}\" en: $linea"; return 1; }
    done
    if [[ -z $cadena || -z $destino ]]; then mal "A esta regla le falta -A o -j: $linea"; return 1; fi
    if [[ $cadena == INPUT ]]; then REGLAS+=("$inter|${proto/all/}|$red|$puertos|$estados|$destino"); fi
  done < <(limpio "$1")
  if ((fase != 2)); then mal "Las reglas deben ir entre *filter y COMMIT."; return 1; fi
  if [[ -z $POLITICA ]]; then mal "Falta la política de INPUT (:INPUT DROP [0:0])."; return 1; fi
}

# conexion INTERFAZ PROTOCOLO ORIGEN PUERTO ESTADO: ¿la dejan pasar las reglas?
conexion() {
  local r inter proto red puertos estados destino
  for r in "${REGLAS[@]}"; do
    IFS='|' read -r inter proto red puertos estados destino <<< "$r"
    if [[ -n $inter && $inter != "$1" ]] || [[ -n $proto && $proto != "$2" ]]; then continue; fi
    if [[ -n $red ]] && ! ip_en_red "$3" "$red"; then continue; fi
    if [[ -n $puertos ]] && ! puerto_en_lista "$4" "$puertos"; then continue; fi
    if [[ -n $estados && ,$estados, != *",$5,"* ]]; then continue; fi
    [[ $destino == ACCEPT ]]
    return
  done
  [[ $POLITICA == ACCEPT ]]
}
# prueba_paso si|no DESCRIPCIÓN conexión...: compara lo que pasa con lo que debería.
prueba_paso() {
  local quiero=$1 que=$2 pasa=no
  shift 2
  if conexion "$@"; then pasa=si; fi
  if [[ $pasa == "$quiero" ]]; then return 0; fi
  if [[ $quiero == si ]]; then mal "Se bloquea, y debería pasar: $que."; else mal "Pasa, y debería bloquearse: $que."; fi
  return 1
}
