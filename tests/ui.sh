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

# Todos los juegos del menú existen de verdad.
while IFS='|' read -r _ orden _; do
  prueba "menú: existe ${orden%% *}" 0 grep -qE "^    .*\b${orden%% *}\b.*\) " <(sed -n '/^abrir_juego()/,/^}/p' "$GB_RAIZ/bashgames.sh")
done < <(sed -n '/^JUEGOS=(/,/^)/p' "$GB_RAIZ/bashgames.sh" | grep '|')

echo "Pruebas de la interfaz: $ok correctas, $ko fallidas"
((ko == 0))
