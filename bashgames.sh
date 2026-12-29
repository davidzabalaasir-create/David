#!/usr/bin/env bash
# BashGames: mini juegos para practicar comandos de Linux.

if [[ -z ${BASH_VERSINFO:-} ]] || (( BASH_VERSINFO[0] < 4 )); then
  echo "BashGames necesita Bash 4 o superior." >&2
  exit 1
fi

GB_RAIZ=$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd) || exit 1
GB_DATOS=${XDG_DATA_HOME:-$HOME/.local/share}/bashgames
GB_TMP=''
export GB_RAIZ GB_DATOS
# Cómo se escribe la orden en los mensajes: instalado, se llama "bashgames".
GB_ORDEN='bash bashgames.sh' # vale aunque el ZIP pierda los permisos
if [[ ${0##*/} == bashgames ]]; then GB_ORDEN=bashgames; fi
if [[ -n ${GB_EN_DOCKER:-} ]]; then GB_ORDEN='bash jugar-en-docker.sh'; fi

# shellcheck source=lib/comun.sh
source "$GB_RAIZ/lib/comun.sh"
for juego in inicio misiones taller quiz contrarreloj paquete mias averia duelo extras reto examen historia certificado; do
  # shellcheck source=/dev/null
  source "$GB_RAIZ/juegos/$juego.sh"
done

# Antes el juego se llamaba gamebash: se copia su progreso, sin tocar el original.
if [[ ! -e $GB_DATOS && -f ${GB_DATOS%/*}/gamebash/puntos ]]; then
  mkdir -p "$GB_DATOS" && cp "${GB_DATOS%/*}/gamebash/puntos" "$GB_DATOS/puntos" &&
    aviso "He copiado tu progreso de gamebash."
fi

trap 'restaurar_terminal; pantalla_completa no; if [[ -t 1 && -n $FIN ]]; then printf "\e[0m"; fi; terminar_partida' EXIT
trap 'echo; exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

ayuda() {
  cat <<FIN_AYUDA
Uso: $GB_ORDEN [--permitir-root] [juego]

Aprender
  inicio [N]      Primeros pasos, para empezar desde cero (N: del 1 al $TOTAL_INICIO)
  misiones [N]    Retos en un Bash real (N: del 1 al $TOTAL_MISIONES)
  permisos [N]    SUID, SGID, sticky bit y umask (N: del 1 al $TOTAL_PERMISOS)
  sistemas [N]    Usuarios, cron, servicios, registros y discos (N: del 1 al $TOTAL_SISTEMAS)
  seguridad [N]   SSH y cortafuegos (N: del 1 al $TOTAL_SEGURIDAD)
  git [N]         Git en un repositorio de verdad (N: del 1 al $TOTAL_GIT)
  docker [N]      Contenedores, imágenes, volúmenes y redes (N: del 1 al $TOTAL_DOCKER)
  taller [N]      Arregla scripts con errores clásicos (N: del 1 al $TOTAL_TALLER)

Jugar
  historia        Una campaña que une todos los juegos
  quiz            10 preguntas de opción múltiple
  contrarreloj    Escribe el comando antes de que acabe el tiempo
  aventura [N]    1: El servidor fantasma · 2: El faro apagado · 3: La puerta trasera
  averia          Algo ha dejado de funcionar: encuentra la causa en $MINUTOS_AVERIA minutos
  duelo           Dos personas, los mismos retos
  reto            El reto del día: igual para todos, con resultado para compartir

Tu progreso
  diario          Sesión corta: 5 preguntas y 3 retos
  fallos          Repasa lo que más se te resiste
  examen          Simulacro de $MINUTOS_EXAMEN minutos, con nota
  puntos          Tu rango, racha, récords y logros
  certificado [NOMBRE]  Tu diploma, al aprobar el examen
  chuleta [X]     Apuntes de lo que has resuelto (sobre X)
  comandos [X]    Diccionario de comandos (sobre X)
  ajustes         Tema de color y animaciones

Crear
  mias            Tus misiones
  mias nueva ID   Crea una a partir de un ejemplo
  mias probar ID  Comprueba que se puede resolver
  mias instalar ARCHIVO   Añade la misión de otra persona
  mias ID         Juega una de tus misiones

Sin juego, abre el menú.
FIN_AYUDA
}

RANGOS=('0 Aprendiz' '300 Explorador' '800 Operador' '1500 Administrador' '2200 Gurú' '3800 Maestro' '5500 Leyenda' '7500 Mito' '9000 Titán')
RANGO_MAXIMO='rango máximo'
# Lo que dice Elvira al llegar a cada rango.
ELOGIOS=('' 'Ya no te pierdes por las carpetas. Buena señal.' 'Te dejo las llaves de la sala de servidores.'
  'A partir de hoy, las guardias son tuyas.' 'Los nuevos te preguntan a ti antes que a mí.' 'Ya no queda nada que enseñarte. Bueno, casi.'
  'En el puerto cuentan historias sobre ti.' 'Hay quien dice que no existes.' 'Han puesto tu nombre al servidor.')

# Deja en RANGO, PUNTOS_TOTALES, DESDE y SIGUIENTE_RANGO la situación actual.
calcular_rango() {
  local total=0 r
  for r in "${NIVELES[@]}"; do
    contar_hechos "${r% *}" "${r#* }"
    total=$((total + PUNTOS))
  done
  for r in examen quiz contrarreloj aventura aventura2 aventura3 reto averia; do
    punto "$r"
    total=$((total + REPLY))
  done
  PUNTOS_TOTALES=$total SIGUIENTE_RANGO=''
  for r in "${RANGOS[@]}"; do
    if ((total >= ${r%% *})); then RANGO=${r#* } DESDE=${r%% *}; else SIGUIENTE_RANGO=$r; break; fi
  done
}

# Apunta el rango con el que se empieza, para saber después si ha subido.
registrar_rango() {
  punto rango.visto
  if ((REPLY > 0)); then return 0; fi
  numero_rango
  guardar rango.visto "$REPLY"
}
# Deja en REPLY la posición del rango actual, desde 1.
numero_rango() {
  local i
  calcular_rango
  for i in "${!RANGOS[@]}"; do if [[ ${RANGOS[i]} == "$DESDE $RANGO" ]]; then REPLY=$((i + 1)); return; fi; done
}
anunciar_ascenso() {
  local antes
  antes=$(leer_punto rango.visto)
  numero_rango
  if ((REPLY <= antes)); then return 0; fi
  guardar rango.visto "$REPLY"
  if ((antes == 0)); then return 0; fi
  echo
  destello
  COLOR_MARCO=$MAGENTA marco "$NEGRITA${MAGENTA}¡Ascenso! $RANGO$FIN"$'\t'"$GRIS${RANGOS[antes - 1]#* } $SIGUE $RANGO$FIN" \
    "Elvira: \"${ELOGIOS[REPLY - 1]}\""
}

# La cabecera del inicio y del progreso: rango, puntos, racha y logros.
ver_rango() {
  local avance="$RANGO_MAXIMO"
  calcular_rango
  if [[ -n $SIGUIENTE_RANGO ]]; then
    avance="$(barra $((PUNTOS_TOTALES - DESDE)) $((${SIGUIENTE_RANGO%% *} - DESDE)) 20) ${GRIS}faltan $((${SIGUIENTE_RANGO%% *} - PUNTOS_TOTALES))$FIN"
  fi
  calcular_logros
  contar_logros
  marco "$NEGRITA${CIAN}BASHGAMES$FIN"$'\t'"$NEGRITA${AMARILLO}PUNTOS $(printf '%06d' "$PUNTOS_TOTALES")$FIN" \
    "$NEGRITA$RANGO$FIN  $avance" \
    "Racha: $(dias "$(leer_racha)")"$'\t'"Logros: $REPLY/${#LOGROS[@]}"
}

# detalle_niveles CLAVE TOTAL / detalle_record CLAVE MÁXIMO: texto para el menú.
detalle_niveles() { contar_hechos "$1" "$2"; printf '%s %2d/%d' "$(barra "$HECHOS" "$2")" "$HECHOS" "$2"; }
detalle_record() {
  punto "$1"
  if ((REPLY > 0)); then printf '%srécord %d/%d%s' "$GRIS" "$REPLY" "$2" "$FIN"; else printf '%ssin jugar%s' "$GRIS" "$FIN"; fi
}
detalle_quiz() {
  detalle_record quiz 100
  if ((${#PENDIENTES[@]})); then printf ' %s↻ %d para repasar%s' "$AMARILLO" "${#PENDIENTES[@]}" "$FIN"; fi
}

detalle_texto() { printf '%s%s%s' "$GRIS" "$*" "$FIN"; }

# Todos los juegos: sección, orden, nombre y cómo se calcula el detalle.
# Su número en pantalla es su posición dentro de la sección.
JUEGOS=(
  "aprender|inicio|Primeros pasos|niveles inicio $TOTAL_INICIO"
  "aprender|misiones|Misiones|niveles mision $TOTAL_MISIONES"
  "aprender|permisos|Permisos especiales|niveles permisos $TOTAL_PERMISOS"
  "aprender|sistemas|Administrar sistemas|niveles sistemas $TOTAL_SISTEMAS"
  "aprender|seguridad|SSH y cortafuegos|niveles seguridad $TOTAL_SEGURIDAD"
  "aprender|git|Git|niveles git $TOTAL_GIT"
  "aprender|docker|Docker|niveles docker $TOTAL_DOCKER"
  "aprender|taller|Taller|niveles taller $TOTAL_TALLER"
  'jugar|historia|Modo historia|texto la campaña completa'
  'jugar|quiz|Quiz|quiz'
  'jugar|contrarreloj|Contrarreloj|record contrarreloj 800'
  'jugar|aventura 1|El servidor fantasma|record aventura 1000'
  'jugar|aventura 2|El faro apagado|record aventura2 600'
  'jugar|duelo|Duelo|texto 2 jugadores'
  'jugar|aventura 3|La puerta trasera|record aventura3 800'
  'jugar|reto|Reto del día|reto'
  'jugar|averia|Simulacro de avería|averia'
  'progreso|diario|Sesión diaria|texto unos 10 minutos'
  'progreso|examen|Examen|record examen 100'
  'progreso|puntos|Progreso y logros|texto tu ficha completa'
  'progreso|certificado|Certificado|texto aprueba el examen'
  'progreso|chuleta|Tu chuleta|texto lo que ya has resuelto'
  'progreso|comandos|Diccionario|texto qué hace cada comando'
  'progreso|fallos|Repaso de fallos|fallos'
  'progreso|ajustes|Ajustes|texto tema de color y animaciones'
  'crear|mias|Tus misiones|texto crea, prueba y comparte'
)
NIVELES=() # "clave total" de cada juego con niveles
for juego in "${JUEGOS[@]}"; do if [[ $juego == *'|niveles '* ]]; then NIVELES+=("${juego##*|niveles }"); fi; done

# detalle_juego "FUNCIÓN ARGUMENTOS": el texto de la derecha.
detalle_juego() {
  local -a partes
  read -r -a partes <<< "$1"
  "detalle_${partes[0]}" "${partes[@]:1}"
}

ver_puntos() {
  local fila nombre detalle grupo
  echo
  clasificar_preguntas
  ver_rango
  for grupo in niveles récords; do
    if [[ $grupo == niveles ]]; then seccion Niveles; else seccion Récords; fi
    for fila in "${JUEGOS[@]}"; do
      IFS='|' read -r _ _ nombre detalle <<< "$fila"
      case $grupo:$detalle in
        niveles:niveles* | récords:quiz | récords:record* | récords:reto | récords:averia) opcion '' "$nombre" "$(detalle_juego "$detalle")" ;;
      esac
    done
  done
  ver_logros
}

# Deja en SIGUIENTE lo más útil ahora (juego, nivel y texto): repasar o avanzar.
recomendar() {
  local n p g t s d c rc rm rt rp rg rs rd h i=''
  rm=$(nivel_para_repasar mision "$TOTAL_MISIONES")
  rt=$(nivel_para_repasar taller "$TOTAL_TALLER")
  rp=$(nivel_para_repasar permisos "$TOTAL_PERMISOS")
  rg=$(nivel_para_repasar git "$TOTAL_GIT")
  rs=$(nivel_para_repasar sistemas "$TOTAL_SISTEMAS")
  rd=''
  d=''
  if command -v docker > /dev/null; then
    rd=$(nivel_para_repasar docker "$TOTAL_DOCKER")
    d=$(nivel_pendiente docker "$TOTAL_DOCKER")
  fi
  rc=$(nivel_para_repasar seguridad "$TOTAL_SEGURIDAD")
  c=$(nivel_pendiente seguridad "$TOTAL_SEGURIDAD")
  s=$(nivel_pendiente sistemas "$TOTAL_SISTEMAS")
  n=$(nivel_pendiente mision "$TOTAL_MISIONES")
  p=$(nivel_pendiente permisos "$TOTAL_PERMISOS")
  t=$(nivel_pendiente taller "$TOTAL_TALLER")
  g=''
  if command -v git > /dev/null; then g=$(nivel_pendiente git "$TOTAL_GIT"); else rg=''; fi
  # Los primeros pasos solo se proponen a quien ya ha empezado por ahí.
  if (($(leer_punto inicio.1) > 0)); then i=$(nivel_pendiente inicio "$TOTAL_INICIO"); fi
  # historia.abierta: 1 al entrar en ella. "historia" pasa a 1 al terminarla.
  h=''
  if (($(leer_punto historia) == 0 && ($(leer_punto historia.abierta) > 0 || $(leer_punto racha.ultimo) == 0))); then
    capitulo_actual
    h=$H_CAPITULO
  fi
  # La sesión diaria se propone a quien ya ha jugado otro día.
  if (($(leer_punto racha.ultimo) > 0 && $(leer_punto racha.ultimo) < $(hoy))); then
    SIGUIENTE=(diario '' "Sesión diaria: 5 preguntas y 3 retos")
  elif ((${#PENDIENTES[@]} > 0)); then SIGUIENTE=(quiz '' "Quiz: ${#PENDIENTES[@]} para repasar hoy")
  elif [[ -n $rm ]]; then SIGUIENTE=(misiones "$rm" "Repaso de la misión $rm: ${NOMBRES[rm]}")
  elif [[ -n $rt ]]; then SIGUIENTE=(taller "$rt" "Repaso del taller $rt: ${T_NOMBRES[rt]}")
  elif [[ -n $rp ]]; then SIGUIENTE=(permisos "$rp" "Repaso de permisos $rp: ${P_NOMBRES[rp]}")
  elif [[ -n $rg ]]; then SIGUIENTE=(git "$rg" "Repaso de Git $rg: ${G_NOMBRES[rg]}")
  elif [[ -n $rs ]]; then SIGUIENTE=(sistemas "$rs" "Repaso de sistemas $rs: ${S_NOMBRES[rs]}")
  elif [[ -n $rc ]]; then SIGUIENTE=(seguridad "$rc" "Repaso de seguridad $rc: ${SG_NOMBRES[rc]}")
  elif [[ -n $rd ]]; then SIGUIENTE=(docker "$rd" "Repaso de Docker $rd: ${D_NOMBRES[rd]}")
  # Quien empieza de cero, o ya va por la historia, sigue por ella.
  elif [[ -n $h ]]; then SIGUIENTE=(historia '' "Modo historia, capítulo $h: ${H_TITULOS[h]}")
  elif [[ -n $i ]]; then SIGUIENTE=(inicio "$i" "Primeros pasos $i: ${I_NOMBRES[i]}")
  elif [[ -n $n ]]; then SIGUIENTE=(misiones "$n" "Misión $n: ${NOMBRES[n]}")
  elif [[ -n $p ]]; then SIGUIENTE=(permisos "$p" "Permisos $p: ${P_NOMBRES[p]}")
  elif [[ -n $s ]]; then SIGUIENTE=(sistemas "$s" "Sistemas $s: ${S_NOMBRES[s]}")
  elif [[ -n $t ]]; then SIGUIENTE=(taller "$t" "Taller $t: ${T_NOMBRES[t]}")
  elif [[ -n $g ]]; then SIGUIENTE=(git "$g" "Git $g: ${G_NOMBRES[g]}")
  elif [[ -n $c ]]; then SIGUIENTE=(seguridad "$c" "Seguridad $c: ${SG_NOMBRES[c]}")
  elif [[ -n $d ]]; then SIGUIENTE=(docker "$d" "Docker $d: ${D_NOMBRES[d]}")
  elif (($(leer_punto aventura) == 0)); then SIGUIENTE=(aventura 1 "Aventura: El servidor fantasma")
  elif (($(leer_punto aventura2) == 0)); then SIGUIENTE=(aventura 2 "Aventura: El faro apagado")
  elif (($(leer_punto aventura3) == 0)); then SIGUIENTE=(aventura 3 "Aventura: La puerta trasera")
  elif (($(leer_punto averia) == 0)); then SIGUIENTE=(averia '' "Simulacro de avería: encuentra la causa")
  elif (($(leer_punto examen) < 50)); then SIGUIENTE=(examen '' "Examen: comprueba lo que sabes")
  else SIGUIENTE=(contrarreloj '' "Contrarreloj: mejora tu récord"); fi
}

# Los juegos con comandos reales pasan por aquí.
con_comandos_reales() {
  local c
  if ((EUID == 0 && !PERMITIR_ROOT)); then
    mal "No juegues como root: los comandos son reales. Usa un usuario normal (o --permitir-root si sabes lo que haces)."
    return 1
  fi
  for c in awk base64 find join ps sha256sum tar timeout xargs; do
    if ! command -v "$c" > /dev/null; then
      mal "Falta el comando '$c'."
      return 1
    fi
  done
  registrar_rango
  printf '%s' "$AMARILLO"; parrafo 0 "$AVISO_REAL"; printf '%s' "$FIN"
  "$@"
}

# Cada archivo redefine los capítulos y lo propio de su aventura.
elegir_aventura() {
  local archivo=aventura
  case ${1:-1} in
    1) ;;
    2 | 3) archivo=aventura$1 ;;
    *) mal "Elige la aventura 1, 2 o 3."; return 2 ;;
  esac
  # shellcheck source=/dev/null
  source "$GB_RAIZ/juegos/$archivo.sh"
  jugar_aventura
}

abrir_juego() { # JUEGO [ARGUMENTOS]
  local juego=$1
  shift
  case $juego in
    inicio | misiones | permisos | sistemas | seguridad | git | docker | taller | mias) con_comandos_reales "jugar_$juego" "$@" ;;
    contrarreloj | averia | duelo | diario | examen | historia) con_comandos_reales "jugar_$juego" ;;
    aventura) con_comandos_reales elegir_aventura "$@" ;;
    reto) con_comandos_reales jugar_reto_del_dia ;;
    fallos) con_comandos_reales jugar_fallos ;;
    quiz) registrar_rango; jugar_quiz ;;
    puntos) ver_puntos ;;
    chuleta) ver_chuleta "$@" ;;
    certificado) hacer_certificado "$*" ;;
    comandos) ver_comandos "$@" ;;
    ajustes) ver_ajustes ;;
    -h | --help) ayuda ;;
    *) ayuda >&2; return 2 ;;
  esac
}

SECCIONES=(aprender jugar progreso crear)
SECCIONES_NOMBRES=(Aprender Jugar Progreso Crear)

# La portada: dónde estás, por dónde seguir y las cuatro secciones.
menu() {
  local i r juego hechos total ocupadas nuevos escena
  FOTOGRAMA=0
  pantalla_completa si
  intro
  while true; do
    pantalla_completa si
    clasificar_preguntas
    recomendar
    nuevos=$(anunciar_logros)
    r=()
    if [[ -n $nuevos ]]; then mapfile -t r <<< "$nuevos"; fi
    hechos=0 total=0
    for juego in "${NIVELES[@]}"; do
      contar_hechos "${juego% *}" "${juego#* }"
      hechos=$((hechos + HECHOS)) total=$((total + ${juego#* }))
    done
    limpiar
    medir_pantalla
    ocupadas=$((8 + (${#r[@]} ? ${#r[@]} + 1 : 0)))
    # La escena solo sale si debajo cabe el menú entero (8 filas y la ayuda).
    escena=0 ESCENA_ALTA=0
    if ((COLUMNAS >= 74 && FILAS >= ocupadas + 19)); then escena=9 ESCENA_ALTA=1
    elif ((COLUMNAS >= 74 && FILAS >= ocupadas + 15)); then escena=5; fi
    if ((escena)); then
      preparar_escena "$hechos" "$total"
      pintar_escena
      ocupadas=$((ocupadas + escena - 1))
    else
      echo
    fi
    ver_rango
    echo
    if ((${#r[@]})); then printf '%s\n\n' "$nuevos"; fi
    nuevo_menu
    ANCHO_OPCION=12
    agregar c "$NEGRITA${VERDE}Continuar$FIN" "${SIGUIENTE[2]}"
    agregar '' ''
    agregar 1 Aprender "$(barra "$hechos" "$total") $hechos/$total niveles"
    agregar 2 Jugar "${GRIS}historia, quiz, aventuras, reto del día...$FIN"
    agregar 3 Progreso "${GRIS}sesión diaria, fallos, examen, logros...$FIN"
    agregar 4 Crear "${GRIS}tus propias misiones$FIN"
    agregar '' ''
    agregar 0 Salir
    ANCHO_OPCION=''
    M_ANIMAR=''
    if ((escena)) && animado; then M_ANIMAR=animar_escena; fi
    elegir c "$ocupadas" || return 0
    M_ANIMAR=''
    PAUSAR=1
    case $ELEGIDA in
      0) return 0 ;;
      '') pausa ;;
      redibujar) ;;
      c)
        pantalla_completa no
        limpiar
        abrir_juego "${SIGUIENTE[0]}" "${SIGUIENTE[1]}"
        # Las listas de niveles ya se cierran con "Volver".
        if ((PAUSAR)); then pausa; fi
        ;;
      *) i=$((ELEGIDA - 1)); menu_seccion "${SECCIONES[i]}" "${SECCIONES_NOMBRES[i]}" || return 0 ;;
    esac
  done
}

menu_seccion() { # SECCIÓN NOMBRE
  local fila seccion orden nombre detalle ordenes_juego marcada=1 partes
  while true; do
    pantalla_completa si
    clasificar_preguntas
    limpiar
    titulo "$2"
    nuevo_menu
    ordenes_juego=('')
    for fila in "${JUEGOS[@]}"; do
      IFS='|' read -r seccion orden nombre detalle <<< "$fila"
      if [[ $seccion != "$1" ]]; then continue; fi
      ordenes_juego+=("$orden")
      agregar $((${#ordenes_juego[@]} - 1)) "$nombre" "$(detalle_juego "$detalle")"
    done
    agregar 0 Volver
    elegir "$marcada" 6 || return 1
    PAUSAR=1
    if [[ $ELEGIDA == 0 ]]; then return 0; fi
    if [[ -n $ELEGIDA ]]; then
      marcada=$ELEGIDA
      read -r -a partes <<< "${ordenes_juego[ELEGIDA]}"
      pantalla_completa no
      limpiar
      abrir_juego "${partes[@]}"
    fi
    if ((PAUSAR)); then pausa; fi
  done
}

PERMITIR_ROOT=0
if [[ ${1:-} == --permitir-root ]]; then
  PERMITIR_ROOT=1
  shift
fi

if (($#)); then abrir_juego "$@"; else menu; fi
