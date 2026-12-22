# shellcheck shell=bash disable=SC2034
NOMBRE='Interrupción urgente (stash)'
TEXTO='En proyecto/ estás a medias de un cambio en app.txt (la línea "nuevo=...") que
aún NO debe guardarse. Y llega una urgencia en el mismo archivo: el puerto debe
ser 8080, no 80800.
  - Haz un commit en main solo con el arreglo del puerto.
  - Al terminar, tu cambio a medias debe seguir en app.txt, sin commit.'
PISTAS=('git stash aparta tus cambios y deja limpia la carpeta; git stash pop los devuelve.'
  'git stash, corrige el puerto, git commit -am "Corrige el puerto" y git stash pop')
SOLUCION="cd proyecto
git stash
sed -i 's/80800/8080/' app.txt
git commit -am 'Corrige el puerto'
git stash pop"
LECCION='Para apartar algo unos minutos, stash. Si va a durar días, mejor una rama: los stash se olvidan.'

preparar() {
  crear_repo
  printf '%s\n' puerto=80800 a=1 b=2 c=3 d=4 e=5 f=6 modo=normal > app.txt
  guarda 'Base'
  echo 'nuevo=en pruebas' >> app.txt
}
comprobar() {
  local base
  base=$(printf '%s\n' puerto=8080 a=1 b=2 c=3 d=4 e=5 f=6 modo=normal)
  en_repo || return 1
  [[ $(contenido main:app.txt) != *nuevo=* ]] || { mal 'Has guardado también el cambio a medias. Usa "reiniciar".'; return 1; }
  [[ $(contenido main:app.txt) == "$base" ]] || { mal 'El arreglo del puerto no está en un commit de main.'; return 1; }
  [[ $(cat app.txt) == "$base"$'\nnuevo=en pruebas' ]] || { mal 'Tu cambio a medias no está en app.txt, o hay otros cambios.'; return 1; }
}
