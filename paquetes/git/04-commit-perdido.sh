# shellcheck shell=bash disable=SC2034
NOMBRE='El commit perdido (reflog)'
TEXTO='Alguien hizo "git reset --hard" en proyecto/ y se llevó por delante el commit
que añadía informe.txt. Después se hizo otro commit, con nota.txt.
Recupera informe.txt en main sin perder nota.txt. git log ya no lo muestra...'
PISTAS=('git reflog enseña todos los sitios por los que ha pasado HEAD, también los "borrados".'
  'git cherry-pick HASH trae ese commit a la rama actual.')
SOLUCION="cd proyecto
git reflog
git cherry-pick 'HEAD@{2}'"
LECCION='Lo que llegó a un commit casi nunca se pierde: el reflog lo recuerda durante semanas.'

preparar() {
  crear_repo
  echo inicio > leeme.txt
  guarda 'Inicio'
  echo "resultado: $RANDOM" | tee "$GB_ESTADO/informe" > informe.txt
  guarda 'Añade el informe'
  git reset -q --hard HEAD~1
  echo importante > nota.txt
  guarda 'Añade una nota'
}
comprobar() {
  en_repo || return 1
  [[ $(contenido main:informe.txt) == "$(< "$GB_ESTADO/informe")" ]] || { mal 'informe.txt no está en main con su contenido original.'; return 1; }
  [[ $(contenido main:nota.txt) == importante ]] || { mal 'Se ha perdido nota.txt en main.'; return 1; }
}
