#!/usr/bin/env bash
# Pruebas del aspecto y del selector: bash tests/ui.sh
# shellcheck disable=SC2016,SC1091,SC2034,SC2154
source "$(dirname "${BASH_SOURCE[0]}")/comun.sh"

# Colores a la fuerza: así se comprueba que no descuadran los marcos.
con_color() { ROJO=$'\e[31m' VERDE=$'\e[32m' AMARILLO=$'\e[33m' CIAN=$'\e[36m' MAGENTA=$'\e[35m' GRIS=$'\e[90m' NEGRITA=$'\e[1m' FIN=$'\e[0m'; }
sin_color() { ROJO='' VERDE='' AMARILLO='' CIAN='' MAGENTA='' GRIS='' NEGRITA='' FIN=''; }
pantalla() { local c=$1; shift; eval "medir_pantalla() { FILAS=24 COLUMNAS=$c; }"; "$@"; }
# anchos: las distintas longitudes de línea de lo que recibe, sin colores ni líneas vacías.
anchos() {
  local l
  while IFS= read -r l; do visible "$l"; if [[ -n $REPLY ]]; then echo "${#REPLY}"; fi; done | sort -un | tr '\n' ' '
}

con_color
for texto in 'Misión' 'Acción rápida: ñandú ★★☆' "$ROJO${NEGRITA}Rojo$FIN y más" ''; do
  prueba "marco: todas las líneas miden 72 ($texto)" 0 test "$(pantalla 80 marco "$texto" "$texto"$'\t'"${AMARILLO}derecha$FIN" | anchos)" = '72 '
  prueba "marco: se adapta a 64 columnas ($texto)" 0 test "$(pantalla 64 marco "$texto" | anchos)" = '63 '
done
largo=$(printf 'x%.0s' {1..90})
prueba "marco: si no cabe, sin lados" 1 grep -q "$M_VER" <(pantalla 80 marco "$largo")
prueba "marco: si no cabe, no recorta" 0 grep -q "$largo" <(pantalla 80 marco "$largo")
prueba "marco: estrecho, sin lados" 1 grep -q "$M_VER" <(pantalla 50 marco Hola)
prueba "marco: estrecho, no se pasa de ancho" 0 test "$(pantalla 50 marco Hola | anchos | awk '{print ($NF <= 50)}')" = 1
prueba "barra: ancho fijo" 0 test "$(for i in 0 3 10 99; do barra "$i" 10 20; echo; done | anchos)" = '20 '
prueba "opción: el detalle queda alineado" 0 test \
  "$(for t in Misión "${GRIS}Ñu$FIN" abc; do opcion 1 "$t" X; done | anchos)" = "$(opcion 1 abc X | anchos)"
sin_color
prueba "sin colores no hay secuencias" 1 grep -q $'\e' <(titulo Hola derecha; pantalla_final Resultado 80 100 60; marcador A 1 10 3; ordenes a b)
prueba "marcador: aciertos y fallos" 0 test "$(marcador A 5 101 5 | grep -c "$SI$NO$SI$HUECO$HUECO")" = 1
prueba "final: récord nuevo" 0 grep -q 'Nuevo récord' <(pantalla_final Resultado 80 100 60)
prueba "final: récord sin superar" 0 grep -q 'Récord: 90' <(pantalla_final Resultado 80 100 90)
prueba "examen: sin pista ni comandos" 0 test "$(GB_EXAMEN=1 ordenes comprobar 'pista -20' comandos abandonar)" = '[comprobar] [abandonar] '

usar_adornos no
prueba "sin UTF-8: marco con ASCII" 0 test "$(marco Hola | LC_ALL=C tr -d '\n -~' | wc -c)" -eq 0
prueba "sin UTF-8: estrellas y barra" 0 test "$(estrellas 80)$(barra 1 2 4)" = '**-##..'
prueba "sin UTF-8: las tildes no descuadran" 0 bash -c 'export LC_ALL=C; source "$GB_RAIZ/lib/ui.sh"
  [[ $(marco Mision Misión | sed "s/ó/o/" | sort -u | wc -l) -eq 2 ]]'
usar_adornos si

# Selector sin terminal: una línea con la opción.
probar_menu() { # ENTRADA [INICIAL]
  nuevo_menu
  agregar 1 Uno; agregar '' Bloqueada; agregar 12 Doce; agregar n Nueva; agregar 0 Volver
  elegir "${2:-}" < <(printf '%s' "$1") > /dev/null
  echo "$?:$ELEGIDA"
}
prueba "menú: número" 0 test "$(probar_menu $'12\n')" = 0:12
prueba "menú: letra" 0 test "$(probar_menu $'n\n')" = 0:n
prueba "menú: Enter elige la inicial" 0 test "$(probar_menu $'\n' 12)" = 0:12
prueba "menú: opción inexistente" 0 test "$(probar_menu $'7\n')" = 0:
prueba "menú: fin de entrada" 0 test "$(probar_menu '')" = 1:

# Selector con teclas, simulando una terminal.
es_interactivo() { return 0; }
preparar_terminal() { :; }
restaurar_terminal() { :; }
prueba "teclas: abajo salta las bloqueadas" 0 test "$(probar_menu $'\e[B\n' 1)" = 0:12
prueba "teclas: arriba se queda en el extremo" 0 test "$(probar_menu $'\e[A\e[A\n' 1)" = 0:1
prueba "teclas: secuencias de otras terminales" 0 test "$(probar_menu $'\eOB\n' 1)" = 0:12
prueba "teclas: inicio y fin" 0 test "$(probar_menu $'\e[F\e[H\n' 12)" = 0:1
prueba "teclas: dos cifras" 0 test "$(probar_menu $'12\n')" = 0:12
prueba "teclas: una letra mueve, no elige" 0 test "$(probar_menu 'n')" = 1:
prueba "teclas: q sale" 0 test "$(probar_menu 'q' 1)" = 0:0
prueba "teclas: tras un número que no existe, Enter no hace nada" 0 test "$(probar_menu $'7\n1\n' 12)" = 0:1
prueba "teclas: sin nada marcado, Enter no hace nada" 0 test "$(probar_menu $'\n\n0\n')" = 0:0

prueba "teclas: sin pulsar nada, la escena se anima" 0 test "$(
  veces=0; animar() { veces=$((veces + 1)); ((veces < 2)); }
  nuevo_menu; agregar 1 Uno; M_ANIMAR=animar
  elegir 1 < <(sleep 3) > /dev/null
  echo "$veces:$ELEGIDA")" = 2:redibujar

# La escena de la portada: siempre del mismo alto y sin pasarse de ancho.
for adornos in si no; do
  usar_adornos "$adornos"
  for faro in 0 600; do
    guardar aventura2 "$faro"
    for hechos in 0 1 98; do
      preparar_escena "$hechos" 98
      for FOTOGRAMA in 0 1 2 3; do
        for caso in 0:5 1:9; do
          ESCENA_ALTA=${caso%:*}
          salida=$(pintar_escena; echo .)
          prueba "escena ($adornos, faro $faro, $hechos, $caso): alto" 0 test "$(wc -l <<< "${salida%.}")" -eq $((${caso#*:} + 1))
          prueba "escena ($adornos, faro $faro, $hechos, $caso): ancho" 0 test \
            "$(sed $'s/\e\\[K//g' <<< "$salida" | anchos | awk '{print ($NF <= 72)}')" = 1
          # El cuerpo de la torre empieza una columna después que su base.
          cuerpo=$(grep -F -m 1 '|#|' <<< "$salida"); cuerpo=${cuerpo%%'|#|'*}
          pie=$(grep -F '/___\' <<< "$salida" | tail -n 1); pie=${pie%'/___\'*}
          prueba "escena ($adornos, faro $faro, $hechos, $caso): la torre está recta" 0 test ${#cuerpo} -eq $((${#pie} + 1))
        done
      done
    done
  done
done
usar_adornos si
con_color
luces() { preparar_escena "$1" 98; grep -oF "$AMARILLO$VENTANA" <<< "$E_VENTANAS" | wc -l; }
prueba "escena: las luces siguen el progreso" 0 test "$(luces 0) $(luces 1) $(luces 49) $(luces 98)" = '0 1 8 17'
sin_color

# Temas: sin terminal o con NO_COLOR, ninguno añade colores.
FIN=''
for t in 0 1 2 3; do prueba "tema $t: sin color no pinta" 0 test -z "$(aplicar_tema "$t"; echo "$VERDE$GRIS$FIN")"; done

prueba "destello: no pisa REPLY" 0 test "$(animado() { return 0; }; sleep() { :; }; REPLY=7; destello > /dev/null; echo "$REPLY")" = 7

# El marcador del prompt.
marcador_de() { # JUEGO MISIÓN PISTAS CÓDIGO [LÍMITE]
  GB_JUEGO=$1 GB_MISION=$2 GB_LIMITE=${5:-} GB_EXAMEN=${5:-}
  crear_partida
  if (($3)); then echo "$3" > "$GB_ESTADO/pistas"; fi
  preparar_marcador
  sed -n '/^# El marcador/,/^PROMPT_COMMAND/p' "$GB_RAIZ/lib/shell.rc" > "$GB_TMP/marcador"
  GB_LIMITE=$GB_LIMITE GB_EXAMEN=$GB_EXAMEN bash -c "source '$GB_TMP/marcador'; (exit $4); _marcador; echo \"\$PS1\""
}
export GB_JUEGO GB_MISION
prueba "marcador: juego y puntos" 0 grep -q "Misión 3.*$ESTRELLA$ESTRELLA$ESTRELLA.* 100.*0:00" <(marcador_de misiones 3 0 0)
prueba "marcador: las pistas restan" 0 grep -q "$ESTRELLA$SIN_ESTRELLA$SIN_ESTRELLA.* 60" <(marcador_de taller 2 2 0)
prueba "marcador: avisa si la orden falla" 0 grep -q "$NO código 2" <(marcador_de misiones 3 0 2)
prueba "marcador: en el examen, el tiempo que queda" 0 grep -q 'quedan 0:[0-5]' <(marcador_de misiones 3 0 0 $(($(date +%s) + 50)))
prueba "marcador: en el examen, sin puntos" 1 grep -q "$ESTRELLA" <(marcador_de misiones 3 0 0 $(($(date +%s) + 50)))

# Todos los juegos del menú existen de verdad.
while IFS='|' read -r _ orden _; do
  prueba "menú: existe ${orden%% *}" 0 grep -qE "^    .*\b${orden%% *}\b.*\) " <(sed -n '/^abrir_juego()/,/^}/p' "$GB_RAIZ/bashgames.sh")
done < <(sed -n '/^JUEGOS=(/,/^)/p' "$GB_RAIZ/bashgames.sh" | grep '|')

echo "Pruebas de la interfaz: $ok correctas, $ko fallidas"
((ko == 0))
