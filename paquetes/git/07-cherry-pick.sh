# shellcheck shell=bash disable=SC2034
NOMBRE='Solo ese commit (cherry-pick)'
TEXTO='En proyecto/, la rama experimento tiene varios commits a medias y uno bueno, el
que corrige el IVA. Tráete SOLO ese a main, sin fusionar la rama.'
PISTAS=('git log --oneline experimento te deja ver sus commits sin cambiar de rama.'
  'Desde main: git cherry-pick HASH')
SOLUCION='cd proyecto
git cherry-pick "$(git log experimento --format=%h --grep=IVA)"'
LECCION='cherry-pick copia el cambio en un commit nuevo, con otro hash. Ideal para llevar un arreglo a otra versión.'

preparar() {
  crear_repo
  echo 'iva=12' > iva.txt
  guarda 'Base'
  git switch -qc experimento
  echo a > prueba-a.txt
  guarda 'Prueba a medias'
  echo 'iva=21' > iva.txt
  guarda 'Corrige el IVA'
  echo b > prueba-b.txt
  guarda 'Otra prueba a medias'
  git switch -q main
}
comprobar() {
  en_repo || return 1
  [[ $(contenido main:iva.txt) == 'iva=21' ]] || { mal 'El arreglo del IVA no está en main.'; return 1; }
  if contenido main:prueba-a.txt > /dev/null || contenido main:prueba-b.txt > /dev/null; then
    mal 'main tiene también las pruebas a medias. Usa "reiniciar".'
    return 1
  fi
}
