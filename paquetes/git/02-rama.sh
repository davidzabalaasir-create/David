# shellcheck shell=bash disable=SC2034
NOMBRE='Trabajar en una rama (switch y merge)'
TEXTO='En proyecto/, el archivo app.txt tiene una errata: pone "erorr".
  - Crea una rama llamada arreglo.
  - Corrige la errata ("error") en esa rama y haz un commit.
  - Vuelve a main y fusiona la rama. No la borres.'
PISTAS=('git switch -c NOMBRE crea una rama y se cambia a ella.'
  'Con el commit hecho: git switch main y git merge arreglo')
SOLUCION="cd proyecto
git switch -c arreglo
sed -i 's/erorr/error/' app.txt
git commit -am 'Corrige la errata'
git switch main
git merge arreglo"
LECCION='Una rama es solo una etiqueta que apunta a un commit: crearla es instantáneo, así que úsalas sin miedo.'

preparar() {
  crear_repo
  printf 'inicio\nmensaje: erorr de red\nfin\n' > app.txt
  guarda 'Versión inicial'
  git rev-parse HEAD > "$GB_ESTADO/original"
}
comprobar() {
  en_repo || return 1
  git rev-parse -q --verify arreglo > /dev/null || { mal 'No existe la rama arreglo.'; return 1; }
  [[ $(git rev-parse arreglo) != "$(< "$GB_ESTADO/original")" ]] || { mal 'La rama arreglo no tiene ningún commit nuevo.'; return 1; }
  [[ $(contenido arreglo:app.txt) == *'mensaje: error de red'* ]] || { mal 'La errata sigue en la rama arreglo.'; return 1; }
  contiene arreglo || { mal 'La rama arreglo no está fusionada en main.'; return 1; }
  [[ $(git branch --show-current) == main ]] || { mal 'Termina en la rama main.'; return 1; }
}
