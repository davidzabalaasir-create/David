# shellcheck shell=bash
# Primeros pasos: 10 niveles guiados para empezar desde cero.

TOTAL_INICIO=10
I_NOMBRES=('' 'Mirar alrededor (ls)' 'Moverse y leer (cd y cat)' 'Crear carpetas (mkdir)'
  'Escribir en un archivo (echo y >)' 'Copiar (cp)' 'Mover y renombrar (mv)' 'Borrar con cuidado (rm)'
  'El principio y el final (head y tail)' 'Buscar y contar (grep)' 'Tu primera tubería (|)')

I_TEXTOS=(''
'"ls" muestra los archivos de la carpeta. Los que empiezan por punto están
ocultos, y solo salen con "ls -a".

Tu turno: encuentra el archivo oculto y escribe su nombre en respuesta.txt así:
    echo NOMBRE > respuesta.txt'
'"cd CARPETA" entra en una carpeta, "cd .." sube a la anterior y "pwd" dice
dónde estás. "cat ARCHIVO" muestra lo que contiene.

Tu turno: dentro de casa/ hay varias carpetas, y en una de ellas está nota.txt.
Lee la palabra secreta, vuelve al principio (escribe solo "cd") y ejecuta:
    echo PALABRA > respuesta.txt'
'"mkdir NOMBRE" crea una carpeta. Con -p crea también las intermedias:
    mkdir -p viajes/2026/fotos

Tu turno: crea la carpeta proyecto y, dentro de ella, codigo y documentos.'
'"echo TEXTO" escribe en la pantalla. Con ">" el texto va a un archivo (y borra
lo que hubiera); con ">>" se añade al final.

Tu turno: crea diario.txt con dos líneas: la primera "hola" y la segunda "adios".'
'"cp ORIGEN DESTINO" copia un archivo. Si el destino es una carpeta, lo copia
dentro con el mismo nombre.

Tu turno: copia informe.txt dentro de copias/. El original debe seguir en su sitio.'
'"mv ORIGEN DESTINO" mueve un archivo. Si el destino es un nombre nuevo, lo
renombra.

Tu turno: renombra borrador.txt a final.txt y mueve foto.jpg a la carpeta imagenes/.'
'"rm ARCHIVO" borra un archivo y "rm -r CARPETA" borra una carpeta entera.
No hay papelera: lo borrado no vuelve. Mira siempre con ls antes de borrar.

Tu turno: borra viejo.txt y la carpeta basura/. No toques importante.txt.'
'"head -n 3 ARCHIVO" muestra las 3 primeras líneas, y "tail -n 3" las 3 últimas.
La salida de cualquier comando se puede guardar con ">".

Tu turno: guarda la primera línea de lista.txt en primera.txt y la última en
ultima.txt.'
'"grep TEXTO ARCHIVO" muestra las líneas que contienen ese texto, y con -c dice
solo cuántas son.

Tu turno: guarda en cuenta.txt cuántas líneas de registro.txt contienen "error".'
'"|" conecta dos comandos: lo que sale del primero entra en el segundo. "sort"
ordena líneas y "uniq" quita las repetidas que están juntas:
    comando1 | comando2 > resultado.txt

Tu turno: guarda en nombres.txt los nombres de invitados.txt ordenados y sin
repetir.')

I_PISTAS_A=(''
  'Prueba ls -a. Los nombres "." y ".." no son archivos: son esta carpeta y la anterior.'
  'Entra en casa y mira con ls qué hay en cada carpeta. También puedes usar rutas: ls casa/cocina'
  'Una ruta puede tener varias partes: proyecto/codigo'
  'Usa ">" para la primera línea y ">>" para la segunda.'
  'El destino es la carpeta copias/.'
  'Son dos órdenes mv, una para cada archivo.'
  'Para la carpeta necesitas la opción -r.'
  'Para una sola línea: -n 1.'
  'La opción -c va antes del texto que buscas.'
  'Primero sort, después uniq y al final ">".')
I_SOLUCIONES=(''
  'ls -a
echo .tesoro > respuesta.txt'
  'cat casa/cocina/cajon/nota.txt
echo girasol > respuesta.txt'
  'mkdir -p proyecto/codigo proyecto/documentos'
  'echo hola > diario.txt
echo adios >> diario.txt'
  'cp informe.txt copias/'
  'mv borrador.txt final.txt
mv foto.jpg imagenes/'
  'rm viejo.txt
rm -r basura'
  'head -n 1 lista.txt > primera.txt
tail -n 1 lista.txt > ultima.txt'
  'grep -c error registro.txt > cuenta.txt'
  'sort invitados.txt | uniq > nombres.txt')
I_LECCIONES=(''
  'ls -la muestra además permisos, tamaño y fecha. Es la primera orden de casi cualquier sesión.'
  'La tecla Tab completa los nombres por ti: escribe el principio y púlsala.'
  'Linux distingue mayúsculas: Proyecto y proyecto son carpetas distintas.'
  'Cuidado con ">": borra el contenido anterior sin avisar.'
  'Para copiar carpetas enteras se usa cp -r.'
  'mv puede sobrescribir un archivo que ya exista. Con -i pregunta antes.'
  'Si dudas, usa rm -i: pide confirmación antes de cada borrado.'
  'tail -f se queda mostrando lo que se añade a un archivo: ideal para registros.'
  'Con -i, grep no distingue mayúsculas; con -r busca en todas las subcarpetas.'
  'Unir programas pequeños con tuberías es la gran idea de Unix. Ya puedes con las misiones.')

preparar_inicio() {
  case $1 in
    1) touch leeme.txt fotos.zip .tesoro ;;
    2)
      mkdir -p casa/salon casa/cocina/cajon casa/patio
      echo 'La palabra secreta es: girasol' > casa/cocina/cajon/nota.txt
      echo 'Aquí no hay nada' > casa/salon/papel.txt
      ;;
    5) echo 'Informe anual' > informe.txt; mkdir copias ;;
    6) echo texto > borrador.txt; echo imagen > foto.jpg; mkdir imagenes ;;
    7) mkdir basura; touch basura/a basura/b viejo.txt; echo ojo > importante.txt ;;
    8) printf '%s\n' manzanas pan leche queso arroz > lista.txt ;;
    9) printf '%s\n' 'inicio' 'error de disco' 'todo bien' 'error de red' 'fin' 'error grave' > registro.txt ;;
    10) printf '%s\n' luis ana eva luis hugo ana > invitados.txt ;;
  esac
}

# es ARCHIVO TEXTO: el archivo existe y contiene justo eso (salvo espacios).
es() {
  [[ -f $1 ]] || { mal "No encuentro el archivo $1."; return 1; }
  [[ $(awk 'NF {$1 = $1; print}' "$1") == "$2" ]] || { mal "$1 no contiene lo esperado. Míralo con: cat $1"; return 1; }
}

comprobar_inicio() {
  case $1 in
    1) es respuesta.txt .tesoro ;;
    2) es respuesta.txt girasol ;;
    3) [[ -d proyecto/codigo && -d proyecto/documentos ]] || { mal "Falta alguna carpeta dentro de proyecto/."; return 1; } ;;
    4) es diario.txt $'hola\nadios' ;;
    5) es informe.txt 'Informe anual' && es copias/informe.txt 'Informe anual' ;;
    6)
      es final.txt texto && es imagenes/foto.jpg imagen || return 1
      [[ ! -e borrador.txt && ! -e foto.jpg ]] || { mal "El archivo original sigue ahí: hay que mover, no copiar."; return 1; }
      ;;
    7)
      es importante.txt ojo || { aviso 'Si lo has borrado, usa "reiniciar".'; return 1; }
      [[ ! -e viejo.txt && ! -e basura ]] || { mal "Todavía queda algo por borrar."; return 1; }
      ;;
    8) es primera.txt manzanas && es ultima.txt arroz ;;
    9) es cuenta.txt 3 ;;
    10) es nombres.txt $'ana\neva\nhugo\nluis' ;;
  esac
}

accion_mision() {
  titulo "Paso $GB_MISION: ${I_NOMBRES[GB_MISION]}" "vale $(puntos_con_pistas)"
  printf '%s\n\n' "${I_TEXTOS[GB_MISION]}"
  accion_comandos
  aviso 'Cuando lo tengas, escribe comprobar. Son órdenes, no botones:'
  ordenes comprobar 'pista -20' comandos mision reiniciar abandonar
}
accion_comandos() { explicar_comandos "${I_SOLUCIONES[GB_MISION]}"; }
accion_pista() { dar_pista "${I_PISTAS_A[GB_MISION]}" "Una solución: ${I_SOLUCIONES[GB_MISION]}"; }
accion_comprobar() {
  comprobar_inicio "$GB_MISION" || return 1
  puntos_con_pistas > "$GB_ESTADO/resultado"
  return 10
}
accion_reiniciar() {
  chmod -R u+rwx . 2> /dev/null
  find . -mindepth 1 -delete
  preparar_inicio "$GB_MISION"
  bien "Nivel reiniciado."
}

jugar_paso() {
  local p
  export GB_MISION=$1
  crear_partida
  (cd "$GB_DIR" && preparar_inicio "$1")
  abrir_shell inicio
  p=$(leer_estado resultado)
  terminar_partida
  ((p > 0)) || { aviso "Paso sin completar."; return 1; }
  ANTERIOR=$(leer_punto "inicio.$1")
  guardar_max "inicio.$1" "$p"
  anotar_tiempo "inicio.$1"
  anotar_racha
  pantalla_nivel "¡Paso $1 completado!" "$p" "$ANTERIOR" "${I_NOMBRES[$1]}" "${I_SOLUCIONES[$1]}" "${I_LECCIONES[$1]}"
  cerrar_partida
}

jugar_inicio() {
  elegir_nivel 'Primeros pasos' inicio "$TOTAL_INICIO" I_NOMBRES jugar_paso "${1:-}"
}
